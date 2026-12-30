--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- General window behavior

local suppressMaximizeRule = hl.window_rule({
	-- Ignore application maximize requests.
	name           = "suppress-maximize-events",
	match          = { class = ".*" },

	suppress_event = "maximize",
})
suppressMaximizeRule:set_enabled(true)

hl.window_rule({
	-- Ignore unfocusable XWayland drag helper windows
	name     = "fix-xwayland-drags",
	match    = {
		class      = "^$",
		title      = "^$",
		xwayland   = true,
		float      = true,
		fullscreen = false,
		pin        = false,
	},

	no_focus = true,
})

-- Application-specific floating windows
hl.window_rule({
	name = "calculator",

	match = { class = "^(org.gnome.Calculator)$" },
	float = true,
})

hl.window_rule({
	match = { class = "MATLAB.*", title = "Figures" },
	float = true,
	center = true,
	size = { 1000, 800 },
})

-- Noctalia surface effects
hl.layer_rule({
	name = "noctalia",
	match = {
		namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
	},
	no_anim = true,
	ignore_alpha = 0.5,
	blur = true,
	blur_popups = true,
})

-- Daily scrolling trial: keep other workspaces (including special ones) on dwindle.
for i = 1, 4 do
	hl.workspace_rule({ workspace = tostring(i), layout = "scrolling" })
end

-- Extra gaps for special workspaces
hl.workspace_rule({
	workspace = "s[true]",
	gaps_in = 10,
	gaps_out = 40,
})
