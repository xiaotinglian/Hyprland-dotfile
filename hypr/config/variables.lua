local colors = require("config.colors")

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        layout = "dwindle",
        -- Prefer consistent VRR frame pacing over experimental tearing.
        allow_tearing = false,
        col = {
            active_border = {
                colors = { colors.primary, colors.tertiary },
                angle = 45,
            },
            inactive_border = colors.surfaceVariant,
        },
        snap = {
            enabled = true,
        },
    },

    group = {
        col = {
            border_active = colors.primary,
            border_inactive = colors.surfaceVariant,
            border_locked_active = colors.tertiary,
            border_locked_inactive = colors.surfaceContainer,
        },
        groupbar = {
            font_family = "JetBrainsMono NF",
            text_color = colors.onSurface,
            col = {
                active = colors.primary,
                inactive = colors.surfaceVariant,
                locked_active = colors.tertiary,
                locked_inactive = colors.surfaceContainer,
            },
        },
    },

    misc = {
        font_family = "JetBrainsMono NF",
        splash_font_family = "JetBrainsMono NF",
        disable_hyprland_logo = true,
        col = {
            splash = colors.primary,
        },
        background_color = colors.surface,
        enable_swallow = true,
        swallow_regex = "^(firefox|nautilus|nemo|thunar|btrfs-assistant)$",
        focus_on_activate = true,
        -- Enable VRR only for fullscreen video and game content.
        vrr = 3,
    },

    render = {
        -- Proton/XWayland games can stutter or glitch during scanout transitions.
        direct_scanout = 0,
    },

    cursor = {
        -- Software cursors make fullscreen VRR pacing more reliable on NVIDIA.
        no_hardware_cursors = 1,
        no_break_fs_vrr = 2,
    },

    opengl = {
        -- Prefer stable frame presentation on NVIDIA.
        nvidia_anti_flicker = true,
    },

    dwindle = {
        special_scale_factor = 0.8,
        preserve_split = true,
    },

    master = {
        new_status = "master",
        special_scale_factor = 0.8,
    },
})
