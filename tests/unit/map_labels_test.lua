local T = require("harness")

local FILE = "../../62 Map Labels/gamedata/scripts/pdax_map_labels"
local TEXTS = { village = "Rookie Village", bar = "100 Rads Bar", empty = "Old Farm" }

-- Places 1-3 have a name, 4 has none. People: squads 10+ with leaders 100+.
local function setup(options)
	local w = { spots = {}, texts = {}, patches = {}, commands = {}, callbacks = {}, added = 0, objects = {}, visited = {} }
	local smarts = {}
	local function place(id, name)
		smarts[id] = { smrt = { name = function() return name end }, squads = {} }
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
		local wnd = setmetatable({}, { __index = function() return function() end end })
		wnd.SetText = function(_, text) w.texts[#w.texts + 1] = text end
		wnd.InitTexture = function(_, name) w.patches[#w.patches + 1] = name end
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
			return { ParseFile = function() end, InitTextWnd = widget, InitStatic = widget }
		end,
		vector2 = function() return { set = function(self) return self end } end,
		GetARGB = function() return 0 end,
		level = {
			map_has_object_spot = function(id) return w.spots[id] and 1 or 0 end,
			map_add_object_spot = function(id) w.spots[id] = true w.added = w.added + 1 end,
			map_remove_object_spot = function(id) w.spots[id] = nil end,
			map_get_object_spot_static = function(id) return w.spots[id] and {} end,
		},
		AddUniqueCall = function(f) w.step = f end,
		RemoveUniqueCall = function(f) if w.step == f then w.step = nil end end,
		RegisterScriptCallback = function(name, f) w.callbacks[name] = f end,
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
	T.eq(#w.texts, 6)	-- shadow and text
	w.info("ui_pda_hide")
	T.eq(w.count(), 0)
	T.eq(w.log, nil)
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
	T.eq(table.concat(w.env.factions_at(1, w.smarts[1].squads), " "), "stalker csky army")
	w.info("ui_pda") w.frames()
	T.eq(#w.patches, 3)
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

T.test("an error removes the labels and is logged", function()
	local w = setup()
	w.info("ui_pda")
	w.env.level.map_get_object_spot_static = function() error("broken") end
	w.frames()
	T.eq(w.count(), 0)
	T.ok(w.log and w.log:find("failed"))
end)

return T.run()
