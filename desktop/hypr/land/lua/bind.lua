-- ${NIX.type.thing} is replaced by nix, when it reads the file.

hl.bind("SUPER + A", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + X", hl.dsp.window.close())

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.gesture({ fingers = 3, direction = "swipe", mods = "SUPER", action ="resize"})

-- Workspaces


-- Move User
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "r+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "r-1" }))


hl.bind("SUPER + right", hl.dsp.focus({ workspace = "r+1" }))
hl.bind("SUPER + left", hl.dsp.focus({ workspace = "r-1" }))

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace"})


-- move window and User
hl.bind("SUPER + SHIFT + mouse_down", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind("SUPER + SHIFT + mouse_up", hl.dsp.window.move({ workspace = "r-1" }))


hl.bind("SUPER + SHIFT + right", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind("SUPER + SHIFT + left", hl.dsp.window.move({ workspace = "r-1" }))

hl.gesture({ fingers = 3, direction = "left", mods = "SHIFT", action = function()
  hl.dispatch(hl.dsp.window.move({ workspace = "r+1" })) end})
hl.gesture({ fingers = 3, direction = "right", mods = "SHIFT", action = function()
  hl.dispatch(hl.dsp.window.move({ workspace = "r-1" })) end})


-- Launchers


-- app launcher
hl.bind("SUPER + Z", hl.dsp.exec_cmd('rofi -modes "run,ssh" -show drun'))

-- Screenshot a window
hl.bind("SUPER + SHIFT + PRINT",
  hl.dsp.exec_cmd("hyprshot -m window -o ${NIX.user.screenshotFolder}"))

-- Screenshot a region
hl.bind("PRINT", hl.dsp.exec_cmd("hyprshot -m region -o ${NIX.user.screenshotFolder}"))

-- Screenshot a monitor
hl.bind("SUPER + PRINT", hl.dsp.exec_cmd("hyprshot -m output -o ${NIX.user.screenshotFolder}"))

-- color picker
hl.bind("SUPER + CTRL + PRINT", hl.dsp.exec_cmd("hyprpicker -a"))

-- apps
hl.bind("SUPER + Q", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + W", hl.dsp.exec_cmd("pcmanfm"))
hl.bind("SUPER + S", hl.dsp.exec_cmd('firefox'))
