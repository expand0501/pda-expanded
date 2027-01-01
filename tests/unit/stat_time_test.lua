-- A save dated before the configured start date shows an unknown playtime on the statistic screen (00, pdax_stat_time)
local T = require("harness")

local function setup(seconds)
	local pda = { get_time_elapsed = function() return "game text" end }
	T.load_script("../../00 Core/gamedata/scripts/pdax_stat_time", {
		pda = pda,
		level = { get_start_time = function() return {} end },
		game = {
			get_game_time = function() return { diffSec = function() return seconds end } end,
			translate_string = function(id) return id end,
		},
	}).on_game_start()
	return pda.get_time_elapsed()
end

T.test("a negative playtime shows the Unknown string", function()
	T.eq(setup(-1467512), "st_pdax_time_unknown")
	T.eq(setup(-1), "st_pdax_time_unknown")
end)

T.test("zero and positive playtime stay the game's text", function()
	T.eq(setup(0), "game text")
	T.eq(setup(90000), "game text")
end)

return T.run()
