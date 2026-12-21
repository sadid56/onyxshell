
local function file_exists(path)
	local f = io.open(path, "r")
	if f then
		f:close()
		return true
	end
	return false
end

terminal = os.getenv("HOME") .. "/.config/hypr/scripts/terminal.sh"
fileManager = file_exists("/usr/bin/dolphin") and "dolphin" or "nautilus"
browser = "firefox"
hl.env("TERMINAL", terminal)
hl.env("BROWSER", browser)
