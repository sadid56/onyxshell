local callbacks, commands, options, timer = {}, {}, {}
local stub = {}
setmetatable(stub, {
    __index = function() return stub end,
    __call = function() return stub end,
})

package.loaded["lua.dropdown"] = function() end
hl = setmetatable({
    bind = function(key, callback, flags)
        callbacks[key] = callback
        options[key] = flags
    end,
    exec_cmd = function(command) table.insert(commands, command) end,
    timer = function(callback)
        timer = { fire = callback, set_enabled = function(_, enabled) assert(not enabled); timer = nil end }
        return timer
    end,
}, { __index = stub })

dofile(".config/hypr/lua/keybinds.lua")
assert(options.Super_L.release and options.Super_L.non_consuming and not options.Super_L.transparent)
assert(options.Alt_L.transparent and options.Alt_R.transparent)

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
