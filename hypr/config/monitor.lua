-- RTX 4070 Ti SUPER: primary gaming display with fullscreen game/video VRR.
hl.monitor({
    output = "DP-5",
    mode = "5120x1440@240",
    position = "0x0",
    scale = 1,
    vrr = 3,
})

-- AMD iGPU: keep VRR off to favor stable cross-GPU presentation.
hl.monitor({
    output = "DP-3",
    mode = "3440x1440@99.99",
    position = "840x-1440",
    scale = 1,
    vrr = 0,
})

-- Safe fallback for temporarily connected displays.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
