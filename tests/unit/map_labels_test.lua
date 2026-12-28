local T = require("harness")

local FILE = "../../62 Map Labels/gamedata/scripts/pdax_map_labels"
local TEXTS = { village = "Rookie Village", bar = "100 Rads Bar", empty = "Old Farm" }

-- Places 1-3 have a name, 4 has none. People: squads 10+ with leaders 100+.
local function setup(options)
	local w = { nodes = {}, spots = {}, texts = {}, patches = {}, shadows = {}, commands = {}, callbacks = {}, circles = {}, hints = {}, added = 0, objects = {}, visited = {} }
	local smarts = {}
	local function place(id, name)
		smarts[id] = { smrt = { name = function() return name end,
			props = { stalker = 1, csky = 1, army = 1, bandit = 1, dolg = 1, trader = 1, monolith = 0 } }, squads = {} }
	end
	place(1, "village") place(2, "bar") place(3, "empty") place(4, "sim_12")
	w.smarts, w.place = smarts, place
	w.squad = function(id, at, community, count, target)
		smarts[at].squads[id] = true
		w.objects[id] = { current_target_id = target or at, commander_id = function() return id + 100 end,
			npc_count = function() return count end }
		w.objects[id + 100] = { comm = community, clsid = function() return community == "monster" and "monster" or "stalker" end }
	end
	local function widget(kind)
		w.nodes[kind] = true
		local wnd = setmetatable({}, { __index = function() return function() end end })
		wnd.SetText = function(_, text) w.texts[#w.texts + 1] = text end
		wnd.GetWndPos = function() return { x = 0, y = 0 } end
		wnd.InitTexture = function(_, name) w.patches[#w.patches + 1] = name end
		wnd.SetTextureColor = function() w.shadows[#w.shadows + 1] = table.remove(w.patches) end	-- a tinted copy
		return wnd
	end
	w.env = T.load_script(FILE, {
		ui_mcm = { get = function(path) return (options or {})[path:match("[^/]+$")] end },
		SIMBOARD = { smarts = smarts },
		alife_object = function(id) return w.objects[id] end,
		alife_character_community = function(o) return o.comm end,
		IsStalker = function(_, c) return c == "stalker" end,
		game = { translate_string = function(id) return TEXTS[id] or id end },
		game_statistics = { has_actor_visited_smart = function(name) return w.visited[name] or false end },
		pdax_news_header = { has_patch = function(c) return c ~= "trader" and c ~= "zombied" end, square_width = function(h) return h end },
		CScriptXmlInit = function()
			return { ParseFile = function() end, InitTextWnd = function(_, node) return widget(node) end, InitStatic = function(_, node) return widget(node) end }
		end,
		vector2 = function() return { set = function(self) return self end } end,
		GetARGB = function() return 0 end,
		level = {
			map_has_object_spot = function(id) return w.spots[id] and 1 or 0 end,
			map_add_object_spot = function(id, kind, hint)
				if kind == "primary_object" then w.circles[id] = hint return end
				w.spots[id] = true w.added = w.added + 1 w.hints[#w.hints + 1] = hint
			end,
			map_remove_object_spot = function(id, kind)
				if kind == "primary_object" then w.circles[id] = nil else w.spots[id] = nil end
			end,
			map_change_spot_hint = function(id, _, hint) w.circles[id] = hint end,
			map_get_all_object_spots = function()
				local list = { { id = 900, spot_type = "treasure", hint = "Rookie Village" } }
				for id, hint in pairs(w.circles) do
					list[#list + 1] = { id = id, spot_type = "primary_object", hint = hint ~= "disable_hint" and hint or nil }
				end
				return list
			end,
			map_get_object_spot_static = function(id) return w.spots[id] and {} end,
		},
		alife = function() return { level_name = function(_, id) return "level" .. id end } end,
		game_graph = function() return { vertex = function(_, v) return { level_id = function() return v end } end } end,
		AddUniqueCall = function(f) w.step = f end,
		RemoveUniqueCall = function(f) if w.step == f then w.step = nil end end,
		RegisterScriptCallback = function(name, f) w.callbacks[name] = f end,
		-- the real rule from 00 Core, with the mods the test put into the environment
		pdax_pda = { faction_rule = function()
			local env = w.env
			return T.load_script("../../00 Core/gamedata/scripts/pdax_pda", {
				item_milpda = rawget(env, "item_milpda") or false, fatal_error_mcm = rawget(env, "fatal_error_mcm") or false,
				db = rawget(env, "db"), ini_sys = rawget(env, "ini_sys"), game_relations = rawget(env, "game_relations"),
				get_actor_true_community = rawget(env, "get_actor_true_community"),
			}).faction_rule()
		end },
		exec_console_cmd = function(c) w.commands[#w.commands + 1] = c end,
		printf = function(...) w.log = string.format(...) end,
	})
	w.env.on_game_start()
	w.frames = function()
		local n = 0
		while w.step do
			n = n + 1
			if w.step() then w.step = nil end
		end
		return n
	end
	w.info = function(id) w.callbacks.actor_on_info_callback(nil, id) end
	w.count = function()
		local n = 0
		for _ in pairs(w.spots) do n = n + 1 end
		return n
	end
	return w
end

T.test("named places get a label while the PDA is open, none afterwards", function()
	local w = setup()
	T.eq(w.count(), 0)
	w.info("ui_pda") w.frames()
	T.eq(w.count(), 3)
	T.eq(w.spots[4], nil)
	T.eq(#w.texts, 15)	-- outline (4) and text
	w.info("ui_pda_hide")
	T.eq(w.count(), 0)
	T.eq(w.log, nil)
end)

T.test("every size of the place names is a node of the layout", function()
	local f = assert(io.open(os.getenv("LUA_TEST_SRC") .. "/../../62 Map Labels/gamedata/configs/ui/pdax_map_labels.xml"))
	local layout = f:read("*a")
	f:close()
	for _, size in ipairs({ false, "small", "normal", "large" }) do
		local w = setup({ name_size = size or nil })
		w.info("ui_pda") w.frames()
		local node = "name_" .. (size or "normal")
		T.eq(w.nodes[node], true)
		T.eq(layout:find("<" .. node .. " ", 1, true) ~= nil, true)
		T.eq(w.log, nil)
	end
end)

T.test("labels are made in batches, and closing the PDA stops the rest", function()
	local w = setup()
	for i = 5, 40 do
		TEXTS["p" .. i] = "Place " .. i
		w.place(i, "p" .. i)
	end
	w.info("ui_pda")
	T.eq(w.count(), 0)
	w.step()
	T.eq(w.count(), 8)
	w.info("ui_pda_hide")
	T.eq(w.step(), true)
	T.eq(w.count(), 0)
	for _ = 1, 20 do w.info("ui_pda") w.frames() w.info("ui_pda_hide") end
	T.eq(w.count(), 0)
end)

T.test("patches: largest faction first, three at most, only who is there", function()
	local w = setup()
	w.squad(10, 1, "stalker", 2) w.squad(11, 1, "csky", 3) w.squad(12, 1, "stalker", 2)
	w.squad(13, 1, "bandit", 1) w.squad(14, 1, "army", 2)
	w.squad(15, 1, "monster", 9) w.squad(16, 1, "trader", 9) w.squad(17, 1, "dolg", 9, 2)
	w.smarts[1].squads[18] = true	-- a squad that is gone
	w.squad(19, 1, "monolith", 9) w.squad(20, 1, "greh", 9)	-- not favored by the place
	w.squad(21, 1, "dolg", 9)	-- has left again
	w.objects[21].current_action, w.objects[21].assigned_target_id = 0, 2
	T.eq(table.concat(w.env.factions_at(1), " "), "stalker csky army")
	w.info("ui_pda") w.frames()
	T.eq(#w.patches, 3)
	T.eq(#w.shadows, 9)
end)

local function patches_with(options, change)
	local w = setup(options)
	w.squad(10, 1, "stalker", 3) w.squad(11, 1, "bandit", 2) w.squad(12, 2, "stalker", 1)
	change(w.env, w)
	w.info("ui_pda") w.frames()
	T.eq(w.count(), 3)	-- the names stay
	T.eq(w.log, nil)
	table.sort(w.patches)
	return (table.concat(w.patches, " "):gsub("ui_mm_faction_", ""))
end

T.test("patches follow Milspec PDA's rule, asked once per faction", function()
	local asked = 0
	local function milspec(env)
		env.item_milpda = { actor_pda_can_see_mapspot = function(c) asked = asked + 1 return c == "stalker" end }
	end
	T.eq(patches_with(nil, milspec), "stalker stalker")
	T.eq(asked, 2)
	T.eq(patches_with({ patches_follow_pda = false }, milspec), "bandit stalker stalker")
	T.eq(asked, 2)
	T.eq(patches_with(nil, function() end), "bandit stalker stalker")	-- neither mod
end)

T.test("patches follow Fatal Error's rule without Milspec PDA", function()
	for mode, expected in pairs({ faction = "stalker stalker", neutral = "stalker stalker", enemies = "bandit", all = "bandit stalker stalker", none = "" }) do
		T.eq(patches_with(nil, function(env)
			env.fatal_error_mcm = {}
			env.db = { actor = { item_in_slot = function() return { section = function() return "device_pda" end } end } }
			env.ini_sys = { r_string_ex = function() return mode ~= "none" and mode or nil end }
			env.get_actor_true_community = function() return "stalker" end
			env.game_relations = { is_factions_enemies = function(a, b) return a ~= b end }
		end), expected, mode)
	end
end)

T.test("patches: a squad counts right after a load", function()
	local w = setup()
	w.squad(10, 1, "stalker", 2) w.objects[10].current_action = 0
	T.eq(table.concat(w.env.factions_at(1), " "), "stalker")
end)

T.test("patches: a place open to everyone shows any faction", function()
	local w = setup()
	w.squad(10, 1, "stalker", 2)
	for _, key in ipairs({ "all", "all_stalker" }) do
		w.smarts[1].smrt.props = { [key] = 1, stalker = 0 }
		T.eq(table.concat(w.env.factions_at(1), " "), "stalker")
	end
end)

-- Place 1 has the name, 4 to 6 have none; levels are 1 and 2
T.test("patches: people of a base without a name count at the named place next to it", function()
	local w = setup()
	w.place(5, "sim_13") w.place(6, "sim_14")
	for id, spot in pairs({ { 1, 0 }, { 1, 900 }, { 2, 0 }, { 1, 100 }, { 1, 140 }, { 2, 10 } }) do
		local smrt = w.smarts[id].smrt
		smrt.m_game_vertex_id, smrt.position = spot[1], { x = spot[2], y = 0, z = 0 }
	end
	w.smarts[4].smrt.props = { base = 1, freedom = 5, stalker = 1, monolith = 1 }
	w.smarts[5].smrt.props = { base = 1, stalker = 1 }		-- too far away
	w.smarts[6].smrt.props = { base = 0, stalker = 1 }		-- no base
	w.smarts[1].smrt.props = { freedom = 5 }
	w.squad(10, 4, "freedom", 3) w.squad(11, 4, "stalker", 9)	-- the named place attracts no loners
	w.squad(12, 5, "freedom", 9) w.squad(13, 6, "stalker", 9)
	w.info("ui_pda") w.frames()
	T.eq(w.log, nil)
	T.eq(table.concat(w.patches, " "), "ui_mm_faction_freedom")
end)

T.test("Radar and the Red Forest: only the psi-proof factions until the Brain Scorcher is off", function()
	local w = setup()
	w.env.alife = function() return { level_name = function() return "l10_radar" end } end
	w.smarts[1].smrt.m_game_vertex_id = 1
	w.smarts[1].smrt.props = { all = 1 }
	w.squad(10, 1, "stalker", 5) w.squad(11, 1, "monolith", 2) w.squad(12, 1, "greh", 1)
	w.env.has_alife_info = function() return false end
	T.eq(table.concat(w.env.factions_at(1), " "), "monolith greh")
	w.env.has_alife_info = function(info) return info == "bar_deactivate_radar_done" end
	T.eq(table.concat(w.env.factions_at(1), " "), "stalker monolith greh")
end)

T.test("only visited places hides names and patches of the others", function()
	local w = setup({ only_visited = true })
	w.squad(10, 1, "stalker", 2) w.squad(11, 2, "dolg", 2)
	w.visited.bar = true
	w.info("ui_pda") w.frames()
	T.eq(w.count(), 1)
	T.eq(w.texts[1], "100 Rads Bar")
	T.eq(table.concat(w.patches, " "), "ui_mm_faction_dolg")
end)

T.test("names off: patches alone; both off: nothing", function()
	local w = setup({ location_names = false })
	w.squad(10, 1, "stalker", 2)
	w.info("ui_pda") w.frames()
	T.eq(w.count(), 1)
	T.eq(#w.texts, 0)
	w = setup({ location_names = false, patches = false })
	w.squad(10, 1, "stalker", 2)
	w.info("ui_pda")
	T.eq(w.step, nil)
	T.eq(w.count(), 0)
end)

T.test("MCM: the level names command is sent only when that option changed", function()
	local options = {}
	local w = setup(options)
	w.callbacks.mcm_option_change({ ["pdax/pdax_map_labels/patches"] = true })
	T.eq(#w.commands, 0)
	T.eq(w.count(), 0)	-- the PDA is closed
	options.area_names = false
	w.callbacks.mcm_option_change({ ["pdax/pdax_map_labels/area_names"] = true })
	T.eq(w.commands[1], "pda_show_map_labels 0")
end)

T.test("MCM: the main switch turns every part off, and on again as set", function()
	local options = { enabled = false, area_names = true }
	local w = setup(options)
	w.callbacks.mcm_option_change({ ["pdax/pdax_map_labels/enabled"] = true })
	T.eq(w.commands[1], "pda_show_map_labels 0")
	for _, key in ipairs({ "area_names", "level_info", "location_names", "patches", "mutants_need_upgrade" }) do T.eq(w.env.get(key), false) end
	T.eq(w.env.get("text_opacity"), 90)
	w.info("ui_pda")
	T.eq(w.count(), 0)
	options.enabled = true
	w.callbacks.mcm_option_change({ ["pdax/pdax_map_labels/enabled"] = true })
	T.eq(w.commands[2], "pda_show_map_labels 1")
	T.eq(w.env.get("level_info"), true)
end)

T.test("an error removes the labels and is logged", function()
	local w = setup()
	w.info("ui_pda")
	w.env.level.map_get_object_spot_static = function() error("broken") end
	w.frames()
	T.eq(w.count(), 0)
	T.ok(w.log and w.log:find("failed"))
end)

-- Circles: id 200+, places at 0, 0 of level 1
local function with_circles(options, circles)
	local w = setup(options)
	for id = 1, 3 do w.objects[id] = { m_game_vertex_id = 1, position = { x = 0, z = 0 } } end
	for i, c in ipairs(circles) do
		w.circles[200 + i] = c[1]
		w.objects[200 + i] = { m_game_vertex_id = c[3] or 1, position = { x = c[2], z = 0 } }
	end
	w.info("ui_pda") w.frames()
	T.eq(w.log, nil)
	return w
end

T.test("circles lose their pop-up only where our label has the name", function()
	local w = with_circles(nil, {
		{ "Rookie village", 50 }, { "Rookie", 50 }, { "Old Farm anomaly field", 199 },
		{ "Rookie Village", 201 }, { "Rookie Village", 50, 2 }, { "Springboard", 5 },
	})
	T.eq(w.circles[201], "disable_hint") T.eq(w.circles[202], "disable_hint") T.eq(w.circles[203], "disable_hint")
	T.eq(w.circles[204], "Rookie Village") T.eq(w.circles[205], "Rookie Village") T.eq(w.circles[206], "Springboard")
	T.eq(w.hints[1], "disable_hint")	-- our own point has no pop-up either
end)

-- 2.14.0 on Quark 1.5.5: the engine has no map_get_all_object_spots, and an error was logged
T.test("an engine without the list of map spots: labels, and the circles stay as they are", function()
	local w = setup()
	w.circles[1] = "Rookie Village"
	w.env.level.map_get_all_object_spots = nil
	w.info("ui_pda") w.frames()
	T.eq(w.count(), 3)
	T.eq(w.circles[1], "Rookie Village")
	w.info("ui_pda_hide")
	T.eq(w.count(), 0)
	T.eq(w.log, nil)
end)

T.test("circles: Russian names match without case and quotes", function()
	TEXTS.village = "\193\224\231\224 \171\215\232\241\242\238\227\238 \205\229\225\224\187"
	local w = with_circles(nil, { { "\193\224\231\224 \171\247\232\241\242\238\227\238 \237\229\225\224\187", 5 } })
	TEXTS.village = "Rookie Village"
	T.eq(w.circles[201], "disable_hint")
end)

T.test("circles get their pop-up back when the names are switched off", function()
	local options = {}
	local w = with_circles(options, { { "Rookie village", 50 } })
	w.info("ui_pda_hide") w.info("ui_pda") w.frames()
	T.eq(w.circles[201], "disable_hint")
	options.location_names, options.patches = false, false
	w.callbacks.mcm_option_change({ ["pdax/pdax_map_labels/location_names"] = true })
	T.eq(w.circles[201], "Rookie village")
end)

return T.run()
