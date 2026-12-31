local T = require("harness")

-- 2.5.8: corpse quests ("Recover <trader>'s Shipment") show the picture of the item the quest spawned
local function setup(item_section, listed)
	local vars, saved_calls = {}, 0
	local class = { give_task = function() end, get_icon_name = function() return "ui_iconsTotal_storyline" end }
	local module_state = { ["rioc_task"] = { item_id = 77 } }
	T.load_script("../../02 Quest item pictures/gamedata/scripts/zzz_quest_item_pictures", {
		ini_file = function()
			return { line_exist = function(_, _, key) return key == listed end }
		end,
		printf = function() end,
		tasks_fetch = { postpone_fetch_for_next_frame = function() end },
		task_functor = { general_fetch_task = function() end, general_warfare_fetch_task = function() end },
		task_objects = { CGeneralTask = class },
		hpio_mcm = { get = function() return true end },
		db = { actor = {} },
		task_manager = { task_ini = { r_string_ex = function(_, id, key)
			if id:find("^multi") then return ({ status_functor = "multifetch_status_functor", required_item_1 = "prt_i_copper", required_item_2 = id:sub(7) })[key] end
			local carried = ({
				stash_task = { status_functor = "drx_sl_quest_item_task_status", on_job_descr = "%=drx_sl_create_quest_stash(stash_task:2)%" },
				stash_bare = { status_functor = "drx_sl_quest_item_task_status" },
				lab_task = { status_functor = "drx_sl_retrieve_item_task_status", status_functor_params = "drx_x18_documents" },
				lab_three = { status_functor = "drx_sl_retrieve_item_task_status", status_functor_params = "lx8_history_documents, lx8_history_2_documents" },
				lab_bare = { status_functor = "drx_sl_retrieve_item_task_status" },
				delivery = { status_functor = "delivery_task" },
			})[id]
			if carried then return carried[key] end
			return id == "rioc_task" and "recover_item_on_corpse_status_functor" or "other"
		end } },
		load_var = function(_, key) return vars[key] end,
		save_var = function(_, key, value) vars[key] = value saved_calls = saved_calls + 1 end,
		alife_object = function(id)
			if id == 77 and item_section then return { section_name = function() return item_section end } end
		end,
		tasks_recover_item_on_corpse = { save_state = function(m) m.tasks_rioc = module_state end },
	}).on_game_start()
	return class, vars, function() return saved_calls end, module_state
end

T.test("corpse quest shows its item's picture and keeps it after the item is gone", function()
	local class, vars, calls = setup("af_fireball", "af_fireball")
	T.eq(class.get_icon_name({ id = "rioc_task" }), "qip_af_fireball")
	T.eq(vars["rioc_task_qip_item"].section, "af_fireball")
	T.eq(vars["rioc_task_qip_item"].id, 77)
	T.eq(calls(), 1)
	T.eq(class.get_icon_name({ id = "rioc_task" }), "qip_af_fireball")
	T.eq(calls(), 1)
end)

T.test("repeated corpse quest with another item shows the new item", function()
	local class, vars, calls, state = setup("af_fireball", "af_fireball")
	T.eq(class.get_icon_name({ id = "rioc_task" }), "qip_af_fireball")
	state["rioc_task"].item_id = 78 -- the quest ran again with item 78 (same section lookup is stubbed per id below)
	vars["rioc_task_qip_item"].section = "af_old" -- what the first run left behind
	T.eq(class.get_icon_name({ id = "rioc_task" }), "ui_iconsTotal_storyline") -- item 78 unknown: no stale picture of the old item
end)

T.test("corpse quest keeps the quest's own picture for an item without one, or before the item exists", function()
	local class = setup("af_other", "af_fireball")
	T.eq(class.get_icon_name({ id = "rioc_task" }), "ui_iconsTotal_storyline")
	class = setup(nil, "af_fireball")
	T.eq(class.get_icon_name({ id = "rioc_task" }), "ui_iconsTotal_storyline")
end)

T.test("other quests are not touched", function()
	local class = setup("af_fireball", "af_fireball")
	T.eq(class.get_icon_name({ id = "other_task" }), "ui_iconsTotal_storyline")
end)

T.test("a quest for several items shows the first required one that has a picture", function()
	local class = setup(nil, "medkit_army")
	T.eq(class.get_icon_name({ id = "multi_medkit_army" }), "qip_medkit_army")
	T.eq(class.get_icon_name({ id = "multi_prt_i_scrap" }), "ui_iconsTotal_storyline")
end)

T.test("a stash quest shows the item its config names, without a saved variable", function()
	T.eq(setup(nil, "drx_sl_quest_item_2").get_icon_name({ id = "stash_task" }), "qip_drx_sl_quest_item_2")
	T.eq(setup(nil, "drx_sl_quest_item_1").get_icon_name({ id = "stash_task" }), "ui_iconsTotal_storyline")
	T.eq(setup(nil, "drx_sl_quest_item_2").get_icon_name({ id = "stash_bare" }), "ui_iconsTotal_storyline")
end)

T.test("a laboratory quest shows its documents, the first of several", function()
	T.eq(setup(nil, "drx_x18_documents").get_icon_name({ id = "lab_task" }), "qip_drx_x18_documents")
	T.eq(setup(nil, "lx8_history_documents").get_icon_name({ id = "lab_three" }), "qip_lx8_history_documents")
	T.eq(setup(nil, "drx_x18_documents").get_icon_name({ id = "lab_bare" }), "ui_iconsTotal_storyline")
end)

T.test("a delivery quest shows the package that was drawn, and the new one when it repeats", function()
	local class, vars = setup(nil, "quest_package_4")
	T.eq(class.get_icon_name({ id = "delivery" }), "ui_iconsTotal_storyline") -- not described yet
	vars.delivery = { item_1_sec = "quest_package_4" }
	T.eq(class.get_icon_name({ id = "delivery" }), "qip_quest_package_4")
	vars.delivery = { item_1_sec = "quest_package_5" } -- no picture in this test
	T.eq(class.get_icon_name({ id = "delivery" }), "ui_iconsTotal_storyline")
	vars.delivery = true -- some other mod's value under the same name
	T.eq(class.get_icon_name({ id = "delivery" }), "ui_iconsTotal_storyline")
end)

-- 3.7.0-test7: the location message of a stash quest, sent by the game's own script or by the Better Taskboard's replacement
local ANOMALY = "../../../../../reference/anomaly-1.5.3/scripts/"
local function stash_message(sender, listed, broken)
	local events, sent, vars = {}, {}, {}
	local ini = { r_string_ex = function(_, _, key)
		return ({ title = "stash_title", icon = "general_icon", status_functor = "drx_sl_quest_item_task_status",
			on_job_descr = "%=drx_sl_create_quest_stash(stash_task:2)%" })[key]
	end }
	local on_load
	local box = { clsid = function() return 5 end, m_game_vertex_id = 3 }
	local G = {
		printf = function() end, printdbg = function() end, printe = function() end,
		xr_effects = {}, task_functor = {}, task_status_functor = {}, tasks_fetch = {}, clsid = { inventory_box_s = 5 },
		blacklist_helper = false, pda_taskboard = false, pda_taskboard_cards = false, tasks_assault = false, task_objects = false,
		ini_file = function() return { line_exist = function(_, _, key) return key == listed end } end,
		hpio_mcm = { get = function() return true end },
		task_manager = { task_ini = ini },
		game = { translate_string = function(id) if broken then error("no text") end return id end },
		db = { actor = { give_talk_message2 = function(_, title, text, icon, _, id) sent[#sent + 1] = { title = title, text = text, icon = icon, id = id } end } },
		game_graph = function() return { vertex = function() return { level_id = function() return 3 end } end } end,
		level = { name = function() return "level_9" end },
		alife = function() return { level_name = function(_, id) return "level_" .. id end } end,
		alife_object = function(id) return id == 11 and box or nil end,
		treasure_manager = { caches = { [11] = false }, box_in_valid_map = function() return true end, get_random_stash = function() return 11 end },
		load_var = function(_, k) return vars[k] end, save_var = function(_, k, v) vars[k] = v end,
		RegisterScriptCallback = function(_, f) on_load = f end,
		CreateTimeEvent = function(_, act, _, f, ...) events[#events + 1] = { act = act, f = f, p = { ... } } end,
	}
	G.tasks_stash = T.load_script(ANOMALY .. "tasks_stash", G)
	T.load_script("../../02 Quest item pictures/gamedata/scripts/zzz_quest_item_pictures", G).on_game_start()
	if sender == "taskboard" then
		local original = G.xr_effects.drx_sl_create_quest_stash
		T.load_script("../../20 Better Taskboard/gamedata/scripts/z_taskboard_fast_stash", G).on_game_start()
		on_load()
		T.ok(G.xr_effects.drx_sl_create_quest_stash ~= original, "the taskboard's function is in place")
	end
	G.xr_effects.drx_sl_create_quest_stash(G.db.actor, nil, { "stash_task", "2" })
	T.eq(#events, 1)
	T.eq(G.task_manager.task_ini, ini) -- nothing swapped while the message waits
	local done = events[1].f(unpack(events[1].p))
	T.eq(G.task_manager.task_ini, ini)
	T.eq(done, true) -- else the game sends it again every frame
	return sent, G, events
end

for _, sender in ipairs{ "game", "taskboard" } do
	T.test("the stash location message shows the item, sent by the " .. sender, function()
		local sent = stash_message(sender, "drx_sl_quest_item_2")
		T.eq(#sent, 1)
		T.eq(sent[1].icon, "qip_drx_sl_quest_item_2")
		T.eq(sent[1].title, "stash_title")
		T.eq(sent[1].text, "st_location level_3")
		if sender == "taskboard" then T.eq(sent[1].id, "stash_task") end -- plain Anomaly sends none
		T.eq(stash_message(sender, "other_item")[1].icon, "general_icon")
	end)
	T.test("an error in the stash message puts the real config back, sent by the " .. sender, function()
		T.eq(#stash_message(sender, "drx_sl_quest_item_2", true), 0)
	end)
end

T.test("other events of the stash script pass through unchanged", function()
	local _, G, events = stash_message("game", "drx_sl_quest_item_2")
	local f = function() end
	G.tasks_stash.CreateTimeEvent(0, "something_else", 0, f, 7)
	T.eq(events[2].f, f)
	T.eq(events[2].p[1], 7)
end)

return T.run()
