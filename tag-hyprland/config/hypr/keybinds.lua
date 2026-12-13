---------------------
---- KEYBINDINGS ----
---------------------
-- Refs: https://wiki.hypr.land/Configuring/Basics/Binds/

local mainMod = "SUPER" -- Sets "Windows" key as main modifier
local extMod = "SUPER + SHIFT"

--------------
---- MISC ----
--------------
-- close hyprland
hl.bind(mainMod .. " + Delete", hl.dsp.exit())

-- poweroff
hl.bind(extMod .. " + Delete", hl.dsp.exec_cmd("poweroff"),
    { locked = true, long_press = true, transparent = true })

-- multimedia keys for volume and brightness
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+ "),
    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -n2 set 5%+"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -n2 set 5%-"),
    { locked = true, repeating = true })

-- mpd
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("mpc toggle"), { locked = true })
hl.bind(mainMod .. " + Right", hl.dsp.exec_cmd("mpc next"), { locked = true })
hl.bind(mainMod .. " + Left", hl.dsp.exec_cmd("mpc prev"), { locked = true })
hl.bind(mainMod .. " + Up", hl.dsp.exec_cmd("mpc volume +10"), { locked = true })
hl.bind(mainMod .. " + Down", hl.dsp.exec_cmd("mpc volume -10"), { locked = true })

-- screenshot
hl.bind("Print", hl.dsp.exec_cmd("grim -g \"$(slurp)\""), { release = true, transparent = true })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grim"), { release = true, transparent = true })

---------------------
---- application ----
---------------------
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("pkill fuzzel || fuzzel"), { locked = true })
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("killall -SIGUSR1 waybar"), { locked = true })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("thunar"), { locked = true })
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd("firefox"), { locked = true })
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("swaylock -c 000000 --ring-color b4befe --key-hl-color a6e3a1 -e -F"))

-------------------
---- workspace ----
-------------------
-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with extMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(extMod .. " + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- special workspace (scratchpad) with terminal
hl.bind(mainMod .. " + RETURN", hl.dsp.workspace.toggle_special("terminal"))
hl.bind(extMod .. " + RETURN", hl.dsp.window.move({ workspace = "special:terminal" }))

-----------------
---- windows ----
-----------------
-- change focus
hl.bind("ALT + TAB", hl.dsp.window.cycle_next({ tiled = true }))

-- close current window
hl.bind("ALT + F4", hl.dsp.window.close({ "activewindow" }))
hl.bind(mainMod .. " + Escape", hl.dsp.window.close({ "activewindow" }))

-- move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(extMod .. " + mouse:272", hl.dsp.window.resize(), { mouse = true })

-- toggle floating
hl.bind(mainMod .. " + V", hl.dsp.window.float({ "toggle", "activewindow" }))

-- toggle fullscreen, just run F11 for which application support fullscreen
hl.bind(mainMod .. " + F11", hl.dsp.window.fullscreen({ "maximized", "toggle" }))

--------------------
---- global key ----
--------------------
-- hl.bind("F10", hl.dsp.pass({ window = "class:^(com\\.obsproject\\.Studio)$" }))
hl.bind("SUPER + F10", hl.dsp.send_shortcut({ mods = "", key = "F10", window = "class:^(com\\.obsproject\\.Studio)$" }))
