local ov = require("lua.overrides")

local rounded = ov.corner_radius or tonumber(os.getenv("ROUNDED")) or 16
local border_width = 0
local gaps_in = ov.gaps_in or 5
local gaps_out = ov.gaps_out or 8
local blur_enabled = ov.blur_enabled ~= false
local allow_tearing = ov.allow_tearing ~= false
local vrr_mode = ov.vrr_mode or 2
local active_opacity = 1.0
local inactive_opacity = 1.0
local layout_mode = "dwindle"

package.loaded["theme.colors"] = nil
local loaded, colors = pcall(require, "theme.colors")
if not loaded or type(colors) ~= "table" then colors = {} end

local function hex(value, fallback)
    return type(value) == "string" and value:match("^#(%x%x%x%x%x%x)$") or fallback
end

local primary = hex(colors.primary, "c2c8bf")
local outline = hex(colors.outline_variant, "444843")

local active_col = "rgb(" .. primary .. ")"
local inactive_col = "rgb(" .. outline .. ")"
local group_active_col = "rgba(" .. primary .. "cc)"
local group_inactive_col = "rgba(" .. outline .. "55)"

hl.config({
    xwayland = {
        enabled = true,
    },

    general = {
        gaps_in = gaps_in,
        gaps_out = gaps_out,
        border_size = border_width,
        col = {
            active_border = active_col,
            inactive_border = inactive_col,
        },
        resize_on_border = false,
        allow_tearing = allow_tearing,
        layout = layout_mode,
    },

    render = {
        direct_scanout = 1,
    },

    dwindle = {
        preserve_split = true,
        special_scale_factor = 0.88,
    },

    master = {
        special_scale_factor = 0.88,
    },

    decoration = {
        rounding = rounded,
        rounding_power = 2,
        active_opacity = active_opacity,
        inactive_opacity = inactive_opacity,
        dim_special = 0.65,

        shadow = {
            enabled = false,
        },

        blur = {
            enabled = blur_enabled,
            size = 6,
            passes = 2,
            vibrancy = 0.1696,
            new_optimizations = true,
            ignore_opacity = true,
            special = false,
        },
    },

    misc = {
        vfr = true,
        vrr = vrr_mode,
        animate_manual_resizes = false,
        animate_mouse_windowdragging = false,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        on_focus_under_fullscreen = 1,
        focus_on_activate = true,
        always_follow_on_dnd = true,
    },

    group = {
        insert_after_current = true,
        col = {
            border_active = group_active_col,
            border_inactive = group_inactive_col,
            border_locked_active = group_active_col,
            border_locked_inactive = group_inactive_col,
        },
        groupbar = {
            enabled = false,
        },
    },
})
