hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

hl.window_rule({
    name = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move = "20 monitor_h-120",
    float = true,
})


hl.window_rule({
    name = "xdg-float",
    match = { class = "^(xdg-desktop-portal-.*|org.freedesktop.impl.portal.desktop.kde)$" },
    float = true,
    center = true,
    size = { 1200, 800 },
    animation = "popin 90%",
})

hl.window_rule({
    name = "hyprland-share-picker-float",
    match = { class = "^(hyprland-share-picker)$" },
    float = true,
    center = true,
    size = { 900, 620 },
    animation = "popin 90%",
})

hl.window_rule({
    name = "dropdown-terminal",
    match = { class = "^(kitty-dropdown)$" },
    workspace = "special:dropdown",
    float = true,
    size = "(monitor_w*0.8) (monitor_h*0.45)",
    move = "(monitor_w*0.1) (monitor_h*0.48)",
    opaque = true,
    opacity = 1.0,
})

hl.window_rule({
    name = "pip-video",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin = true,
    size = { 520, 292 },
})

hl.window_rule({
    name = "dev-utils-float",
    match = { class = "^(pavucontrol|blueman-manager|nm-connection-editor|org.pulseaudio.pavucontrol|org.kde.kdialog|kdialog)$" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "sysmon-float",
    match = { class = "^(sysmon-float)$" },
    float = true,
    center = true,
    size = { 1050, 680 },
})

hl.window_rule({
    name = "chrome-profile-picker-float",
    match = { class = "^(google-chrome)$", title = "^(Google Chrome)$" },
    float = true,
    center = true,
    size = { 1024, 700 },
})

hl.window_rule({
    name = "dolphin-float",
    match = { class = "^(org.kde.dolphin|dolphin)$" },
    float = true,
    center = true,
    size = { 1200, 750 },
})

hl.window_rule({
    name = "localsend-float",
    match = { class = "^(localsend|LocalSend|org.localsend.localsend_app|localsend_app)$" },
    float = true,
    center = true,
    size = { 900, 650 },
})

hl.window_rule({
    name = "gwenview-float",
    match = { class = "^(org.kde.gwenview|gwenview)$" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "satty-float",
    match = { class = "^(com.gabm.satty|satty)$" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "steam-dialogs-float",
    match = { class = "^(steam)$", title = "^(Friends List|Steam Settings|Special Offers|Screenshot Uploader)$" },
    float = true,
    center = true,
})

hl.window_rule({
    name = "gaming-steam-apps",
    match = { class = "^(steam_app_.*|gamescope)$" },
    idle_inhibit = "fullscreen",
})

hl.window_rule({
    name = "grouped-window-border",
    match = { group = true },
    border_size = 2,
})
