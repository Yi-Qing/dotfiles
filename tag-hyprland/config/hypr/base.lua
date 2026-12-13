---------------------
---- base config ----
---------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1",
})

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in          = 1,
        gaps_out         = 0,
        float_gaps       = 0,
        gaps_workspaces  = 0,

        border_size      = 0,

        locale           = "zh_CN.UTF-8",

        col              = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing    = false,

        layout           = "monocle",

        snap             = {
            enabled = false,
        }
    },

    decoration = {
        dim_inactive     = false,
        dim_special      = 0.0,
        dim_around       = 0.0,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        blur             = {
            enabled = false,
        },

        shadow           = {
            enabled = false,
        },

        glow             = {
        },

        motion_blur      = {
        },

        wobble           = {
        },
    },

    animations = {
        enabled = false,
    },

    misc = {
        disable_hyprland_logo = true,
        -- disable_splash_rendering = true,
        vrr = 3,
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
        enable_swallow = false,
        swallow_regex = "^( org.wezfurlong.wezterm)$",
        allow_session_lock_restore = true,
        on_focus_under_fullscreen = 1,
        -- bell_sound = "none",
    },

    layout = {
    },

    xwayland = {
        enabled = true,
        force_zero_scaling = true,
        create_abstract_socket = true,
    },

    opengl = {
    },

    render = {
        direct_scanout = 2, -- if fullscreen err, set as 0
        new_render_scheduling = true,
    },

    cursor = {
        inactive_timeout = 5,
        warp_on_toggle_special = 1,
        hide_on_key_press = true,
    },

    ecosystem = {
        no_donation_nag = true,
        no_update_news = true,
    },

    quirks = {
        prefer_hdr = 2,
    },
})
