local class = "kitty-dropdown"
local cooldown, pending, settle

local function toggle()
    hl.dispatch(hl.dsp.workspace.toggle_special("dropdown"))
end

local function show_if_hidden()
    settle = nil
    local workspace = hl.get_active_special_workspace()
    if not workspace or (workspace.name ~= "special:dropdown" and workspace.name ~= "dropdown") then
        toggle()
    end
end

hl.on("window.open", function(window)
    if not pending or window.class ~= class then return end

    pending = nil
    settle = hl.timer(show_if_hidden, { type = "oneshot", timeout = 20 })
end)

return function()
    if cooldown or pending or settle then return end

    cooldown = hl.timer(function()
        cooldown = nil
    end, { type = "oneshot", timeout = 120 })

    hl.config({ decoration = { dim_special = 0.0, blur = { special = false } } })
    if #hl.get_windows({ class = class }) > 0 then
        toggle()
        return
    end

    pending = hl.timer(function()
        pending = nil
    end, { type = "oneshot", timeout = 2000 })

    hl.exec_cmd('~/.config/hypr/scripts/terminal.sh --class kitty-dropdown -o background_opacity=1.0 -o background_blur=0')
end
