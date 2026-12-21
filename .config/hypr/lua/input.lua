local has_ov, ov = pcall(require, "lua.overrides")
ov = (has_ov and type(ov) == "table") and ov or {}

local follow_mouse = 1
local natural_scroll = ov.natural_scroll ~= false
local touchpad_sens = type(ov.touchpad_sensitivity) == "number" and ov.touchpad_sensitivity or 0.8
local repeat_rate = type(ov.repeat_rate) == "number" and ov.repeat_rate or 50
local repeat_delay = type(ov.repeat_delay) == "number" and ov.repeat_delay or 250

hl.device({
    name = "elan07d2:00-04f3:321a-touchpad",
    sensitivity = touchpad_sens,
})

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
