-- The track keys change the radio station (00, pdax_radio_keys)
local T = require("harness")

local NEXT, PREV = 11, 12

local function setup(count, now, player_on)
	local on_key, picked
	local marks = {}
	for i = 1, count do marks[i] = i == now end
	T.load_script("../../00 Core/gamedata/scripts/pdax_radio_keys", {
		key_bindings = { kCUSTOM11 = NEXT, kCUSTOM12 = PREV },
		dik_to_bind = function(key) return key end,
		RegisterScriptCallback = function(_, f) on_key = f end,
		ui_pda_radio_tab = {
			get_ui = function() return { radio_display_ch = marks } end,
			get_plyr_param = function() return { state = player_on or false } end,
			action_radio_ch = function(n) picked = n end,
		},
	}).on_game_start()
	return function(key) picked = nil on_key(key) return picked end
end

T.test("next and previous station, round at both ends, for 2 and for 36 stations", function()
	for _, count in ipairs({ 2, 36 }) do
		T.eq(setup(count, 1)(NEXT), 2)
		T.eq(setup(count, count)(NEXT), 1)
		T.eq(setup(count, 2)(PREV), 1)
		T.eq(setup(count, 1)(PREV), count)
	end
end)

T.test("no station selected yet: the first or the last one", function()
	T.eq(setup(36)(NEXT), 1)
	T.eq(setup(36)(PREV), 36)
end)

T.test("other keys, and the music player, stay the game's", function()
	T.eq(setup(36, 3)(10), nil)
	T.eq(setup(36, 3, true)(NEXT), nil)
end)

return T.run()
