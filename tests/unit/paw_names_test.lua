-- the waypoint target's name (part 65): one case per kind of target
local T = require("harness")

local function load(target, extra)
	local known = { st_paw_pin_default_name = "Pinned Map Location", encyclopedia_mutants_blind_dog = "Blind dog", st_agr_smart_name = "Army. Gate", st_stash_item = "Toolbox", ["stalker squad"] = "?" , stalker = "Loners" }
	local stubs = {
		game = { translate_string = function(s) return known[s] or s end },
		clsid = { script_zone = 9, script_restr = 1, smart_terrain = 2, online_offline_group_s = 3, script_trader = 4 },
		alife_object = function() return target end,
		level = { object_by_id = function() return extra and extra.obj end },
		ini_sys = { r_string_ex = function(_, sec, key) return key == "kind" and sec == "dog_red" and "dog" or nil end },
		IsInvbox = function(_, c) return c == 5 end,
		IsStalker = function(_, c) return c == 6 end,
		IsMonster = function(_, c) return c == 7 end,
		se_load_var = function() return extra and extra.hint end,
		str_explode = function(s) local t = {} for w in s:gmatch("[^%. ]+") do t[#t + 1] = w end return t end,
		tasks_placeable_waypoints = { debuglogs = false, pins = extra and extra.pins or {} },
	}
	return T.load_script("../../65 Waypoint and Map Pins/gamedata/scripts/pdax_paw_names", stubs)
end

local function target(cls, name, fields)
	local o = { name = function() return name end, clsid = function() return cls end, character_name = function() return "Wolf" end }
	for k, v in pairs(fields or {}) do o[k] = v end
	return o
end

local function obj(section) return { section = function() return section end } end

T.test("the name of each kind of waypoint target", function()
	T.eq(load(target(6, "n")).get(5), "Wolf")
	T.eq(load(target(2, "agr_smart")).get(5), "Army - Gate")
	T.eq(load(target(3, "sq", { player_id = "stalker" })).get(5), "Loners squad")
	T.eq(load(target(7, "d1"), { obj = obj("dog_red") }).get(5), "Blind dog")
	T.eq(load(target(5, "box1"), { obj = obj("box"), hint = "Behind the wall" }).get(5), "Behind the wall")
	T.eq(load(target(5, "box1"), { obj = obj("box") }).get(5), "Unknown stash")
	T.eq(load(target(9, "script_zone7"), { obj = obj("script_zone") }).get(5), "Pinned Map Location")
	T.eq(load(target(9, "script_zone7"), { pins = { [5] = { name = "" } } }).get(5), "Pinned Map Location")
	T.eq(load(target(9, "script_zone7"), { pins = { [5] = { name = "My cache" } } }).get(5), "My cache")
	T.eq(load(nil).get(5), "unknown")
	T.eq(load(nil).get(0), nil)
end)

return T.run()
