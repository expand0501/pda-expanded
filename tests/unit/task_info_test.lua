-- Offline tests for Active Task Info (part 13) and the shared state of a task (pdax_task_state, 00): the real scripts, a fake engine
local T = require("harness")

local GREEN_SPOT = "atue_return_task_location"

-- opt: own_list (Better Tasklist installed), mcm (values by option), imt, factors (GAMMA's level table), dogma
local function world(opt)
	opt = opt or {}
	local w = { companions = {}, now = 0, cb = {}, info = {}, engine = {}, ini = {}, vars = {}, items = {}, walks = 0, messages = {}, news_sent = {}, logs = {}, levels = { [7] = "l01_escape" } }
	local function person(id, name, comm)
		return { id = id, m_game_vertex_id = id, clsid = function() return 1 end, community = function() return comm end, character_name = function() return name end,
			position = opt.pos and opt.pos[id] }
	end
	w.objects = {
		[7] = person(7, "Petrenko", "dolg"), [8] = person(8, "Bruno", "bandit"),
		[20] = { id = 20, m_game_vertex_id = 20, clsid = function() return 99 end, commander_id = function() return 8 end, squad_members = function()
			local n = 0
			return function() n = n + 1 return n <= 5 and { id = 8 } or nil end
		end },
		[30] = { id = 30, m_game_vertex_id = 30, clsid = function() return 50 end, section_name = function() return "bloodsucker_normal" end },
	}
	local factors = opt.factors
	local env = {
		time_global = function() return w.now end,
		db = { actor = {
			get_task = function(_, id) return w.engine[id] end,
			iterate_belt = function(_, f) for _, it in ipairs(w.belt or {}) do f(nil, it) end end,
			is_talking = function() return w.talking or false end,
			give_game_news = function(_, _, text) w.news_sent[#w.news_sent + 1] = text end,
			iterate_inventory = function(_, f) w.walks = w.walks + 1 for _, it in ipairs(w.items) do f(nil, it) end end,
			give_talk_message2 = function(_, _, text) w.messages[#w.messages + 1] = text end,
			character_community = function() return "stalker" end,
		} },
		game = { translate_string = function(s) return w.tr and w.tr(s) or s end, get_game_time = function() return { diffSec = function(_, t) return w.now - t end } end },
		level = { name = function() return "l12_stancia" end },
		load_var = function(_, k, d) local v = w.vars[k] if v == nil then return d end return v end,
		alife_object = function(id) assert(id, "alife_object(nil)") return w.objects[id] end,
		alife = function() return { level_name = function(_, id) return w.levels[id] or "level_" .. id end } end,
		game_graph = function() return { vertex = function(_, id) return { level_id = function() return id end } end } end,
		RegisterScriptCallback = function(name, f) w.cb[name] = f end,
		task_manager = {
			get_task_manager = function() return { task_info = w.info } end,
			task_ini = {
				r_string_ex = function(_, s, k) return w.ini[s] and w.ini[s][k] end,
				r_float_ex = function(_, s, k) return w.ini[s] and w.ini[s][k] end,
			},
		},
		game_difficulties = { get_eco_factor = function() return 1 end },
		game_relations = { is_factions_enemies = function(_, c) return c == "bandit" end, is_factions_friends = function() return false end },
		ranks = { get_se_obj_rank_name = function() return "veteran" end },
		clsid = { online_offline_group_s = 99 },
		task = { completed = 2, fail = 0 },
		IsStalker = function(_, c) return c == 1 end, IsTrader = function() return false end,
		axr_companions = { companion_squads = w.companions },
		pdax_task_giver = false,
		IsMonster = function(_, c) return c == 50 end,
		IsItem = function(_, s) return s == "matches" and 3 or nil end,
		ui_item = { get_sec_name = function(s) return s end },
		ini_sys = { section_exist = function() return true end, r_float_ex = function() return 1000 end },
		axr_task_manager = { bounties_by_id = {} }, txr_routes = { get_shortest_path_num = function() return 2 end },
		xr_effects = { reward_random_money = factors and function() return factors end or function() end },
		getFS = function() return { exist = function() return opt.own_list and {} or nil end } end,
		ui_mcm = { get = function(path) return opt.mcm and opt.mcm[path:match("[^/]+$")] end },
		news_manager = { send_task = function(_, kind, t) w.sent = kind .. ":" .. t.title end },
		printf = function(fmt, ...) w.logs[#w.logs + 1] = string.format(fmt, ...) end,
		USE_MARSHAL = true, imt_core = opt.imt or {}, zzzz_dogma_gui_compass_02_defs = opt.dogma or {}, tc_defs = opt.tc or {},		-- a missing name would become a stub that has everything
	}
	env.pdax_task_state = T.load_script("../../00 Core/gamedata/scripts/pdax_task_state", env)
	w.state = env.pdax_task_state
	w.news = env.news_manager
	w.mod = T.load_script("../../13 Active Task Info/gamedata/scripts/atue_journal", env)
	w.mod.on_game_start()
	env.opt = opt

	function w.task(id, ini, fields)
		w.ini[id] = ini or {}
		w.ini[id].stage_complete = w.ini[id].stage_complete or 1
		local t = { spots = 0 }
		function t:get_id() return id end
		function t:set_title(s) self.title = s end
		function t:set_description(s) self.descr = s end
		function t:set_priority(n) self.prio = n end
		function t:set_map_hint(s) self.hint = s end
		function t:change_map_location(spot, target) self.spot, self.target, self.spots, self.built_hint = spot, target, self.spots + 1, self.hint end
		function t:remove_map_locations() self.spot = nil end
		function t:get_map_location() return self.spot or "" end
		t.spot = "secondary_task_location"
		w.engine[id] = t
		local task = { id = id, t = t, stage = 0, status = "selected", current_title = id, current_descr = "text", spot = "secondary_task_location",
			prior = 3, task_giver_id = 7, inited_time = 0, icon = "icon" }
		for k, v in pairs(fields or {}) do task[k] = v end
		w.info[id] = task
		return task, t
	end
	function w.run(ms)
		for _ = 1, math.ceil((ms or 250) / 50) do w.now = w.now + 50 w.cb.actor_on_update() end
	end
	return w
end

local function plain(s) return (s:gsub("%%c%[[%d,]+%]", "")) end
local function has(s, part) T.ok(plain(s):find(part, 1, true), "'" .. part .. "' missing in: " .. plain(s)) end
local function lacks(s, part) T.ok(not plain(s):find(part, 1, true), "'" .. part .. "' is in: " .. plain(s)) end
local item_id = 0
local function item(section, uses) item_id = item_id + 1 local id = item_id return { id = function() return id end, section = function() return section end, get_remaining_uses = function() return uses end } end

T.test("state: ready at stage_complete (default 254, spy tasks too), delivery at stage 1, waypoint is no task", function()
	local w = world()
	w.ini.plain, w.ini.spy = {}, { stage_complete = 3, target_functor = "spy_task_target_functor" }
	w.ini.box = { stage_complete = 2, status_functor = "delivery_task" }
	T.eq(w.state.get("plain", { stage = 254 }), "ready")
	T.eq(w.state.get("plain", { stage = 1 }), "active")
	T.eq(w.state.is_ready("plain", { stage = 254, status = "completed" }), false)
	T.eq(w.state.get("spy", { stage = 2 }), "active", "the spy follows, the giver's dialog doesn't accept it yet")
	T.eq(w.state.get("spy", { stage = 3 }), "ready")
	T.eq(w.state.get("box", { stage = 0 }), "active")
	T.eq(w.state.get("box", { stage = 1 }), "deliver")
	T.eq(w.state.is_real("task_placeable_waypoint"), false)
end)

T.test("a task gets ready: tag, line, green marker with its hint, one message", function()
	local w = world()
	local task, t = w.task("hunt", {}, { current_target = 20 })
	w.run()
	T.eq(t.title, "hunt")
	has(t.descr, "st_atue_target: ")
	T.eq(t.spots, 0, "an active task keeps the game's marker")
	task.stage, task.current_target = 1, 7
	w.run(1500)
	T.eq(plain(t.title), "st_atue_tag_complete hunt")
	has(t.descr, "st_atue_ret_who_where")
	lacks(t.descr, "st_atue_target")
	T.eq(t.spot, GREEN_SPOT)
	T.eq(t.built_hint, "st_atue_hint_return", "the hint is there when the engine creates the marker")
	T.eq(#w.messages, 0)
	T.eq(table.concat(w.news_sent, "|"), "st_atue_notify_who")
	T.eq(t.spots, 1)
	local active, ready = w.mod.get_counts()
	T.eq(active, 0) T.eq(ready, 1)
end)

T.test("a task that is ready when the game is loaded sends no message", function()
	local w = world()
	w.task("done", {}, { stage = 1, current_target = 7 })
	w.run(1000)
	T.eq(#w.messages, 0)
end)

T.test("a save holds nothing of ours, the look comes back without a second message", function()
	local w = world()
	local task, t = w.task("hunt", {}, { current_target = 20 })
	w.run()
	task.stage, task.current_target = 1, 7
	w.run(1500)
	w.cb.save_state({})
	T.eq(t.title, "hunt") T.eq(t.descr, "text") T.eq(t.prio, 3) T.eq(t.hint, "") T.eq(t.spot, "secondary_task_location") T.eq(t.built_hint, "")
	w.run()
	T.eq(t.spot, GREEN_SPOT)
	w.run(1500)
	T.eq(#w.news_sent, 1)
end)

T.test("a task that ended keeps none of our texts", function()
	local w = world()
	local _, t = w.task("done", {}, { stage = 1, current_target = 7 })
	w.run()
	has(t.title, "st_atue_tag_complete")
	w.info.done = nil
	w.cb.actor_on_task_callback(t, 2)
	T.eq(t.title, "done") T.eq(t.descr, "text")
	w.run(1000)
	T.eq(t.title, "done")
end)

T.test("a new task is not touched by the callback, a repeated one gets our look again", function()
	local w = world()
	local task, t = w.task("again", {}, { stage = 1, current_target = 7 })
	w.run()
	w.cb.actor_on_task_callback(t, 1)
	has(t.title, "st_atue_tag_complete")
	w.cb.actor_on_task_callback(t, 0)
	task.stage = 255
	w.run()
	T.eq(t.title, "again")
	local _, t2 = w.task("again", {}, { stage = 1, current_target = 7 })
	w.run()
	has(t2.title, "st_atue_tag_complete")
end)

T.test("a green marker from an old save goes when the part is switched off", function()
	local w = world({ mcm = { enabled = false } })
	local _, t = w.task("done", {}, { stage = 1, current_target = 7 })
	t.spot = GREEN_SPOT
	w.run()
	T.eq(t.spot, "secondary_task_location")
	T.eq(w.mod.row_info("done", w.info.done), nil)
	T.eq(w.mod.sort_rank("done", w.info.done), nil)
end)

T.test("no green marker for the main story, for a target that is not the giver, and for a delivery", function()
	local w = world()
	local _, story = w.task("story", {}, { stage = 1, current_target = 7, storyline = true })
	local _, other = w.task("other", {}, { stage = 1, current_target = 8 })
	local _, box = w.task("box", { stage_complete = 2, status_functor = "delivery_task" }, { stage = 1, current_target = 8 })
	w.run()
	T.eq(story.spots, 0) T.eq(other.spots, 0) T.eq(box.spots, 0)
	T.eq(plain(box.title), "st_atue_tag_deliver box")
	has(box.descr, "st_atue_del_who_where")
	has(story.descr, "st_atue_storyline")
	T.eq(w.mod.is_delivering("box", w.info.box), true)
end)

T.test("fetch tasks: one count for all, only after a change or every 10 s, uses count", function()
	local w = world()
	for i = 1, 5 do
		w.vars["f" .. i], w.vars["f" .. i .. "_count"] = i == 5 and "matches" or "bread", 4
		w.task("t" .. i, { fetch_func = "%=setup_fetch_task(f" .. i .. ":x:1:4)%" })
	end
	w.items = { item("bread"), item("bread"), item("junk"), item("matches", 3) }
	w.run(5000)
	T.eq(w.walks, 1)
	T.eq(w.engine.t1.title, "t1 [2/4]")
	T.eq(w.engine.t5.title, "t5 [3/4]")
	w.items[#w.items + 1] = item("bread")
	w.cb.actor_on_item_take()
	w.run(500)
	T.eq(w.walks, 2)
	T.eq(w.engine.t1.title, "t1 [3/4]")
	w.run(21000)
	T.eq(w.walks, 4)
end)

T.test("no fetch task, no walk through the inventory", function()
	local w = world()
	w.task("hunt")
	w.run(30000)
	T.eq(w.walks, 0)
end)

T.test("reward: the faction of the giver as soon as he is known", function()
	local w = world()
	local task, t = w.task("job", { on_complete = "%=inc_goodwill_by_tasker_id(job:25) =reward_money(1000)%" }, {})
	task.task_giver_id = nil
	w.run()
	has(t.descr, "st_atue_reward: 1000 st_atue_ru")
	lacks(t.descr, "dolg")
	task.task_giver_id = 7
	w.run()
	has(t.descr, "st_atue_reward: 1000 st_atue_ru, ++dolg")
end)

T.test("reward: GAMMA's factor of the giver's level, found in the effect; plain Anomaly without", function()
	local ini = { on_complete = "%=reward_random_money(6000:6500) =reward_random_item(a:b) =complete_task_dec_goodwill(75:freedom)%" }
	local w = world({ factors = { l01_escape = 0.7, l12_stancia = 2 } })
	local _, t = w.task("job", ini)
	w.run()
	has(t.descr, "~4400 st_atue_ru + st_atue_items, ---freedom")
	w = world()
	_, t = w.task("job", ini)
	w.run()
	has(t.descr, "~6250 st_atue_ru")
end)

T.test("Better Tasklist: engine title plain, description and order untouched, coloured rows from row_info", function()
	local w = world({ own_list = true })
	local _, t = w.task("done", { on_complete = "%=reward_money(500)%" }, { stage = 1, current_target = 7 })
	local hunt = w.task("hunt", {}, { current_target = 8 })
	w.run()
	T.eq(t.title, "st_atue_tag_complete done")
	T.eq(t.descr, nil) T.eq(t.prio, nil)
	local title, lines = w.mod.row_info("done", w.info.done)
	T.eq(title, "%c[255,90,210,110]st_atue_tag_complete done")
	has(lines, "st_atue_ret_who_where\\n\187 st_atue_reward: 500 st_atue_ru")
	title, lines = w.mod.row_info("hunt", hunt)
	T.eq(title, "hunt")
	has(lines, "st_atue_target: Bruno (bandit, st_rank_veteran)")
	lacks(lines, "st_atue_location") lacks(lines, "st_atue_active")
	T.eq(w.mod.sort_rank("done", w.info.done), 2) T.eq(w.mod.sort_rank("hunt", hunt), 0)
	T.eq(w.mod.row_info("task_placeable_waypoint", {}), nil)
end)

T.test("Immersive Tasks: nothing about the target, never ready, its text is kept", function()
	local w = world({ imt = { remote_mode = function(id) return id == "bounty" and "off" or nil end, task_info = function(id) return id == "bounty" and "known" or nil end } })
	local task, t = w.task("bounty", {}, { stage = 1, current_target = 8 })
	w.run()
	T.eq(t.title, "bounty")
	has(t.descr, "text\\n \\nknown")
	lacks(t.descr, "Bruno") lacks(t.descr, "st_atue_target")
	lacks(select(2, w.mod.row_info("bounty", task)), "Bruno")
	w.cb.save_state({})
	T.eq(t.descr, "text\\n \\nknown")
	w.task("fetch", {}, { stage = 0 })
	w.run(3000)
	local active, ready, secret = w.mod.get_counts()
	T.eq(active, 1) T.eq(ready, 0) T.eq(secret, 1)
end)

T.test("our lines come back after Immersive Tasks wrote the description", function()
	local w = world({ imt = { remote_mode = function() return "off" end, task_info = function() return "known" end } })
	local _, t = w.task("bounty", { on_complete = "%=reward_money(1000)%" }, { current_target = 8 })
	w.run()
	t:set_description("text\\n \\nknown")
	w.run(3250)
	has(t.descr, "st_atue_reward")
end)

T.test("order of the game's list: ready, delivery, then the newest", function()
	local w = world()
	w.now = 1000
	w.task("old", {}, { inited_time = 1 })
	w.task("new", {}, { inited_time = 900 })
	w.task("box", { stage_complete = 2, status_functor = "delivery_task" }, { stage = 1, current_target = 8 })
	w.task("done", {}, { stage = 1, current_target = 7 })
	w.run()
	local e = w.engine
	T.ok(e.done.prio > e.box.prio and e.box.prio > e.new.prio and e.new.prio > e.old.prio)
end)

T.test("an error in one task is logged once and leaves the others alone", function()
	local w = world()
	local _, bad = w.task("bad")
	bad.set_title = function() error("boom") end
	local _, good = w.task("good", {}, { stage = 1, current_target = 7 })
	w.run(12000)
	T.eq(#w.logs, 1)
	T.eq(plain(good.title), "st_atue_tag_complete good")
end)

T.test("the placed waypoint and finished repeatable tasks are not touched or counted", function()
	local w = world()
	local _, wp = w.task("task_placeable_waypoint")
	local _, parked = w.task("parked", {}, { stage = 255 })
	w.run()
	T.eq(wp.title, nil) T.eq(parked.title, nil)
	T.eq((w.mod.get_counts()), 0)
end)

T.test("D.O.G.M.A's compass learns the green marker", function()
	local dogma = { spot_categories = {} }
	world({ dogma = dogma })
	T.eq(dogma.spot_categories[GREEN_SPOT], "secondary")
end)

T.test("Tactical Compass learns the green marker", function()
	local tc = { spot_categories = {} }
	world({ tc = tc })
	T.eq(tc.spot_categories[GREEN_SPOT], "secondary")
end)

T.test("the game's completed message shows the task's own title", function()
	local w = world()
	local task, t = w.task("job", {}, {})
	w.now = 1000 w.cb.actor_on_update()
	task.stage = 1
	w.now = 2000 w.cb.actor_on_update()
	T.ok(t.title:find("st_atue_tag_complete", 1, true), t.title)
	w.news.send_task(nil, "updated", t)
	T.ok(w.sent:find("st_atue_tag_complete", 1, true))
	w.news.send_task(nil, "complete", t)
	T.eq(w.sent, "complete:job")
end)

T.test("in a conversation the message comes as a talk message", function()
	local w = world()
	local task = w.task("hunt", {}, { current_target = 20 })
	w.run()
	w.talking, task.stage, task.current_target = true, 1, 7
	w.run(1500)
	T.eq(#w.messages, 1) T.eq(#w.news_sent, 0)
end)

T.test("after a kill neither the text nor the message names the dead target", function()
	local w = world()
	local fills = {}
	w.objects[9] = { id = 9, m_game_vertex_id = 9, clsid = function() return 1 end, community = function() return "bandit" end,
		character_name = function() return "Killed" end, alive = function() return false end }
	w.tr = function(s) return s:find("st_atue_ret_who", 1, true) and "to $1" or s == "st_atue_notify_who" and "return to $1" or s end
	local task, t = w.task("bounty", {}, { current_target = 9 })
	w.run()
	task.stage = 1
	w.run(500)
	has(t.descr, "to Petrenko")
	lacks(t.descr, "to Killed")
	T.eq(#w.news_sent, 0)
	task.current_target = 7
	w.run(1500)
	T.eq(w.news_sent[1], "return to Petrenko")
end)

T.test("a giver stored as a squad: its commander's name; goodwill only where the game pays it", function()
	local w = world()
	w.tr = function(s) return s:find("st_atue_ret_who", 1, true) and "to $1" or s end
	local _, t = w.task("a", { on_complete = "%=inc_goodwill_by_tasker_comm(a:50)%" }, { stage = 1, current_target = 20, task_giver_id = 20 })
	local _, t2 = w.task("b", { on_complete = "%=inc_goodwill_by_tasker_id(b:50)%" }, { stage = 1, current_target = 20, task_giver_id = 20 })
	w.run()
	has(t.descr, "to Bruno") has(t.descr, "++bandit")
	has(t2.descr, "to Bruno") lacks(t2.descr, "bandit")
end)

T.test("Urgent Orders: active until the scientists are with the giver", function()
	local function at(x) return { x = x, distance_to_sqr = function(a, b) return (a.x - b.x) ^ 2 end } end
	local w = world({ pos = { [7] = at(0), [8] = at(100) } })
	w.objects[8].m_game_vertex_id = 7
	w.objects[20].section_name = function() return "urgent_orders_ecolog_sim_squad_novice" end
	w.ini.urgent = { stage_complete = 1, target_functor = "urgent_orders_target_functor" }
	local obj = { stage = 1, task_giver_id = 7 }
	T.eq(w.state.get("urgent", obj), "ready", "without the squad the game's rule counts")
	w.companions[20] = false
	T.eq(w.state.get("urgent", obj), "active")
	w.objects[8].position = at(20)
	T.eq(w.state.get("urgent", obj), "ready")
	w.objects[8].m_game_vertex_id = 8
	T.eq(w.state.get("urgent", obj), "active", "another level")
end)

T.test("an error at the first look and a reversed task leave nothing in a save", function()
	local w = world()
	local _, t = w.task("job", {}, { stage = 1, current_target = 7 })
	t.set_priority = function() end
	local set = t.set_description
	t.set_description = function() error("boom") end
	w.run()
	has(t.title, "st_atue_tag_complete")
	t.set_description = set
	w.cb.save_state({})
	T.eq(t.title, "job")
	local task, back = w.task("back", {}, { stage = 1, current_target = 8 })
	w.run()
	task.last_check_task = "reversed"
	w.run()
	T.eq(back.title, "back")
end)

T.test("the only artefact of its kind on the belt doesn't count", function()
	local w = world()
	w.vars.f, w.vars.f_count = "af_moon", 1
	local _, t = w.task("art", { fetch_func = "%=setup_fetch_task(f:x:1:1)%" })
	w.items = { item("af_moon") }
	w.belt = { w.items[1] }
	w.run()
	T.eq(t.title, "art [0/1]")
	w.items[2] = item("af_moon")
	w.cb.actor_on_item_take()
	w.run(500)
	T.eq(t.title, "art [2/1]")
end)

T.test("goodwill of a giver who is far away is paid once, near and for a squad the game decides", function()
	local paid, asked = {}, 0
	local tasks = { far = { task_giver_id = 7 }, near = { task_giver_id = 8 }, squad = { task_giver_id = 20 } }
	local people = { [7] = { id = 7, clsid = function() return 1 end, community = function() return "trader" end }, [8] = { id = 8, clsid = function() return 1 end },
		[20] = { id = 20, clsid = function() return 99 end, commander_id = function() return 7 end } }
	local fx = { inc_goodwill_by_tasker_id = function() asked = asked + 1 end, dec_goodwill_by_tasker_id = function() asked = asked + 1 end,
		inc_faction_goodwill_to_actor = function(_, _, p) paid[#paid + 1] = p[1] .. p[2] end }
	local start
	local env = T.load_script("../../00 Core/gamedata/scripts/pdax_task_state", {
		xr_effects = fx, clsid = { online_offline_group_s = 99 }, alife_object = function(id) return people[id] end,
		IsStalker = function(_, c) return c == 1 end, IsTrader = function() return false end, db = { storage = { [8] = { object = {} } } },
		task_manager = { get_task_manager = function() return { task_info = tasks } end },
		game_difficulties = { get_eco_factor = function() return 0.5 end }, RegisterScriptCallback = function(_, f) start = f end })
	env.on_game_start()
	start() start()
	fx.inc_goodwill_by_tasker_id(nil, nil, { "far", "25" })
	fx.dec_goodwill_by_tasker_id(nil, nil, { "far", "25" })
	T.eq(table.concat(paid, ","), "stalker12,stalker-12") T.eq(asked, 0)
	fx.inc_goodwill_by_tasker_id(nil, nil, { "near", "25" })
	fx.inc_goodwill_by_tasker_id(nil, nil, { "squad", "25" })
	T.eq(asked, 2) T.eq(#paid, 2)
end)

return T.run()
