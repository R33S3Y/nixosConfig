hl.config({ misc = { enable_anr_dialog = false } })

hl.window_rule({name = "suppress fullscreen", match = { class = ".*" }, suppress_event = "maximize"})
