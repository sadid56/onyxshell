local callbacks, commands, options = {}, {}, {}
local active, group_target
local bind_counts = {}
local stub = {}
setmetatable(stub, {
    __index = function() return stub end,
    __call = function() return stub end,
})

package.loaded["lua.dropdown"] = function() end
hl = setmetatable({
    bind = function(key, callback, flags)
        bind_counts[key] = (bind_counts[key] or 0) + 1
        callbacks[key] = callback
        options[key] = flags
    end,
    dsp = setmetatable({
        exec_cmd = function(command) return { cmd = command } end,
        group = setmetatable({
            next = function() return "group.next" end,
            prev = function() return "group.prev" end,
        }, { __index = stub }),
        window = setmetatable({
            cycle_next = function(opts) return opts and opts.prev and "window.prev" or "window.next" end,
        }, { __index = stub }),
    }, { __index = stub }),
    get_active_window = function() return active end,
    dispatch = function(command)
        table.insert(commands, command)
        if command == "group.next" or command == "group.prev" then active = group_target end
    end,
}, { __index = stub })

dofile(".config/hypr/lua/keybinds.lua")
assert(options.Super_L.release and options.Super_L.non_consuming and not options.Super_L.transparent)
assert(not callbacks.Alt_L and not callbacks.Alt_R, "retired switcher release handlers still bound")
assert(bind_counts["SUPER + A"] == 1, "SUPER + A must be bound once without conflicts")
assert(bind_counts["Super_L"] == 1, "Super_L must be bound once without conflicts")
assert(callbacks["ALT + SPACE"].cmd == "qs ipc call shell toggleDashboard", "ALT + SPACE launcher binding mismatch")
assert(callbacks.Super_L.cmd == "qs ipc call shell toggleOverview current", "Super_L overview binding mismatch")
assert(callbacks["SUPER + A"].cmd == "qs ipc call shell toggleOverview all", "SUPER + A overview binding mismatch")
assert(callbacks["SUPER + slash"].cmd == "qs ipc call shell toggleKeybinds", "SUPER + / keybinds popup binding mismatch")

local function check_cycle(key, before, after, expected)
    commands, active, group_target = {}, before, after
    assert(bind_counts[key] == 1)
    callbacks[key]()
    assert(table.concat(commands, ",") == expected, key .. " dispatched " .. table.concat(commands, ","))
end

-- Hyprland cycles the group first. Fall back only if focus stayed put or disappeared.
check_cycle("ALT + Tab", { address = "a" }, { address = "b" }, "group.next")
check_cycle("ALT + SHIFT + Tab", { address = "b" }, { address = "a" }, "group.prev")
check_cycle("ALT + Tab", { address = "a" }, { address = "a" }, "group.next,window.next")
check_cycle("ALT + SHIFT + Tab", { address = "b" }, nil, "group.prev,window.prev")
check_cycle("ALT + Tab", nil, nil, "group.next,window.next")
print("Switcher tests passed")
