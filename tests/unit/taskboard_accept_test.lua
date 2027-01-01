-- The board from the refresh to the click: the real scripts with the real vanilla task manager, on small stand-ins (review of 3.4.0)
local T = require("harness")
local DIR = "../../20 Better Taskboard/gamedata/scripts/"
local VAN = "../../../../../reference/anomaly-1.5.3/scripts/"

local function make(opt)
	opt = opt or {}
	local W = { events = {}, online = {}, shown = true, vars = {}, log = {}, dialog = {} }
	local S = {}
	local function mkclass(name)
		local C = {}
		C.__index = C
		S[name] = setmetatable(C, { __call = function(_, ...) local o = setmetatable({}, C) if C.__init then C.__init(o, ...) end return o end })
		return function() end
	end
	S.class, S.super = mkclass, function() end
	S.printf = function(f, ...) W.log[#W.log + 1] = string.format(f:gsub("%%s", "%%s"), ...) end
	S.printe = function(f, ...) W.log[#W.log + 1] = tostring(f) end
	S.printdbg = function() end
	S.strformat = function(t, ...) if not t then return end local p, i = { ... }, 0 return (t:gsub("%%s", function() i = i + 1 return tostring(p[i]) end)) end
	S.CreateTimeEvent = function(a, b, t, f, ...) W.events[#W.events + 1] = { a, b, f, { ... } } end
	S.time_global = function() return 0 end
	S.GetARGB = function() return 0 end
	S.IsStalker = function() return true end
	S.game_object = { enemy = 2 }
	S.game = { translate_string = function(id) assert(id ~= nil, "translate_string(nil)") if id:find("^st_pda_caption_") then return "Caption" end return id end }
	S.AC_ID = 0
	S.USE_MARSHAL = false
	-- people
	W.npc = function(id, dist)
		local o = { dist = dist or 5 }
		o.id = function() return id end
		o.section = function() return "giver_" .. id end
		o.alive = function() return not o.dead end
		o.relation = function() return 0 end
		o.has_info = function() return false end
		o.character_name = function() return "Giver " .. id end
		o.character_icon = function() return "icon" .. id end
		o.character_community = function() return "stalker" end
		o.position = function() return {} end
		W.online[id] = o
		return o
	end
	S.character_community = function() return "stalker" end
	S.level = { object_by_id = function(id) return W.online[id] end, name = function() return "l01_escape" end,
		iterate_nearest = function(_, _, f)	-- nearest first, as level_script.cpp:2338
			local l = {} for _, o in pairs(W.online) do l[#l + 1] = o end
			table.sort(l, function(a, b) return a.dist < b.dist end)
			for _, o in ipairs(l) do f(o) end
		end }
	S.db = { storage = {}, actor = { position = function() return { distance_to = function() return 999 end } end,
		give_talk_message2 = function(_, title) W.dialog[#W.dialog + 1] = title end, is_talking = function() return false end } }
	S.story_objects = { object_id_by_story_id = {} }
	S.save_var = function(_, k, v) W.vars[k] = v end
	S.load_var = function(_, k) return W.vars[k] end
	S.ActorMenu = { get_pda_menu = function() return { IsShown = function() return W.shown end } end }
	S.mob_trade = { GetTalkingNpc = function() end }
	S.pda = { set_active_subdialog = function() end }
	S.get_speaker = function() end
	S.dialogs = { has_tasks_by_npc = function() return false end, _FETCH_TEXT = "" }
	S.ui_item = { get_sec_name = function(s) return s end }
	S.hpio_mcm = { get = function() return false end }
	S.pdax_pda = { is_typing = function() return false end } S.news_manager = { send_tip = function(_, text) W.tip = text end }
	S.ui_mcm = false S.imgui_liz_log = false S.igi_generic_task = false S.z_taskboard_bounty_variants = false S.z_taskboard_fast_stash = false
	S.blacklist_helper = { TaskBlacklist = {} }
	S.pda_taskboard_rewards = { cache_counts = function() return 0, 0 end, reward_extra_details = function() end }
	S.pdax_travel_distance = { to_task = function() end }
	S.pdax_card_text = { location_of = function() end, set = function() end }
	S.alife_object = function() end
	S.alife = function() return {} end
	-- tasks: id -> { field = value }; offers: npc id -> list
	W.tasks, W.offers = opt.tasks, opt.offers
	W.ini = { r_string_ex = function(_, id, k) return W.tasks[id] and W.tasks[id][k] end, section_exist = function(_, id) return W.tasks[id] ~= nil end }
	S.xr_logic = { parse_condlist = function(_, _, _, s) return s end, pick_section_from_condlist = function(_, _, s) local f = W.effects[s] if f then f() end end }
	W.effects = opt.effects or {}
	S.axr_task_manager = { available_tasks = {}, bounties_by_id = {}, generate_available_tasks = function(o)
			local l = {} for _, id in ipairs(W.offers[o:id()] or {}) do if not W.tm.task_info[id] then l[#l + 1] = id end end
			S.axr_task_manager.available_tasks[o:id()] = l
		end,
		trigger_fetch_func = function() end,
		get_fetch_task_description = function() end,
		get_task_job_description = function(id) return W.tasks[id].job_descr end }
	-- real vanilla task manager; the task object only counts its own state
	mkclass("CGeneralTask")
	S.CGeneralTask.__init = function(o, id) o.id, o.stage, o.status = id, nil, "normal" end
	S.CGeneralTask.give_task = function(o) W.given = (W.given or 0) + 1 if opt.on_give then opt.on_give(o.id) end o.stage, o.status = 0, "selected" end
	S.task_objects = { CGeneralTask = S.CGeneralTask }
	S.ini_file = function() return W.ini end
	S.ini_file_ex = S.ini_file
	local tmenv = T.load_script(VAN .. "task_manager", S)
	W.tm = setmetatable({ task_info = {} }, S.CRandomTask)
	S.task_manager = { task_ini = W.ini, get_task_manager = function() return W.tm end }
	setfenv(S.CRandomTask.give_task, setmetatable({ task_ini = W.ini, USE_MARSHAL = false, task_objects = S.task_objects, printf = S.printf, printe = S.printe }, { __index = _G }))
	S.task_status_functor = {}
	-- the board
	S._G = S
	S.pda_taskboard_mcm = { op = { gr = {} }, config = {} }
	S.pda_taskboard_utils = T.load_script(DIR .. "pda_taskboard_utils", S)
	S.pda_taskboard_fetch = { find_fetch_item = function() end, sort_fetch_tasks = function() end, fetch_extra_details = function() end }
	S.pda_taskboard_cards = T.load_script(DIR .. "pda_taskboard_cards", S)
	S.pda_taskboard_refresh = T.load_script(DIR .. "pda_taskboard_refresh", S)
	S.pda_taskboard = T.load_script(DIR .. "pda_taskboard", S)
	S.pda_taskboard.config.scanning_range = 150
	S.z_taskboard_overrides = T.load_script(DIR .. "z_taskboard_overrides", S)
	S.z_taskboard_overrides.create_overrides()
	-- the module's own _G is its environment in the harness: give the wrapper the shared CreateTimeEvent
	S.z_taskboard_overrides._G = S
	S.tasks_delivery = { }
	S.xr_effects = { blacklisted_maps = {} }
	S.ini_sys = { section_exist = function() return true end, r_string_ex = function() end }
	S.task_functor = {}
	T.load_script(VAN .. "tasks_delivery", S)
	-- the window: widgets do nothing, cards are plain tables
	local ui = T.load_script(DIR .. "ui_pda_taskboard_tab", S)
	local Tab = S.pda_taskboard_tab
	S.task_list_element.__init = function(o, card, info) o.task_id, o.task_info, o.card, o.is_blocked = card.task_id, info, card, card.is_blocked end
	local quiet = function() return T.permissive("w") end
	W.tab = setmetatable({ backend = S.pda_taskboard, current_category = "all_tasks", refresh_token = 0, task_items = {},
		task_list = { RemoveAll = function() end, AddExistingItem = function() end, GetSelectedItem = function() return W.pick end },
		cancel_list = { RemoveAll = function() end, AddExistingItem = function() end }, category_list = { RemoveAll = function() end, AddExistingItem = function() end, GetSelectedItem = function() return W.pick_category end } }, S.pda_taskboard_tab)
	S.category_list_element.__init = function(o, c, n) o.category_name, o.count = c, n end
	Tab.HoveredTaskItem = function() return W.pick end
	Tab.InfoIconHovered, Tab.UpdateDebugPanel, Tab.HideDetailsPopup, Tab.ShowRefreshOverlay, Tab.HideRefreshOverlay = function() return false end, function() end, function() end, function() end, function() end
	function W.step() local e = table.remove(W.events, 1) e[3](unpack(e[4])) return e end
	function W.run(f) local n = 0 while W.events[1] and n < 500 do if f then f(W.events[1]) end W.step() n = n + 1 end end
	function W.refresh(f) W.tab:OnBtnRefreshClicked() W.run(f) end
	function W.click(i) W.pick = W.tab.task_items[i] W.tab:OnTaskClicked() end
	function W.cards() local r = {} for _, i in ipairs(W.tab.task_items) do r[#r + 1] = i.task_id .. "/" .. tostring(i.task_info.npc_id) .. "/" .. tostring(i.card.subtitle or i.card.body) end table.sort(r) return table.concat(r, " ") end
	W.S = S
	return W
end

local PLAIN = { title = "Kill mutants", job_descr = "Please help", descr = "x" }

T.test("control: a refresh draws the card, a click gives the task once and removes the card", function()
	local w = make{ tasks = { t1 = PLAIN }, offers = { [5] = { "t1" } } }
	w.npc(5) w.refresh()
	T.eq(#w.tab.task_items, 1, w.log[1])
	w.click(1)
	T.eq(w.given, 1) T.eq(#w.tab.task_items, 0)
end)

T.test("a task taken in a conversation after the refresh: the old card goes, the running task stays as it is", function()
	local w = make{ tasks = { t1 = PLAIN }, offers = { [5] = { "t1" } } }
	w.npc(5) w.refresh()
	w.tm:give_task("t1", 5)
	local running = w.tm.task_info.t1
	running.stage = 2
	w.click(1)
	T.eq(w.given, 1) T.ok(w.tm.task_info.t1 == running) T.eq(running.stage, 2)
	T.eq(#w.tab.task_items, 0)
end)

T.test("the arrows of a card change nothing for a task that runs", function()
	local w = make{ tasks = { t1 = PLAIN }, offers = { [5] = { "t1" } } }
	w.npc(5) w.refresh()
	w.tm:give_task("t1", 5)
	w.tab:OnTaskVariantClicked(w.tab.task_items[1], 1)
	T.eq(#w.tab.task_items, 0)
end)

T.test("a giver who died, left, or whose id is someone else's gives no task", function()
	for _, gone in ipairs({ function(w) w.online[5].dead = true end, function(w) w.online[5] = nil end,
			function(w) w.online[5].section = function() return "wolf" end end }) do
		local w = make{ tasks = { t1 = PLAIN }, offers = { [5] = { "t1" } } }
		w.npc(5) w.refresh()
		gone(w)
		w.click(1)
		T.eq(w.tm.task_info.t1, nil) T.ok(w.tip)
	end
end)

local function delivery(w) return function() w.S.xr_effects.on_init_delivery_task(nil, nil, { "d1", "true", "false", "item" }) end end

T.test("a giver who goes offline during the refresh costs only their own card", function()
	local w = make{ tasks = { a1 = PLAIN, d1 = { title = "Deliver", job_descr = "Bring", on_job_descr = "%=on_init_delivery_task(d1:true:false:item)%" }, t1 = PLAIN },
		offers = { [5] = { "a1", "t1" }, [6] = { "d1" } } }
	w.effects["%=on_init_delivery_task(d1:true:false:item)%"] = delivery(w)
	w.npc(5) w.npc(6)
	local n = 0
	w.refresh(function(e) if e[1] == "pda_taskboard_async" then n = n + 1 if n == 6 then w.online[6] = nil end end end)
	T.eq(#w.tab.task_items, 2, w.cards())
	for _, item in ipairs(w.tab.task_items) do T.ok(item.task_info.task_description) end
end)

T.test("a task whose description fails costs only its own card", function()
	local w = make{ tasks = { bad = { title = "Bad", job_descr = "x", on_job_descr = "%=boom(bad)%" }, t1 = PLAIN }, offers = { [5] = { "bad", "t1" } } }
	w.effects["%=boom(bad)%"] = function() error("boom") end
	w.npc(5) w.refresh()
	T.eq(#w.tab.task_items, 1) T.eq(w.tab.task_items[1].task_id, "t1")
	T.ok(w.log[#w.log]:find("boom", 1, true))
end)

T.test("a task whose title lookup fails costs only its own card", function()
	local w = make{ tasks = { bad = PLAIN, t1 = PLAIN }, offers = { [5] = { "bad", "t1" } } }
	w.S.igi_generic_task = { TASK_SETUP = { bad = { bad = true } } }
	w.S.igi_description = { get_task_text_values = function() error("no title") end }
	w.npc(5) w.refresh()
	T.eq(#w.tab.task_items, 1) T.eq(w.tab.task_items[1].task_id, "t1")
	T.eq(w.tab.refresh_in_progress, false)
	T.ok(w.log[#w.log]:find("no title", 1, true))
end)

T.test("a refresh that fails as a whole leaves no half prepared card", function()
	local w = make{ tasks = { t1 = PLAIN }, offers = { [5] = { "t1" } } }
	w.npc(5) w.refresh()
	w.S.blacklist_helper = nil
	w.S.z_taskboard_overrides.StopOverride = function() error("stop") end
	w.refresh()
	T.eq(#w.tab.task_items, 0)
	T.eq(next(w.S.pda_taskboard.get_data()), nil)
end)

local function details_world()
	local w = make{ tasks = { b1 = { title = "Bounty", job_descr = "Kill him", on_job_descr = "%=setup(b1)%" } }, offers = { [5] = { "b1" } } }
	w.effects["%=setup(b1)%"] = function()
		w.S.z_taskboard_overrides.CreateTimeEventOverride(0, "setup_bounty_task", 0, function()
			w.S.db.actor.give_talk_message2(w.S.db.actor, "Bounty", "Target: Borov\\n Location: Garbage", "icon") return true end)
	end
	w.npc(5)
	return w
end

T.test("the PDA closed while Updating: the card has its details all the same", function()
	local w = details_world()
	w.refresh(function() w.shown = false end)
	w.shown = true
	T.ok(w.cards():find("Borov", 1, true), w.cards())
	T.eq(#w.dialog, 0)
end)

T.test("one task of two givers: the nearer one is kept", function()
	local w = make{ tasks = { t1 = PLAIN }, offers = { [5] = { "t1" }, [6] = { "t1" } } }
	w.npc(5, 3) w.npc(6, 140) w.refresh()
	T.eq(w.tab.task_items[1].task_info.npc_id, 5)
end)

T.test("a title with an open variable: no card, not counted", function()
	local w = make{ tasks = { t1 = PLAIN, open = { title = "Kill $who", job_descr = "x" } }, offers = { [5] = { "t1", "open" } } }
	w.npc(5) w.refresh()
	T.eq(#w.tab.task_items, 1) T.eq(w.tab.category_items.all_tasks.count, 1)
end)

T.test("an error while the task is given: a message, no card, no second task", function()
	local w = make{ tasks = { t1 = PLAIN }, offers = { [5] = { "t1" } }, on_give = function() error("on_init") end }
	w.npc(5) w.refresh() w.click(1)
	T.ok(w.tip) T.eq(#w.tab.task_items, 0) T.eq(w.given, 1)
end)

return T.run()
