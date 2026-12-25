local T = require("harness")
local CHANGERS = require("level_changers")

-- The real script over the real level changers of the game; a fake graph has one vertex per level
local function vec(x, y, z) return { x = x, y = y, z = z } end

local UNDERGROUND = { l04u_labx18 = true, l08u_brainlab = true, jupiter_underground = true, l03u_agr_underground = true, l10u_bunker = true,
	l12u_sarcofag = true, l12u_control_monolith = true, l13u_warlab = true, labx8 = true }

local function world(player_level, pos, opts)
	opts = opts or {}
	local ids, names, handlers = {}, {}, {}
	local function id_of(name)
		if not ids[name] then
			names[#names + 1] = name
			ids[name] = #names
		end
		return ids[name]
	end
	local objects, vars = opts.objects or {}, opts.vars or {}
	local actor = { position = function() return pos end }
	local logged = {}
	local locked = opts.locked or {} -- ["level level"] = true
	local clock = 0
	local env = T.load_script("../../20 Better Taskboard/gamedata/scripts/pdax_travel_distance", {
		db = { actor = actor },
		alife = function()
			return {
				level_id = function() return id_of(player_level) end,
				level_name = function(_, id) return names[id] end,
			}
		end,
		game_graph = function()
			return {
				valid_vertex_id = function(_, v) return v ~= 65535 end,
				vertex = function(_, v) return { level_id = function() return v end } end,
			}
		end,
		time_global = function() return clock end,
		alife_storage_manager = { get_state = function() return { opened_routes = opts.opened_routes } end },
		txr_routes = {
			get_map = function(name) return name end,
			is_route_discovered = function(a, b) return not (locked[a .. " " .. b] or locked[b .. " " .. a]) end,
		},
		SIMBOARD = { smarts_by_names = opts.smarts or {} },
		game_ini = function()
			return { r_string_ex = function(_, name) return UNDERGROUND[name] and "w_indoor_default" or "atmosfear" end }
		end,
		task_functor = { target_condlist = function(_, _, name) return (opts.stories or {})[name] end },
		game = { translate_string = function(s) return s == "st_pdax_tb_km" and "km" or "T_" .. s end },
		level = { object_by_id = function() return nil end },
		alife_object = function(id)
			local o = objects[id]
			return o and { id = id, m_game_vertex_id = id_of(o[1]), position = o[2] }
		end,
		load_var = function(_, key) return vars[key] end,
		RegisterScriptCallback = function(name, fn) handlers[name] = fn end,
		printf = function(...) logged[#logged + 1] = string.format(...) end,
	})
	env.on_game_start()
	if not opts.empty then
		for i, c in ipairs(CHANGERS) do
			handlers.server_entity_on_register({
				id = i, name = function() return c[1] end,
				position = vec(c[3], c[4], c[5]), m_game_vertex_id = id_of(c[2]),
				dest_position = vec(c[7], c[8], c[9]), dest_game_vertex_id = id_of(c[6]),
			}, "se_level_changer")
		end
	end
	handlers.server_entity_on_register({}, "se_item") -- anything else is ignored
	return env, logged, function(p, l) pos, player_level = p, l or player_level end, function(ms) clock = clock + ms end, function(id, name, from, a, to, b)
		handlers.server_entity_on_register({ id = id, name = function() return name end, position = a, m_game_vertex_id = id_of(from),
			dest_position = b, dest_game_vertex_id = id_of(to) }, "se_level_changer")
	end
end

local ROOKIE = vec(-210, -20, -145)
local WALK = 1.5 -- paths bend
-- The routes a loner starts with (routes_start.general in txr_routes); every other one is locked
local START = {}
for _, r in ipairs({ "l01_escape y04_pole", "l01_escape k00_marsh", "l01_escape l02_garbage", "l01_escape k01_darkscape",
	"l04_darkvalley y04_pole", "l04_darkvalley k02_trucks_cemetery", "l04_darkvalley l02_garbage", "l04_darkvalley k01_darkscape",
	"l02_garbage l03_agroprom", "l02_garbage l05_bar", "l05_bar l07_military", "l05_bar l06_rostok", "l08_yantar l06_rostok" }) do
	local a, b = r:match("(%S+) (%S+)")
	START[r], START[b .. " " .. a] = true, true
end
local SECRET = setmetatable({}, { __index = function(_, pair) return not START[pair] end })

local function km(level_from, from, level_to, to, locked)
	local env = world(level_from, from, { objects = { [7] = { level_to, to } }, vars = { t = { target_id = 7 } }, locked = locked })
	return env.to_task({ id = "t" }) / 1000
end

T.test("a lab behind the next door is near", function()
	T.ok(km("l04_darkvalley", vec(118, -3, -250), "l04u_labx18", vec(-2, 11, -14)) < 0.105)
	T.ok(km("l08_yantar", vec(0, -8, 0), "l08u_brainlab", vec(140, 37, -13)) < 0.18)
	T.ok(km("jupiter", vec(466, 45, -200), "jupiter_underground", vec(-49, 8, 440)) < 0.33)
end)
T.test("the same level is a straight line", function()
	T.near(km("l01_escape", vec(0, 0, 0), "l01_escape", vec(300, 0, 400)), 0.5, 0.001)
end)
T.test("Rookie Village to the Swamps and Bar: the walk times 1.5 plus the gaps on the map", function()
	T.near(km("l01_escape", ROOKIE, "k00_marsh", vec(558, 2, -181)), 0.16 * WALK + 0.29, 0.07)
	-- second exit to the Garbage (536 m, gap 760), Garbage (614 m, gap 520), Bar
	T.near(km("l01_escape", ROOKIE, "l05_bar", vec(389.8, 18.2, -300.1)), (0.536 + 0.614) * WALK + 0.76 + 0.52, 0.05)
end)
T.test("Call of Pripyat's guide jumps are no shortcut", function()
	T.ok(km("jupiter", vec(-30, 0, 200), "zaton", vec(0, 0, 0)) > 1)
end)
T.test("every level can be reached from Cordon, and the way back is as long", function()
	local seen = {}
	for _, c in ipairs(CHANGERS) do
		if c[1] ~= "fake_level_changer" and not seen[c[2]] then
			seen[c[2]] = true
			local there = km("l01_escape", ROOKIE, c[2], vec(c[3], c[4], c[5]))
			T.near(km(c[2], vec(c[3], c[4], c[5]), "l01_escape", ROOKIE), there, 0.001, c[2]) -- a gap is the same both ways
			T.ok(there < 14, c[2])
		end
	end
end)
T.test("only the level is known: from the card's text or the saved data", function()
	local env = world("l01_escape", ROOKIE, { vars = { b = { lvl_target = "l02_garbage" }, c = "wpn_ak74" } })
	local a = env.to_task({ id = "a" }, "T_l02_garbage")
	T.ok(a > 1000 and a < 3000, a)
	T.eq(env.to_task({ id = "b" }), a)
	T.eq(env.to_task({ id = "c" }), nil)
	T.eq(env.to_task({ id = "a" }, "somewhere"), nil)
	local d, here = env.to_task({ id = "a" }, "T_l01_escape")
	T.eq(d, 0) T.eq(here, "level")
end)
T.test("a saved target of an older offer is not used", function()
	local env = world("l01_escape", ROOKIE, { objects = { [7] = { "zaton", vec(0, 0, 0) } }, vars = { t = { target_id = 7 } } })
	T.eq(env.to_task({ id = "t" }, "T_l02_garbage"), env.to_task({ id = "x" }, "T_l02_garbage"))
end)
T.test("a dead target falls back to its level", function()
	local env = world("l01_escape", ROOKIE, { vars = { t = { target_id = 9, lvl_target = "zaton" } } })
	T.ok(env.to_task({ id = "t" }) > 3000)
end)
T.test("the player moves: the distance follows", function()
	local env, _, move = world("l01_escape", ROOKIE, { objects = { [7] = { "l02_garbage", vec(30, 0, -327) } }, vars = { t = { target_id = 7 } } })
	local far = env.to_task({ id = "t" })
	move(vec(31, 18, 690))
	T.ok(env.to_task({ id = "t" }) < 520 and far > 1200)
	move(vec(30, 0, -300), "l02_garbage")
	T.near(env.to_task({ id = "t" }), 27, 0.1)
end)
T.test("no transitions: one log line, the current level still works", function()
	local env, logged = world("l01_escape", ROOKIE, { empty = true, objects = { [7] = { "l01_escape", ROOKIE }, [8] = { "zaton", ROOKIE } },
		vars = { t = { target_id = 7 }, u = { target_id = 8 } } })
	T.eq(env.to_task({ id = "t" }), 0)
	T.eq(env.to_task({ id = "u" }), nil)
	T.eq(#logged, 1)
end)
T.test("Rookie Village to the Army Warehouses without the locked shortcuts: about 5 km, and little less with every route open", function()
	local to = vec(0, -10, 150)
	local start, open = km("l01_escape", ROOKIE, "l07_military", to, SECRET), km("l01_escape", ROOKIE, "l07_military", to)
	T.near(start, 5.0, 0.1)
	T.ok(open <= start and open > 4, open)
end)
T.test("a level behind locked routes only still has a distance", function()
	local free = km("l01_escape", ROOKIE, "l07_military", vec(0, -10, 150))
	local all = setmetatable({}, { __index = function() return true end })
	T.ok(km("l01_escape", ROOKIE, "l07_military", vec(0, -10, 150), all) >= free - 0.001)
	T.ok(km("l01_escape", ROOKIE, "l07_military", vec(0, -10, 150), all) < 8)
end)
T.test("a route bought on the spot counts after a few seconds; the option for open routes at once", function()
	local locked = { ["l02_garbage l06_rostok"] = true }
	local world_opts = { objects = { [7] = { "l06_rostok", vec(0, 0, 0) } }, vars = { t = { target_id = 7 } }, locked = locked }
	local env, _, _, wait = world("l01_escape", ROOKIE, world_opts)
	local before = env.to_task({ id = "t" })
	locked["l02_garbage l06_rostok"] = nil
	wait(6000)
	T.ok(env.to_task({ id = "t" }) < before - 200)
	locked["l02_garbage l06_rostok"] = true
	world_opts.opened_routes = true
	wait(6000)
	T.ok(env.to_task({ id = "t" }) < before - 200)
end)
T.test("offers without a location on the card: the level in the task's target line, New Tasks, a story object", function()
	local env = world("l01_escape", ROOKIE, { objects = { [5] = { "l08_yantar", vec(0, -8, 0) }, [6] = { "l01_escape", ROOKIE } }, stories = { x16 = 5, giver = 6 } })
	local d, here, name = env.to_task({ id = "a", target = "l02_garbage", target_functor = "mutants_in_map_target" })
	T.ok(d > 500) T.eq(here, nil) T.eq(name, "l02_garbage")
	d, here, name = env.to_task({ id = "a", target = "l01_escape", target_functor = "mutants_in_map_target" })
	T.eq(d, 0) T.eq(here, "level") T.eq(name, "l01_escape")
	d, _, name = env.to_task({ id = "esc_m_trader_task_new_tasks_addon_dead_night", target_functor = "f" })
	T.ok(d > 500) T.eq(name, "k01_darkscape")
	d, _, name = env.to_task({ id = "a", target = "x16", giver_id = 6 })
	T.ok(d > 500) T.eq(name, "l08_yantar")
	T.eq(env.to_task({ id = "a", target = "giver", giver_id = 6 }), nil)
	T.eq(env.to_task({ id = "a", target = "x16", target_functor = "general_fetch_task" }), nil)
	T.eq(env.to_task({ id = "a" }), nil)
end)
T.test("a transition added by a mod adds 150 m, one to an underground 30 m", function()
	local env, _, _, _, add = world("l01_escape", ROOKIE, { empty = true, objects = { [7] = { "new_level", vec(0, 0, 0) }, [8] = { "labx8", vec(0, 0, 0) } },
		vars = { t = { target_id = 7 }, u = { target_id = 8 } } })
	add(900, "some_new_changer", "l01_escape", ROOKIE, "new_level", vec(0, 0, 0))
	add(901, "some_new_lab", "l01_escape", ROOKIE, "labx8", vec(0, 0, 0))
	T.near(env.to_task({ id = "t" }), 150, 0.001)
	T.near(env.to_task({ id = "u" }), 30, 0.001)
end)
T.test("New Tasks: the spot itself on the own level, a smart terrain", function()
	local env = world("k01_darkscape", vec(-226.6, 4.5, -117.2))
	local d, place = env.to_task({ id = "esc_m_trader_task_new_tasks_addon_dead_night" })
	T.near(d, 200, 0.01) T.eq(place, "near") T.eq(env.text(d, place), "~200 T_st_pdax_tb_m")
	env = world("l08_yantar", vec(0, 0, 0), { smarts = { yan_smart_terrain_6_4 = { id = 3, position = vec(0, 0, 60) } } })
	d, place = env.to_task({ id = "bar_dolg_leader_task_urgent_orders" })
	T.eq(env.text(d, place), "T_st_pdax_tb_here")
end)
T.test("text", function()
	local env = world("l01_escape", ROOKIE)
	T.eq(env.text(1260), "~1.3 km")
	T.eq(env.text(40), "<0.1 km")
	T.eq(env.text(60), "~0.1 km")
	T.eq(env.text(1260.7, "near"), "~1200 T_st_pdax_tb_m")
	T.eq(env.text(373, "near"), "~300 T_st_pdax_tb_m")
	T.eq(env.text(100, "near"), "~100 T_st_pdax_tb_m")
	T.eq(env.text(99.9, "near"), "T_st_pdax_tb_here")
	T.eq(env.text(0, "level"), nil)
end)

return T.run()
