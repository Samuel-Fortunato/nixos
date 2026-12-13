-- One input handler owns the desired state. The IPC worker reads complete
-- snapshots, so asynchronously spawned commands cannot reorder key events.
local path
local manual = "visible"

-- Hyprland may load its config before the Wayland display is initialized.
local function initialize()
    if path then return true end
    local runtime = os.getenv("XDG_RUNTIME_DIR")
    local display = os.getenv("WAYLAND_DISPLAY")
    if not runtime or not display then return false end
    path = runtime .. "/noctalia-bar-peek-v2-" .. display .. ".request"

    -- Keep the manual toggle across config reloads and migrate v1.
    local previous = io.open(path, "r")
    if previous then
        local line = previous:read("*l") or ""
        manual = line:match("^(%S+)") or manual
        previous:close()
    else
        previous = io.open(runtime .. "/noctalia-bar-peek-" .. display, "r")
        if previous then
            local line = previous:read("*l") or ""
            manual = line:match("^%S+ (%S+)") or manual
            previous:close()
        end
    end
    if manual ~= "hidden" then manual = "visible" end
    return true
end

local held = false
local pending = false
local tapCandidate = false
local secondTap = false
local pressGeneration = 0
local tapGeneration = 0
local panelAction = "none"
local panelToken = "-"
local generation = tostring({}):gsub("%s", "") .. "-" .. os.time()
local serial = 0

local function publish()
    if not initialize() then return end
    local file = io.open(path .. ".tmp", "w")
    if not file then return end
    file:write(string.format("%s %d %d %s %s\n", manual,
        held and 1 or 0, pending and 1 or 0, panelAction, panelToken))
    for _, monitor in ipairs(hl.get_monitors()) do
        local workspace = monitor.active_special_workspace or monitor.active_workspace
        local fullscreen = workspace and workspace.fullscreen_mode >= 2
        file:write(string.format("%s %d\n", monitor.name, fullscreen and 1 or 0))
    end
    file:close()
    if os.rename(path .. ".tmp", path) then
        hl.exec_cmd("noctalia-bar-peek")
    end
end

local function requestPanel(action)
    serial = serial + 1
    panelAction = action
    panelToken = generation .. ":" .. serial
end

local function cancelPending()
    pending = false
    tapGeneration = tapGeneration + 1
end

local function startPending()
    pending = true
    tapGeneration = tapGeneration + 1
    local token = tapGeneration
    hl.timer(function()
        if token ~= tapGeneration then return end
        pending = false
        publish()
    end, { timeout = 400, type = "oneshot" })
end

hl.bind("SUPER + BACKSLASH", function()
    if not initialize() then return end
    tapCandidate = false
    cancelPending()
    manual = manual == "visible" and "hidden" or "visible"
    publish()
end)

-- Use ordinary, non-consuming binds for the gesture actions so Hyprland's
-- shortcut inhibitor is respected. Raw events only cancel incomplete taps.
local function superPressed()
    if held then return end
    held = true
    secondTap = pending
    cancelPending()
    tapCandidate = true
    pressGeneration = pressGeneration + 1
    local token = pressGeneration
    hl.timer(function()
        if token == pressGeneration then tapCandidate = false end
    end, { timeout = 250, type = "oneshot" })
    publish()
end

local function superReleased()
    if not held then return end
    held = false
    if tapCandidate then
        if secondTap then
            requestPanel("open")
            cancelPending()
        else
            requestPanel("close")
            startPending()
        end
    else
        cancelPending()
    end
    tapCandidate = false
    secondTap = false
    publish()
end

hl.bind("Super_L", superPressed, { non_consuming = true, ignore_mods = true })
hl.bind("Super_L", superReleased, { non_consuming = true, ignore_mods = true, release = true })

hl.on("input.keyboard.key", function(keycode, _, state)
    if keycode ~= 133 then
        if state == 1 and held then
            tapCandidate = false
            cancelPending()
        end
        return
    end
    -- If inhibition starts mid-gesture, the release bind may not run.
    if state == 0 and held then
        local token = pressGeneration
        hl.timer(function()
            if held and token == pressGeneration then
                held = false
                tapCandidate = false
                secondTap = false
                cancelPending()
                publish()
            end
        end, { timeout = 1, type = "oneshot" })
    end
end)

-- Workspace/fullscreen changes are reconciled after Hyprland updates its
-- internal state. Layer events also catch panel dismissal and shell restarts.
local queued = false
local function schedule()
    if queued then return end
    queued = true
    hl.timer(function()
        queued = false
        publish()
    end, { timeout = 20, type = "oneshot" })
end

for _, event in ipairs({
    "window.fullscreen", "window.close", "window.move_to_workspace",
    "workspace.active", "workspace.special_active",
    "monitor.added", "monitor.removed",
    "layer.opened", "layer.closed", "config.reloaded", "hyprland.start",
}) do
    hl.on(event, schedule)
end
schedule()
