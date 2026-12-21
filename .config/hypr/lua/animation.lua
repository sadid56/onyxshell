local has_ov, ov = pcall(require, "lua.overrides")
local anim_enabled = not (has_ov and type(ov) == "table" and ov.animations_enabled == false)

hl.config({
    animations = {
        enabled = anim_enabled,
    },
})

hl.curve("smooth_decel", { type = "bezier", points = { {0.2, 0.95}, {0.3, 1.0} } })
hl.curve("md3_accel",    { type = "bezier", points = { {0.3, 0.0}, {0.8, 0.15} } })

hl.animation({ leaf = "windows",          enabled = true, speed = 3.0, bezier = "smooth_decel", style = "popin 80%" })
hl.animation({ leaf = "windowsIn",        enabled = true, speed = 3.0, bezier = "smooth_decel", style = "popin 80%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 2.5, bezier = "smooth_decel", style = "popin 80%" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 3.2, bezier = "smooth_decel" })
hl.animation({ leaf = "border",           enabled = true, speed = 8.0, bezier = "default" })
hl.animation({ leaf = "fade",             enabled = true, speed = 3.0, bezier = "smooth_decel" })
hl.animation({ leaf = "fadeIn",           enabled = true, speed = 3.0, bezier = "smooth_decel" })
hl.animation({ leaf = "fadeOut",          enabled = true, speed = 2.5, bezier = "smooth_decel" })
hl.animation({ leaf = "fadeSwitch",       enabled = false })
hl.animation({ leaf = "fadeShadow",       enabled = false })
hl.animation({ leaf = "fadeDim",          enabled = false })
hl.animation({ leaf = "fadeLayers",       enabled = false })
hl.animation({ leaf = "fadeLayersIn",     enabled = false })
hl.animation({ leaf = "fadeLayersOut",    enabled = false })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 3.4, bezier = "smooth_decel", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.2, bezier = "smooth_decel", style = "slidevert" })
hl.animation({ leaf = "layers",           enabled = false })
hl.animation({ leaf = "layersIn",         enabled = false })
hl.animation({ leaf = "layersOut",        enabled = false })
