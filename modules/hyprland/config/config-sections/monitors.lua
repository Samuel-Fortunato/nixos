-- Monitors

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Default for any connected monitor
hl.monitor({
	output   = "",
	mode     = os.getenv("HYPRLAND_MONITOR_MODE") or "highres",
	scale    = os.getenv("HYPRLAND_MONITOR_SCALE") or 1,
})

-- Optional hypervisor-specific display override
local vmMonitor = os.getenv("HYPRLAND_VM_MONITOR")
local vmMode = os.getenv("HYPRLAND_VM_MONITOR_MODE")
if vmMonitor and vmMode then
	hl.monitor({
		output = vmMonitor,
		mode = vmMode,
	})
end
