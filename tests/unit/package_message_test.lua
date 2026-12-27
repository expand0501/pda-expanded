-- "No disassembly messages": the content of a supply package is reported with the same text id and stays
local T = require("harness")

T.test("the parts list of an item is hidden, the content of a package is shown", function()
	local shown, on = {}, true
	local menu = { set_item_news = function(_, _, text, name) shown[#shown + 1] = text .. "/" .. tostring(name) end }
	local utils = { delay_event = function() return "done" end }
	local env = T.load_script("../../00 Core/gamedata/scripts/pdax_disassembly_messages", { actor_menu = menu, utils_item = utils,
		hpio_mcm = { get = function() return on end }, ui_item = { get_sec_name = function(s) return s:upper() end },
		level = { object_by_id = function(id) return id == 5 and { section = function() return "box" end } or nil end } })
	env.on_game_start()
	menu.set_item_news("success", "weapon_ammo", "st_dis_text_11", "SAW")
	T.eq(#shown, 0)
	T.eq(utils.delay_event({}, { 5 }, "package_content", true, 5), "done")
	menu.set_item_news("success", "weapon_ammo", "st_dis_text_11", "SAW")
	menu.set_item_news("success", "weapon_ammo", "st_dis_text_11", "BOX")
	menu.set_item_news("success", "weapon_ammo", "st_dis_text_11", "BOX")
	T.eq(table.concat(shown, ","), "st_dis_text_11/BOX")
	utils.delay_event({}, nil, "bolts_pack", false, 5)
	menu.set_item_news("fail", "weapon_ammo", "st_dis_text_3", nil)
	T.eq(#shown, 2)
end)

return T.run()
