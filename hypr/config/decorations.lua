hl.config({
    general = {
        extend_border_grab_area = 10,
        resize_on_border = true,
    },
    decoration = {
        dim_special = 0.3,
        rounding = 10,
        rounding_power = 2,
        active_opacity = 0.98,
        inactive_opacity = 0.92,
        fullscreen_opacity = 1,
        shadow = {
            enabled = true,
            range = 8,
            render_power = 3,
            color = "rgba(00000099)",
            color_inactive = "rgba(00000055)",
            offset = { 0, 3 },
        },
        blur = {
            enabled = true,
            size = 3,
            passes = 2,
            special = true,
            vibrancy = 0.1696,
        },
    },
})
