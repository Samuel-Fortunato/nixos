---------------
---- INPUT ----
---------------

hl.config({
	input = {
		kb_layout          = "pt",
		kb_variant         = "",
		kb_model           = "",
		kb_options         = "",
		numlock_by_default = true,

		follow_mouse       = 1,
		sensitivity        = -0.8,
		accel_profile      = "adaptive",

		touchpad           = {
			natural_scroll = true,
			scroll_factor = 0.5,
		},
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace"
})

-- Scroll the tape without changing the existing three-finger workspace gesture.
hl.gesture({
	fingers = 4,
	direction = "horizontal",
	action = "scroll_move"
})

-- Laptop touchpad: override pointer sensitivity
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
	name = "elan06fa:00-04f3:327e-touchpad",
	sensitivity = 0,
	accel_profile = "adaptive"
})
