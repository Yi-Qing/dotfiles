-----------------------------
---- input device config ----
-----------------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/

hl.config({
    -- -- for MSI Bravo 15 computer need as false,
    -- -- Otherwise, it will cause XF86MonBrightnessDown/Up key press double
    -- device = {
    --     name    = "video - bus",
    --     enabled = false,
    -- },

    input = {
        kb_layout            = "us",
        kb_options           = "ctrl:swap_ralt_rctl",

        follow_mouse         = 2,

        sensitivity          = 0,

        special_fallthrough  = false,

        resolve_binds_by_sym = true,

        virtualkeyboard      = {
        },

        touchpad             = {
            natural_scroll       = true,
            disable_while_typing = true,
        },

        touchdevice          = {
        },

        tablet               = {
        },

        tablettool           = {
        },
    },

    gestures = {
        scrolling = {
        },
    },
})
