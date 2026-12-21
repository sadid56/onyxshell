local has_ov, ov = pcall(require, "lua.overrides")
local scale = (has_ov and type(ov) == "table" and type(ov.monitor_scale) == "number") and ov.monitor_scale or 1

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = scale,
})
