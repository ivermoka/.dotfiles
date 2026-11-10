local awful = require("awful")
local gears = require("gears")

local audio = {}

local SCRIPT = gears.filesystem.get_configuration_dir() .. "modules/widgets/audio.sh"

function audio.show_menu()
	awful.spawn({ SCRIPT }, false)
end

return audio
