
local ov = require("lua.overrides")
local scale = tonumber(ov.monitor_scale) or "auto"
local vrr = tonumber(ov.vrr_mode)
local custom = os.getenv("HOME") .. "/.config/hypr/monitors.local.lua"

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = tostring(scale),
})

if type(ov.monitors) == "table" then
    for output, mode in pairs(ov.monitors) do
        if type(output) == "string" and output ~= "" and type(mode) == "string" and mode ~= "" then
            local cfg = {
                output = output,
                mode = mode,
                position = "auto",
                scale = tostring(scale),
            }
            if vrr then cfg.vrr = vrr end
            hl.monitor(cfg)
        end
    end
end

local file = io.open(custom, "r")
if file then
    file:close()
    local ok, err = pcall(dofile, custom)
    if not ok then print("Ignoring monitor overrides: " .. tostring(err)) end
end
