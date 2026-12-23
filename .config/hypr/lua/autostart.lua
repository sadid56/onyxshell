
local function file_exists(path)
    local f = io.open(path, "r")
    if f then
        f:close()
        return true
    end
    return false
end

hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("~/.config/hypr/scripts/palette.sh restore")
    hl.exec_cmd("~/.config/hypr/scripts/start_qs.sh")
    hl.exec_cmd("~/.config/hypr/scripts/idle.sh start")
    hl.exec_cmd("~/.config/hypr/scripts/autostart_apps.sh")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    if file_exists("/usr/lib/hyprpolkitagent/hyprpolkitagent") then
        hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    elseif file_exists("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1") then
        hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    end
end)
