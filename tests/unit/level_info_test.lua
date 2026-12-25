local T = require("harness")

local PARTS = "../../62 Map Labels/gamedata/scripts/"
local TEXTS = { l01 = "Cordon", l02 = "Garbage", stalker = "Loners", bandit = "Bandits",
	encyclopedia_mutants_boar = "Boar", encyclopedia_mutants_blind_dog = "Blind dog", encyclopedia_mutants_flesh = "Flesh",
	pdax_li_tasks = "Tasks", pdax_li_stashes = "Stashes", pdax_li_mutants = "Mutant population",
	pdax_li_species = "Dominant species", pdax_li_species_one = "One species",
	pdax_li_low = "low", pdax_li_average = "average", pdax_li_elevated = "elevated", pdax_li_high = "high",
	pdax_li_people_low = "low presence", pdax_li_people_average = "average presence",
	pdax_li_people_elevated = "elevated presence", pdax_li_people_high = "high presence" }

-- A window with the engine's size, position and children
local function window(name, w, h, parent, x, y)
	local wnd = { name = name, w = w, h = h, x = x or 0, y = y or 0, children = {}, shown = true, parent = parent }
	if parent then table.insert(parent.children, wnd) end
	local m = {}
	function m:GetWidth() return self.w end
	function m:GetHeight() return self.h end
	function m:SetWndSize(v) self.w, self.h = v.x, v.y end
	function m:SetWndPos(v) self.x, self.y = v.x, v.y end
	function m:GetWndPos() return { x = self.x, y = self.y } end
	function m:IsShown() return self.shown end
	function m:Show(on) self.shown = on end
	function m:SetWindowName(n) self.name = n end
	function m:SetText(t) self.text = t end
	function m:GetAbsoluteRect(r)
		r.x1, r.y1 = self.x, self.y
		if self.parent then r.x1, r.y1 = r.x1 + self.parent.x, r.y1 + self.parent.y end
	end
	function m:FindChild(n)
		if self.name == n then return self end
		for _, c in ipairs(self.children) do
			local found = c:FindChild(n)
			if found then return found end
		end
	end
	function m:DetachChild(c)
		for i, v in ipairs(self.children) do if v == c then table.remove(self.children, i) return end end
		error("not a child")
	end
	for _, n in ipairs({ "InitTexture", "SetStretchTexture", "AdjustHeightToText" }) do m[n] = function() end end
	return setmetatable(wnd, { __index = m })
end

-- Global map 1000 x 2000; the frame 700 wide: smallest size 700 x 1400. l01 on its top left quarter, l02 inside it.
local function setup(options, pda)
	options = options or {}
	local w = { now = 0, cursor = { x = 20, y = 20 }, objects = {}, callbacks = {}, spots = {}, tasks = {}, smart_squads = {}, section = "eptTasks" }
	w.dialog = window("pda_tasks", 1000, 700, nil, 0, 0)
	w.map = window("map", 700, 1400, w.dialog, 10, 10)
	w.menu = window("property_box", 1, 1, w.dialog) w.menu.shown = false
	local common = {
		ui_mcm = { get = function(path) return options[path:match("[^/]+$")] end },
		game = { translate_string = function(id) return TEXTS[id] or id end },
		alife = function() return { level_name = function(_, id) return "l0" .. id end } end,
		game_graph = function() return { vertex = function(_, v) return { level_id = function() return v end } end } end,
		alife_object = function(id) return w.objects[id] end,
		alife_character_community = function(o) return o.comm end,
		IsStalker = function(_, c) return c == "stalker" end,
		pdax_pda = { faction_rule = function() return w.rule end },
		pdax_news_header = { has_patch = function(c) return c ~= "trader" end, square_width = function(h) return h end },
		RegisterScriptCallback = function(name, f) w.callbacks[name] = f end,
		printf = function(...) w.log = string.format(...) end,
	}
	common.pdax_map_labels = T.load_script(PARTS .. "pdax_map_labels", common)
	local function widget(_, node, parent)
		local wnd = window(node, node == "info" and 240 or 200, 16, parent)
		if node == "info" then w.made = (w.made or 0) + 1 end
		return wnd
	end
	local ATTR = { ["map_wnd:main_wnd"] = { x = 4, y = 4 }, ["map_wnd:level_frame"] = { x = 6, y = 6, width = 700, height = 500 } }
	local INI = { global_map = { bound_rect = "0.0, 0.0, 1000, 2000.0" }, l01 = { global_rect = "0.0, 0.0, 500.0, 1000.0" },
		l02 = { global_rect = "100, 100, 200, 200" }, fake_start = { global_rect = "0, 0, 1, 1" } }
	for k, v in pairs({
		game_ini = function() return { r_string_ex = function(_, s, key) return INI[s] and INI[s][key] end } end,
		utils_data = { collect_section = function() return { l01 = true, l02 = true, fake_start = true, no_rect = true } end },
		CScriptXmlInit = function()
			return { ParseFile = function() end, InitTextWnd = widget, InitStatic = widget,
				ReadAttribute = function(_, path, _, key) return ATTR[path] and ATTR[path][key] or "" end }
		end,
		vector2 = function() return { set = function(self, x, y) self.x, self.y = x, y return self end } end,
		Frect = function() return {} end,
		GetCursorPosition = function() return w.cursor end,
		time_global = function() return w.now end,
		ActorMenu = { get_pda_menu = function()
			return { GetActiveSection = function() return w.section end, GetActiveDialog = function() return w.dialog end }
		end },
		AddUniqueCall = function(f) w.frame = f end,
		RemoveUniqueCall = function() w.frame = nil end,
		SIMBOARD = { smarts = { { squads = w.smart_squads }, { squads = w.smart_squads } } },	-- a squad named twice counts once
		is_squad_monster = { monster = true },
		ini_sys = { r_string_ex = function(_, s) return s end },
		task_manager = { get_task_manager = function() return { task_info = w.tasks } end },
		db = { actor = {
			item_in_slot = function() return pda and { section = function() return pda end } end,
			get_task = function(_, id) return w.tasks[id] end,
		} },
		pda = { property_box_add_properties = function(_, id) w.menu_of = id return "done" end },
		level = { map_get_all_object_spots = function() return w.spots end, map_has_object_spot = function(_, s) return s == "gone" and 0 or 1 end },
	}) do common[k] = v end
	w.env = T.load_script(PARTS .. "pdax_level_info", common)
	w.env.on_game_start()
	w.squad = function(id, lvl, community, count, species)
		w.smart_squads[id] = true
		w.objects[id] = { id = id, m_game_vertex_id = lvl, player_id = community, commander_id = function() return id + 100 end,
			npc_count = function() return count end, squad_members = function()
				local i = 0
				return function() i = i + 1 if i <= count then return { id = id + 100 } end end
			end }
		w.objects[id + 100] = { comm = community, section_name = function() return species end,
			clsid = function() return community == "monster" and "monster" or "stalker" end }
	end
	w.info = function(id) w.callbacks.actor_on_info_callback(nil, id) end
	w.run = function(ms)
		w.now = w.now + (ms or 0)
		if w.frame and w.frame() then w.frame = nil end
		T.eq(w.log, nil)
	end
	w.popup = function() return w.dialog:FindChild("pdax_level_info") end
	w.rows = function(lvl)
		local list = {}
		for i, r in ipairs(w.env.rows_of(lvl)) do list[i] = r.text end
		return table.concat(list, " | ")
	end
	return w
end

local function fill(w)
	w.squad(10, 1, "stalker", 3) w.squad(11, 1, "stalker", 3) w.squad(12, 1, "bandit", 2) w.squad(13, 2, "bandit", 31)
	w.squad(20, 1, "monster", 9, "dog") w.squad(21, 1, "monster", 8, "boar") w.squad(22, 1, "monster", 1, "flesh")
	w.squad(23, 1, "trader", 1)
	w.objects[50], w.objects[51] = { m_game_vertex_id = 1 }, { m_game_vertex_id = 1 }
	w.spots = { { id = 50, spot_type = "treasure" }, { id = 50, spot_type = "treasure_unique" }, { id = 51, spot_type = "other" } }
	local function task(target, spot) return { get_map_object_id = function() return target end, get_map_location = function() return spot end } end
	w.tasks = { a = task(51, "spot"), b = task(51, "gone"), c = task(65535, "spot"), d = task(777, "spot") }
end

T.test("what each PDA step tells", function()
	local all = "Tasks: 1 | Stashes: 1 | "
	for pda, expected in pairs({
		device_pda_1 = all .. "Loners | Bandits",
		device_pda_getac = all .. "Loners | Bandits",
		some_other_pda = all .. "Loners | Bandits",
		device_pda_2 = all .. "Loners: average presence | Bandits: low presence | Mutant population: elevated",
		device_pda_3 = all .. "Loners: average presence | Bandits: low presence | Mutant population: elevated | Dominant species: Blind dog, Boar",
	}) do
		local w = setup(nil, pda) fill(w)
		-- the harness reads task_info through the table made before fill
		w.env.task_manager = { get_task_manager = function() return { task_info = w.tasks } end }
		T.eq(w.rows("l01"), expected, pda)
	end
end)

T.test("level info: the switches of the patches", function()
	local w = setup({ patches_follow_pda = false }, "device_pda_1") fill(w)
	w.rule = function() return false end
	T.eq(w.rows("l02"), "Bandits: high presence")
	w = setup(nil, "device_pda_3") fill(w)
	w.rule = function(c) return c == "stalker" end
	T.eq(w.rows("l01"), "Tasks: 1 | Stashes: 1 | Loners: average presence | Mutant population: elevated | Dominant species: Blind dog, Boar")
	w = setup({ patches = false }, "device_pda_2") fill(w)
	T.eq(w.rows("l01"), "Tasks: 1 | Stashes: 1 | Mutant population: elevated")
	T.eq(setup(nil, nil).rows("l01"), "")
end)

T.test("pop-up: after half a second, gone with the level, the menu, the zoom and the PDA", function()
	local w = setup() fill(w)
	w.info("ui_pda") w.run()
	T.eq(w.popup(), nil)
	w.run(499) T.eq(w.popup(), nil)
	w.run(1) T.ok(w.popup()) T.eq(w.popup().children[1].text, "Cordon")
	w.run(100) T.eq(w.made, 1)
	w.cursor = { x = 10 + 105, y = 10 + 105 }	-- Garbage, inside Cordon's rectangle
	w.run(10) T.eq(w.popup(), nil)
	w.run(500) T.eq(w.popup().children[1].text, "Garbage")
	w.menu.shown = true
	w.run() T.eq(w.popup(), nil)
	w.menu.shown = false
	w.run() w.run(500) T.ok(w.popup())
	w.map.w, w.map.h = 3000, 6000
	w.run() T.eq(w.popup(), nil)
	w.map.w, w.map.h = 700, 1400
	w.run() w.run(500) T.ok(w.popup())
	w.info("ui_pda_hide") T.eq(w.popup(), nil)
	w.run() T.eq(w.frame, nil)
end)

T.test("pop-up: not outside the frame of the map or on another page", function()
	local w = setup()
	w.info("ui_pda")
	w.cursor = { x = 5, y = 20 }
	w.run() w.run(600) T.eq(w.popup(), nil)
	w.cursor = { x = 20, y = 20 } w.section = "eptLogs"
	w.run() w.run(600) T.eq(w.popup(), nil)
end)

T.test("the map is a little larger than its smallest size, once", function()
	local function zoom(options, frames)
		local w = setup(options)
		for _ = 1, 5 do
			w.info("ui_pda")
			for _ = 1, frames do w.run(10) end
			w.info("ui_pda_hide")
		end
		return w
	end
	local w = zoom(nil, 20)
	T.ok(math.abs(w.map.w - 702.1) < .001 and math.abs(w.map.h - 1404.2) < .001)
	T.ok(w.map.h / 2000 - .7 > .001)	-- the engine compares with EPS_L
	T.eq(zoom({ level_info = false }, 5).map.w > 700, true)		-- level names on: no pop-up at all
	T.eq(zoom({ level_info = false, area_names = false }, 5).map.w, 700)
	local options = {}
	w = setup(options)
	w.info("ui_pda") w.run()
	options.level_info, options.area_names = false, false
	w.callbacks.mcm_option_change({}) w.run()
	T.eq(w.map.w, 700)
end)

T.test("the window stays inside the frame and off the cursor", function()
	local w = setup()
	local frame = { x = 10, y = 10, w = 700, h = 500 }
	for cx = 10, 710, 20 do
		for cy = 10, 510, 20 do
			local x, y = w.env.place_window(cx, cy, 240, 200, frame)
			T.ok(x >= frame.x and x + 240 <= frame.x + frame.w and y >= frame.y and y + 200 <= frame.y + frame.h, cx .. " " .. cy)
			T.ok(x > cx or x + 240 < cx, cx .. " " .. cy)
		end
	end
end)

-- An engine without FindChild (Quark 1.5.5): the map is known only by the spots on it. In 2.14.0 closing the PDA crashed the
-- game there, in 2.14.1 the pop-up was off. Global map 1000 x 2000; l01 starts at 0, 0, l02 at 100, 100.
local CORNER, SPOT_AT = { 0, 100 }, { 200, 40 }		-- of the levels; the place on its level, in units of the global map
local function quark(options, pda)
	local w = setup(options, pda)
	w.dialog.FindChild = false
	w.placed, w.hidden, w.kx = {}, {}, .75
	w.map.h = 1400 / .75		-- the frame is 700 wide: 1000 units * zoom * screen shape .75
	w.env.SIMBOARD = { smarts = { [1] = { squads = w.smart_squads }, [2] = { squads = w.smart_squads } } }
	for id = 1, 2 do w.objects[id] = { m_game_vertex_id = id, position = { x = 0, z = 0 } } end
	local l = w.env.level
	l.map_get_all_object_spots = nil
	l.map_has_object_spot = function(id, kind) return (kind ~= "pdax_map_anchor" or w.placed[id]) and 1 or 0 end
	l.map_add_object_spot = function(id) w.placed[id] = true end
	l.map_remove_object_spot = function(id) w.placed[id] = nil end
	l.map_get_object_spot_static = function(id)
		if not w.placed[id] then return end
		local zoom = w.map.h / 2000
		local x, y = SPOT_AT[id] * zoom * w.kx, SPOT_AT[id] * zoom
		local left, top = w.map.x + CORNER[id] * zoom * w.kx, w.map.y + CORNER[id] * zoom
		if w.hidden[id] then left, top = 0, 0 end
		return { GetWndPos = function() return { x = x, y = y } end,
			GetWidth = function() return 4500 end, GetHeight = function() return 6000 end,
			Enable = function(_, on) w.enabled = on end,
			GetAbsoluteRect = function(_, r) r.x1, r.y1 = left + x - 2250, top + y - 3000 end }
	end
	w.env.SetCursorPosition = function(v) w.cursor = { x = v.x, y = v.y } end
	w.popup = function()
		for _, c in ipairs(w.dialog.children) do
			if c.name == "pdax_level_info" and c.shown then return c end
		end
	end
	return w
end

T.test("without FindChild: the map is found by its spots, the pop-up comes and goes", function()
	local w = quark() fill(w)
	w.map.h, w.map.w = 2000, 2000 * .5 * .75		-- not the smallest zoom: with our own title
	w.info("ui_pda") w.run() w.run()
	T.eq(w.popup(), nil)
	w.run(500) T.eq(w.popup().children[1].text, "Cordon")
	w.run(100) T.eq(w.made, 1)
	w.cursor = { x = 10 + 150 * .75, y = 10 + 150 }		-- Garbage, inside Cordon's rectangle
	w.run(10) T.eq(w.popup(), nil)
	w.run(500) T.eq(w.popup().children[1].text, "Garbage")
	w.section = "eptLogs"
	w.run() w.section = "eptTasks" w.run()
	T.eq(w.popup(), nil)
	w.run(500) T.ok(w.popup())
	w.info("ui_pda_hide")
	T.eq(w.popup(), nil) T.eq(next(w.placed), nil)
	w.run() T.eq(w.frame, nil)
end)

-- 2.14.3: the engine's pop-up with the name stood beside ours
T.test("without FindChild: our spots keep the engine's pop-up away", function()
	local w = quark() fill(w)
	w.info("ui_pda") w.run()
	T.ok(w.placed[1] and w.placed[2]) T.eq(w.enabled, false)
	T.eq(w.cursor.x, 0)		-- off the map for one frame: the level under it loses the engine's pop-up
	w.run() T.eq(w.cursor.x, 20) T.eq(w.cursor.y, 20)
	w.run(500) T.eq(w.popup().children[1].text, "Cordon")
	w.run(500) T.eq(w.cursor.x, 20)
	w.info("ui_pda_hide") w.info("ui_pda") w.run() T.eq(w.cursor.x, 0)
	w.info("ui_pda_hide") T.eq(w.cursor.x, 20)		-- closed within that frame
	w.info("ui_pda") w.run() w.section = "eptLogs" w.run() T.eq(w.cursor.x, 20)		-- another page within it
	w = quark({ level_info = false }) w.info("ui_pda") w.run() w.run(500)
	T.ok(w.placed[1]) T.eq(w.popup(), nil)		-- our names on the map: no pop-up at all
	w = quark({ level_info = false, area_names = false }) w.info("ui_pda") w.run() w.run(500)
	T.eq(next(w.placed), nil) T.eq(w.popup(), nil) T.eq(w.cursor.x, 20)		-- the engine's pop-up
end)

T.test("without FindChild: a marker's menu has no entries of the place that carries our spot", function()
	local w = quark() fill(w)
	local menu = function(id, hint) w.menu_of = nil return w.env.pda.property_box_add_properties({}, id, "l01", hint) end
	T.eq(menu(1), "done")		-- PDA closed: untouched
	w.info("ui_pda") w.run() w.run()
	T.eq(menu(1), nil) T.eq(w.menu_of, nil)
	T.eq(menu(7), "done") T.eq(menu(1, "a task"), "done")		-- another object, a real marker on the same place
	w.cursor = { x = w.map.x + 200 * w.map.h / 2000 * .75 + 5, y = w.map.y + 200 * w.map.h / 2000 }
	T.eq(menu(1), "done")		-- the cursor is on the place itself
end)

T.test("without FindChild: one level in view is enough once two were", function()
	local w = quark() fill(w)
	w.hidden[2] = true
	w.map.h, w.map.w = 2000, 750
	w.info("ui_pda") w.run() w.run(600)
	T.eq(w.popup(), nil)
	w.hidden[2] = nil
	w.run() w.hidden[2] = true
	w.map.h, w.map.w = 3000, 1125
	w.cursor = { x = 10 + 150 * 1.5 * .75, y = 10 + 150 * 1.5 }
	w.run() w.run(500)
	T.eq(w.popup().children[1].text, "Garbage")
	w.map.h, w.map.w = 6000, 2250
	w.run() T.eq(w.popup(), nil)
end)

T.test("without FindChild: closing on another page, before the first frame, and at a level change", function()
	local w = quark() fill(w)
	w.info("ui_pda") w.info("ui_pda_hide")
	w.info("ui_pda") w.run() w.run() w.run(500) T.ok(w.popup())
	local dialog = w.dialog
	w.section, w.dialog = "eptLogs", window("logs", 1, 1)
	w.info("ui_pda_hide")
	T.eq(dialog.children[#dialog.children].shown, false)
	w.section, w.dialog = "eptTasks", dialog
	w.info("ui_pda") w.run()
	T.ok(next(w.placed))
	w.env.level.map_remove_object_spot = function() error("the level is gone") end
	w.callbacks.actor_on_net_destroy()
	T.eq(w.log, nil)
end)

T.test("an engine without the list of map spots: no stashes, the rest stays", function()
	local w = setup(nil, "device_pda_1") fill(w)
	w.env.level.map_get_all_object_spots = nil
	T.eq(w.rows("l01"), "Tasks: 1 | Loners | Bandits")
end)

T.test("an error is logged once and leaves the PDA alone", function()
	local w = setup()
	w.info("ui_pda")
	w.map.GetWidth = function() error("broken") end
	T.eq(w.frame(), true)
	T.ok(w.log:find("broken"))
end)

return T.run()
