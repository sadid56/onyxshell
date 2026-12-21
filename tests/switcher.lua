local callbacks, commands, options, timer = {}, {}, {}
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
    }, { __index = stub }),
    exec_cmd = function(command) table.insert(commands, command) end,
    timer = function(callback)
        timer = { fire = callback, set_enabled = function(_, enabled) assert(not enabled); timer = nil end }
        return timer
    end,
}, { __index = stub })

dofile(".config/hypr/lua/keybinds.lua")
assert(options.Super_L.release and options.Super_L.non_consuming and not options.Super_L.transparent)
assert(options.Alt_L.transparent and options.Alt_R.transparent)
assert(bind_counts["SUPER + A"] == 1, "SUPER + A must be bound once without conflicts")
assert(bind_counts["Super_L"] == 1, "Super_L must be bound once without conflicts")
assert(callbacks["ALT + SPACE"].cmd == "qs ipc call shell toggleDashboard", "ALT + SPACE launcher binding mismatch")
assert(callbacks.Super_L.cmd == "qs ipc call shell toggleOverview current", "Super_L overview binding mismatch")
assert(callbacks["SUPER + A"].cmd == "qs ipc call shell toggleOverview all", "SUPER + A overview binding mismatch")
assert(callbacks["SUPER + slash"].cmd == "qs ipc call shell toggleKeybinds", "SUPER + / keybinds popup binding mismatch")

callbacks["ALT + SHIFT + Tab"]()
callbacks.Alt_L()
assert(timer == nil and commands[1] == "qs ipc call shell switchNow -1")
callbacks["ALT + Tab"]()
callbacks["ALT + Tab"]()
timer.fire()
callbacks.Alt_R()
assert(commands[2] == "qs ipc call shell switchWindow 2")
assert(commands[3] == "qs ipc call shell closeAltTab")
assert(#commands == 3)
print("Switcher tests passed")
