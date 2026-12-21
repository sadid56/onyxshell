
local ov = require("lua.overrides")
local scale = tonumber(ov.monitor_scale) or "auto"
local custom = os.getenv("HOME") .. "/.config/hypr/monitors.local.lua"
local file = io.open(custom, "r")

if file then
    file:close()
    local ok, err = pcall(dofile, custom)
    if not ok then print("Ignoring monitor overrides: " .. tostring(err)) end
end

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = tostring(scale),
})
