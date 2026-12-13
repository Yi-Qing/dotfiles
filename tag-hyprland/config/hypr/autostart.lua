-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/mate-polkit/polkit-mate-authentication-agent-1")
    hl.exec_cmd("echo 'Xft.dpi:120' | xrdb -merge")
    hl.exec_cmd("~/.config/hypr/wallpaper.sh")
    hl.exec_cmd("fcitx5 --replace -d")
    hl.exec_cmd("mpc play")
    hl.exec_cmd("waybar")
end)
