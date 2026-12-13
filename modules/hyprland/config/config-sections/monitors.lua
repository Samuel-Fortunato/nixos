-- Monitors

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Default for any connected monitor
hl.monitor({
	output   = "",
	mode     = "highres",
	scale    = 1,
})

-- Virtual machine display override
hl.monitor({
	output = "Virtual-1",
	mode = "1600x1200@60"
})
