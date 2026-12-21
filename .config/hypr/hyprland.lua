package.loaded["lua.overrides"] = nil
package.loaded["lua.monitors"] = nil
package.loaded["lua.programs"] = nil
package.loaded["lua.env"] = nil
package.loaded["lua.autostart"] = nil
package.loaded["lua.dropdown"] = nil
package.loaded["lua.keybinds"] = nil
package.loaded["lua.windowrules"] = nil
package.loaded["lua.settings"] = nil
package.loaded["lua.input"] = nil
package.loaded["lua.animation"] = nil
package.loaded["theme.colors"] = nil

local ok, overrides = pcall(require, "lua.overrides")
if not ok or type(overrides) ~= "table" then
    if not ok then print("Ignoring invalid overrides: " .. tostring(overrides)) end
    package.loaded["lua.overrides"] = {}
end

require("lua.monitors")
require("lua.programs")
require("lua.env")
require("lua.autostart")
require("lua.keybinds")
require("lua.windowrules")
require("lua.settings")
require("lua.input")
require("lua.animation")
