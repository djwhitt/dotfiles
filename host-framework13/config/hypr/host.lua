-- Laptop: internal HiDPI panel, no dock or external workspace assignments.
hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 2 })

hl.device({
    name = "pixa3854:00-093a:0274-touchpad",
    sensitivity = 0.2,
    accel_profile = "adaptive",
})

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })
