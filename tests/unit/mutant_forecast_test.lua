-- The mutant forecast of Map Labels (pdax_mutant_forecast.script): task, shop, installing, saving
local T = require("harness")
local PARTS = "../../62 Map Labels/gamedata/scripts/"
local TASK, DONE = "yan_stalker_sakharov_task_4", 2

local function setup(options)
	local w = { callbacks = {}, given = {}, stock = {}, news = {}, released = {}, distance = 2, pda = 100, models = {} }
	local function section(id) return w.models[id] or "device_pda_2" end
	local function object(id) return { id = function() return id end, section = function() return section(id) end } end
	local sakharov = object(7)
	sakharov.position = function() return { distance_to = function() return w.distance end } end
	w.sakharov, w.object = sakharov, object
	w.options = { level_info = true, mutants_need_upgrade = true }
	for k, v in pairs(options or {}) do w.options[k] = v end
	w.env = T.load_script(PARTS .. "pdax_mutant_forecast", {
		AC_ID = 0,
		task = { completed = DONE, fail = 1 },
		pdax_map_labels = { get = function(key) return w.options[key] end },
		game = { translate_string = function(id) return id end },
		RegisterScriptCallback = function(name, f) w.callbacks[name] = f end,
		get_story_object = function() return w.online ~= false and sakharov or nil end,
		alife_object = function(id)
			if w.models[id] ~= false then return { section_name = function() return section(id) end } end
		end,
		get_story_object_id = function() return 7 end,
		alife_create_item = function(sec) w.given[#w.given + 1] = sec end,
		alife_release = function(obj) w.released[#w.released + 1] = obj:id() end,
		news_manager = { relocate_item = function() end },
		trader_autoinject = { spawn_items = function(npc, items, check) w.stock[#w.stock + 1] = { npc:id(), items.pdax_mutant_database, check } end },
		db = { actor = {
			position = function() end,
			item_in_slot = function() return w.pda and object(w.pda) end,
			give_game_news = function(_, _, text) w.news[#w.news + 1] = text end,
		} },
	})
	w.env.on_game_start()
	w.task = function(id, state) w.callbacks.actor_on_task_callback(nil, state or DONE, nil, id or TASK) end
	w.knows = function(id) return w.env.knows_mutants(object(id)) end
	return w
end

T.test("the first completion gives the item, later ones don't", function()
	local w = setup()
	w.task("another_task") w.task(TASK, 1)
	T.eq(#w.given, 0)
	w.task() w.task()
	T.eq(#w.given, 1) T.eq(w.given[1], "pdax_mutant_database") T.eq(table.concat(w.news, ","), "pdax_mf_got")
end)

T.test("turned in from the PDA: no item, but he sells it", function()
	for _, case in ipairs({ { distance = 500 }, { online = false } }) do
		local w = setup()
		w.distance, w.online = case.distance or 2, case.online
		w.task()
		T.eq(#w.given, 0) T.eq(table.concat(w.news, ","), "pdax_mf_sold")
		w.callbacks.trader_on_restock(w.sakharov)
		T.eq(#w.stock, 1)
	end
end)

T.test("the shop: only Sakharov, only after the task", function()
	local w = setup()
	w.callbacks.trader_on_restock(w.sakharov)
	T.eq(#w.stock, 0)
	w.task()
	w.callbacks.trader_on_restock(w.object(8))
	T.eq(#w.stock, 0)
	w.callbacks.trader_on_restock(w.sakharov)
	T.eq(#w.stock, 1) T.eq(w.stock[1][2], 1) T.eq(w.stock[1][3], true)
end)

T.test("option or pop-up off: no item, no shop", function()
	for _, key in ipairs({ "level_info", "mutants_need_upgrade" }) do
		local w = setup({ [key] = false })
		w.task() w.callbacks.trader_on_restock(w.sakharov)
		T.eq(#w.given + #w.stock + #w.news, 0, key)
	end
end)

T.test("installing: one PDA, the stick is used up only when it works", function()
	local w = setup()
	w.pda = nil
	w.env.install(w.object(50))
	T.eq(#w.released, 0) T.eq(w.news[1], "pdax_mf_no_pda")
	w.pda = 100
	w.env.install(w.object(50))
	T.eq(w.released[1], 50) T.eq(w.knows(100), true) T.eq(w.knows(101), false) T.eq(w.env.knows_mutants(nil), false)
	w.env.install(w.object(51))
	T.eq(#w.released, 1) T.eq(w.news[3], "pdax_mf_has_it")
	w.pda = 101
	w.env.install(w.object(51))
	T.eq(w.knows(101), true)
end)

-- The game sends no event when a PDA is removed (class D_PDA)
T.test("a removed PDA: another model with its id has no upgrade, at once and after a load", function()
	local w = setup()
	w.env.install(w.object(50))
	w.models[100] = "device_pda_3"
	T.eq(w.knows(100), false)
	w.callbacks.actor_on_first_update()
	w.models[100] = nil
	T.eq(w.knows(100), false)
end)

T.test("a removed PDA is forgotten at the next load, the others stay", function()
	local w = setup()
	w.env.install(w.object(50))
	w.pda = 101
	w.env.install(w.object(51))
	w.models[100] = false
	w.callbacks.actor_on_first_update()
	w.models[100] = nil		-- a new PDA of the same model gets the id
	T.eq(w.knows(100), false) T.eq(w.knows(101), true)
end)

T.test("a test save from before the release: true becomes the model", function()
	local w = setup()
	w.callbacks.load_state({ pdax_mutant_forecast = { pdas = { [100] = true } } })
	w.callbacks.actor_on_first_update()
	T.eq(w.knows(100), true)
end)

T.test("saved and loaded, also a save without our data", function()
	local w, m = setup(), {}
	w.task() w.env.install(w.object(50))
	w.callbacks.save_state(m)
	local again = setup()
	again.callbacks.load_state(m)
	T.eq(again.knows(100), true)
	again.task()
	T.eq(#again.given, 0)
	again.callbacks.load_state({})
	T.eq(again.knows(100), false)
	again.task()
	T.eq(#again.given, 1)
end)

return T.run()
