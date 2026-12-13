-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

----------------
---- locale ----
----------------
-- config in base.lua general section
hl.env("LANG", "zh_CN.UTF-8")

----------------
----  XDG   ----
----------------
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

----------------------------------
---- GUI toolkit with wayland ----
----------------------------------
hl.env("GDK_BACKEND", "wayland,x11")       -- some electron app need
hl.env("QT_QPA_PLATFORM", "wayland:xcb")
hl.env("SDL_VIDEODRIVER", "wayland")       -- steam game may need use flag "x11"
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1") -- fix start app with a blank screen.

-------------
---- DPI ----
-------------
-- now wayland support fractional scale, but grim capture image have some error
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "0") -- make all Qt App use `QT_SCALE_FACTOR` set
hl.env("QT_ENABLE_HIGHDPI_SCALING", "0")
hl.env("QT_SCALE_FACTOR", "1.25")
-- may use: `exec-once gsettings set org.gnome.desktop.interface text-scaling-factor 1.2`
hl.env("GDK_DPI_SCALE", "1.25") -- such like GDK_SCALE not work

---------------
---- THEME ----
---------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- gtk use gsettings/nwg-look
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct:qt5ct") -- use with Kvantum
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")

---------------------
---- im (fcitx5) ----
---------------------
hl.env("XMODIFIERS", "@im=fcitx")             -- XWayland
hl.env("QT_IM_MODULES", "wayland;fcitx;ibus") -- after Qt6.7, support QT_IM_MODULES env

-- hl.env("INPUT_METHOD", "fcitx")     -- wayland text input method, is default, so not need config this
-- hl.env("QT_IM_MODULE", "fcitx") -- Qt after 6.7 support text-input-v3, but lose input popups
-- hl.env("GTK_IM_MODULE", "fcitx")    -- fullscreen mode may need for popups, not work with electron
-- hl.env("GLFW_IM_MODULE", "fcitx")	-- kitty need set as ibus, but i don't use it
-- hl.env("SDL_IM_MODULE", "fcitx")	-- SDL2, support text-input-v3
