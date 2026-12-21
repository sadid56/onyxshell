local windows, timers = {}, {}
local spawned, toggled = 0, 0
local opened, workspace

hl = {
    on = function(event, callback)
        assert(event == "window.open")
        opened = callback
    end,

    timer = function(callback, options)
        timers[options.timeout] = callback
        return callback
    end,

    get_windows = function(filter)
        assert(filter.class == "kitty-dropdown")
        return windows
    end,

    get_active_special_workspace = function()
        return workspace
    end,

    exec_cmd = function(command)
        assert(command:find("terminal.sh --class kitty-dropdown", 1, true))
        spawned = spawned + 1
    end,

    config = function() end,
    dsp = { workspace = { toggle_special = function(name) return name end } },

    dispatch = function(name)
        assert(name == "dropdown")
        toggled = toggled + 1
    end,
}

local toggle = dofile(".config/hypr/lua/dropdown.lua")
toggle()
toggle()
assert(spawned == 1)
timers[120]()
toggle()
opened({ class = "firefox" })
assert(spawned == 1 and not timers[20])

windows[1] = { class = "kitty-dropdown" }
opened(windows[1])
timers[20]()
assert(toggled == 1)
toggle()
assert(toggled == 2 and spawned == 1)

timers[120]()
windows = {}
toggle()
workspace = { name = "special:dropdown" }
opened({ class = "kitty-dropdown" })
timers[20]()
assert(toggled == 2 and spawned == 2)
print("Dropdown tests passed")
