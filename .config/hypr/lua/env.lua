
local ov = require("lua.overrides")
local cursor_size = tostring(ov.cursor_size or 24)

local home = os.getenv("HOME")
hl.env("QS_CONFIG_PATH", home .. "/.config/qs")
hl.env("XCURSOR_SIZE", cursor_size)
hl.env("HYPRCURSOR_SIZE", cursor_size)
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "generic")
hl.env("GTK_THEME", "Adwaita:dark")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("ROUNDED", "20")
