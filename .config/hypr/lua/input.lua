local ov = require("lua.overrides")

local follow_mouse = 1
local natural_scroll = ov.natural_scroll ~= false
local touchpad_sens = ov.touchpad_sensitivity or 0.8
local scroll_factor = ov.scroll_factor or 1.0
local repeat_rate = ov.repeat_rate or 50
local repeat_delay = ov.repeat_delay or 250

if hl.get_devices then
    for _, dev in ipairs(hl.get_devices()) do
        if dev.name and (dev.type == "touchpad" or dev.name:lower():find("touchpad")) then
            hl.device({
                name = dev.name,
                sensitivity = touchpad_sens,
            })
        end
    end
end

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

hl.config({
    input = {
        follow_mouse = follow_mouse,
        float_switch_override_focus = 0,
        mouse_refocus = true,
        scroll_factor = scroll_factor,
        repeat_rate = repeat_rate,
        repeat_delay = repeat_delay,
        touchpad = {
            natural_scroll = natural_scroll,
        },
    },

    cursor = {
        no_hardware_cursors = 0,
        no_warps = true,
        inactive_timeout = 5,
    },
})
