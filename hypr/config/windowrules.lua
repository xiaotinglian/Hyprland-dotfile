local browserClass = "^((google-)?[cC]hrom(e|ium)|[bB]rave-browser|[mM]icrosoft-edge(-stable)?|Vivaldi-stable|helium|[fF]irefox|zen|librewolf)$"
local pipTitle = "^(?i)picture[ -]?in[ -]?picture$"
local floatingDialogTitle = "^(Open.*Files?|Open [Ff]older.*|Save.*Files?|Save.*As|Save|All Files|.*wants to (open|save).*|[Cc]hoose.*)$"
local steamClass = "^steam$"
local gameClass = "^(steam_app_.*|gamescope)$"
local webcamOverlayTitle = "^WebcamOverlay$"

-- hl.window_rule({
--     name = "float-all-windows",
--     match = { class = ".*" },
--     float = true,
-- })

hl.window_rule({
    name = "tag-browser",
    match = { class = browserClass },
    tag = "+browser",
})

hl.window_rule({
    name = "browser-opacity",
    match = { tag = "browser" },
    opacity = "1 0.97",
})

hl.window_rule({
    name = "browser-media-no-opacity",
    match = {
        class = browserClass,
        title = "^(?i).*(youtube|twitch|zoom|google meet).*$",
    },
    opacity = "1.0 1.0",
})

hl.layer_rule({
    name = "noctalia",
    match = {
        namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
    },
    no_anim = true,
    ignore_alpha = 0.5,
    blur = true,
    blur_popups = true,
})

hl.window_rule({
    name = "noctalia-float",
    match = { class = "^(dev\\.)?(noctalia\\.Noctalia(\\.Settings)?)$" },
    float = true,
    size = { "monitor_w*0.30", "monitor_h*0.70" },
})

hl.window_rule({ name = "tag-pip-title", match = { class = browserClass, title = pipTitle }, tag = "+pip" })
hl.window_rule({ name = "tag-pip-initial-title", match = { class = browserClass, initial_title = pipTitle }, tag = "+pip" })

hl.window_rule({
    name = "pip",
    match = { tag = "pip" },
    float = true,
    pin = true,
    size = "600 338",
    keep_aspect_ratio = true,
    border_size = 0,
    opacity = "1 1",
    move = "(monitor_w-window_w-40) (monitor_h*0.04)",
})

hl.window_rule({
    name = "steam",
    match = { class = steamClass },
    float = true,
    opacity = "1 1",
    idle_inhibit = "fullscreen",
})

hl.window_rule({
    name = "steam-main",
    match = { class = steamClass, title = "^Steam$" },
    center = true,
    size = "1500 1000",
})

hl.window_rule({ name = "steam-size-friends", match = { class = steamClass, title = "^Friends List$" }, size = "460 800" })

hl.window_rule({
    name = "games-performance",
    match = { class = gameClass },
    content = "game",
    no_anim = true,
    no_blur = true,
    no_shadow = true,
    opacity = "1 1",
    idle_inhibit = "fullscreen",
})

-- These legacy rules are not exposed as named fields by the Lua config API.
hl.window_rule({
    { class = gameClass },
    {
        no_gaps_when_only = 2,
        focus_on_close = 1,
    },
})

hl.window_rule({ name = "discord-float", match = { class = "^(discord|Discord)$" }, float = true })

hl.window_rule({
    name = "tag-terminal",
    match = { class = "^(Alacritty|kitty|ghostty|com.mitchellh.ghostty)$" },
    tag = "+terminal",
})

hl.window_rule({
    name = "terminal-default-size",
    match = { tag = "terminal" },
    size = "900 600",
})

hl.window_rule({
    name = "floating-window",
    match = { tag = "floating-window" },
    float = true,
    center = true,
    size = "875 600",
})

hl.window_rule({
    name = "tag-floating-window-main",
    match = { class = "^(org.gnome.NautilusPreviewer|org.gnome.Evince|com.gabm.satty|imv|mpv)$" },
    tag = "+floating-window",
})

hl.window_rule({
    name = "tag-floating-window-dialogs",
    match = {
        class = "^(code|microsoft-edge|xdg-desktop-portal-gtk|sublime_text|DesktopEditors|org\\.gnome\\.Nautilus)$",
        title = floatingDialogTitle,
    },
    tag = "+floating-window",
})

hl.window_rule({ name = "gnome-calculator-float", match = { class = "org.gnome.Calculator" }, float = true })

hl.window_rule({
    name = "media-no-transparency",
    match = { class = "^(zoom|vlc|mpv|org.kde.kdenlive|com.obsproject.Studio|com.github.PintaProject.Pinta|imv|org.gnome.NautilusPreviewer)$" },
    opacity = "1 1",
})

hl.window_rule({
    name = "webcam-overlay",
    match = { title = webcamOverlayTitle },
    float = true,
    pin = true,
    no_initial_focus = true,
    no_dim = true,
    move = "(monitor_w-window_w-40) (monitor_h-window_h-40)",
})
