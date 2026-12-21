local mainMod = "SUPER"
local secondMod = "ALT"
local toggleDropdown = require("lua.dropdown")

-- App launchers
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", toggleDropdown)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))

hl.bind("Super_L", hl.dsp.exec_cmd("qs ipc call shell toggleOverview current"), { release = true, non_consuming = true })
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("qs ipc call shell toggleOverview all"))
hl.bind(secondMod .. " + SPACE", hl.dsp.exec_cmd("qs ipc call shell toggleDashboard"))

hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + " .. secondMod .. " + L", hl.dsp.exec_cmd("hyprlock -c ~/.config/hypr/config/hyprlock.conf"))

hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/reload.sh"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("qs ipc call shell toggleBar"))

hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("qs ipc call shell togglePowerMenu"))
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("qs ipc call shell toggleSettings"))
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd("qs ipc call shell toggleKeybinds"))

-- Clipboard & notifications
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("qs ipc call shell toggleClipboard"))
hl.bind(mainMod .. " + comma", hl.dsp.exec_cmd("qs ipc call shell toggleEmoji"))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("qs ipc call shell clearClipboard"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("qs ipc call shell toggleNotifications"))

-- Window management
hl.bind(mainMod .. " + X", hl.dsp.window.close())
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("~/.config/hypr/scripts/toggle_float.py single"))
hl.bind(mainMod .. " + SHIFT + SPACE", hl.dsp.exec_cmd("~/.config/hypr/scripts/toggle_float.py all"))
hl.bind(mainMod .. " + backslash", hl.dsp.layout("togglesplit"))

hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))

-- Delay the switcher so a quick Alt+Tab swaps windows immediately.
local hold, offset
local switching = false

local function showSwitcher()
    hold = nil
    switching = true
    hl.exec_cmd("qs ipc call shell switchWindow " .. offset)
end

local function step(direction)
    if switching then
        hl.exec_cmd("qs ipc call shell switchWindow " .. direction)
    elseif hold then
        offset = offset + direction
    else
        offset = direction
        hold = hl.timer(showSwitcher, { type = "oneshot", timeout = 180 })
    end
end

local function finish()
    if hold then
        hold:set_enabled(false)
        hold = nil
        hl.exec_cmd("qs ipc call shell switchNow " .. offset)
    elseif switching then
        switching = false
        hl.exec_cmd("qs ipc call shell closeAltTab")
    end
end

hl.bind(secondMod .. " + Tab", function() step(1) end)
hl.bind(secondMod .. " + SHIFT + Tab", function() step(-1) end)

for _, key in ipairs({ "Alt_L", "Alt_R" }) do
    hl.bind(key, finish, { release = true, non_consuming = true, ignore_mods = true, transparent = true })
end

hl.bind(mainMod .. " + G", hl.dsp.group.toggle())
hl.bind(mainMod .. " + bracketright", hl.dsp.group.next())
hl.bind(mainMod .. " + bracketleft", hl.dsp.group.prev())
hl.bind(secondMod .. " + bracketright", hl.dsp.group.next())
hl.bind(secondMod .. " + bracketleft", hl.dsp.group.prev())

hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "d" }))
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "d" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Workspaces
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "previous" }))

for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }))
end

hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = 10 }))

for i = 1, 9 do
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))

hl.bind(mainMod .. " + S", function()
    hl.config({ decoration = { dim_special = 0.65, blur = { special = true } } })
    hl.dispatch(hl.dsp.workspace.toggle_special("magic"))
end)

hl.bind(mainMod .. " + CTRL + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + CTRL + Y", hl.dsp.window.move({ workspace = "+0" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })

hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.move({ direction = "d" }))
hl.bind(mainMod .. " + CTRL + left", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + CTRL + up", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + CTRL + down", hl.dsp.window.move({ direction = "d" }))

-- System & media
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("qs ipc call shell toggleWallpaperSelector"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("qs ipc call shell confirmShutdown"))

hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh -m region"))
hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh -m window"))
hl.bind("PRINT", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh -m region"))
hl.bind(mainMod .. " + SHIFT + PRINT", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh -m output"))

hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+"),
    { repeating = true, locked = true }
)

hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { repeating = true, locked = true }
)

hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { repeating = true, locked = true }
)

hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { repeating = true, locked = true }
)

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("qs ipc call shell brightness up"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("qs ipc call shell brightness down"), { repeating = true, locked = true })

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("qs ipc call shell media next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("qs ipc call shell media toggle"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("qs ipc call shell media toggle"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("qs ipc call shell media previous"), { locked = true })
