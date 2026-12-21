
local ov = require("lua.overrides")
local cursor_size = tostring(ov.cursor_size or 24)

local home = os.getenv("HOME")
hl.env("QS_CONFIG_PATH", home .. "/.config/qs")
local function detect_cursor_theme()
    if type(ov.cursor_theme) == "string" and ov.cursor_theme ~= "" and ov.cursor_theme ~= "auto" then
        return ov.cursor_theme
    end
    local f = io.popen("python3 \"$HOME/.config/qs/scripts/cursor_themes.py\" current 2>/dev/null")
    if not f then return nil end
    local res = (f:read("*l") or ""):gsub("^%s+", ""):gsub("%s+$", "")
    f:close()
    return res ~= "" and res or nil
end

local cursor_theme = detect_cursor_theme()
if cursor_theme then
    hl.env("XCURSOR_THEME", cursor_theme)
    hl.env("HYPRCURSOR_THEME", cursor_theme)
end
hl.env("XCURSOR_SIZE", cursor_size)
hl.env("HYPRCURSOR_SIZE", cursor_size)
hl.env("QT_QPA_PLATFORM", "wayland;xcb")


local function detect_qt_platformtheme()
    local f = io.popen("if [ -f /usr/lib/qt6/plugins/platformthemes/KDEPlasmaPlatformTheme6.so ]; then echo kde; elif command -v qt6ct >/dev/null 2>&1; then echo qt6ct; else echo generic; fi")
    if not f then return "generic" end
    local res = (f:read("*l") or "generic"):gsub("%s+", "")
    f:close()
    return res ~= "" and res or "generic"
end

hl.env("QT_QPA_PLATFORMTHEME", detect_qt_platformtheme())
hl.env("GTK_THEME", "Adwaita:dark")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("ROUNDED", "20")
