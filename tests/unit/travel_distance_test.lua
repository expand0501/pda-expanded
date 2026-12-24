local T = require("harness")
local CHANGERS = require("level_changers")

-- The real script over the real level changers of the game; a fake graph has one vertex per level
local function vec(x, y, z) return { x = x, y = y, z = z } end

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
		game = { translate_string = function(s) return s == "st_pdax_tb_km" and "km" or "T_" .. s end },
		level = { object_by_id = function() return nil end },
		alife_object = function(id)
			local o = objects[id]
			return o and { m_game_vertex_id = id_of(o[1]), position = o[2] }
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
	return env, logged, function(p, l) pos, player_level = p, l or player_level end
end

local ROOKIE = vec(-210, -20, -145)

local function km(level_from, from, level_to, to)
	local env = world(level_from, from, { objects = { [7] = { level_to, to } }, vars = { t = { target_id = 7 } } })
	return env.to_task("t") / 1000
end

T.test("a lab behind the next door is near", function()
	T.ok(km("l04_darkvalley", vec(118, -3, -250), "l04u_labx18", vec(-2, 11, -14)) < 0.05)
	T.ok(km("l08_yantar", vec(0, -8, 0), "l08u_brainlab", vec(140, 37, -13)) < 0.1)
	T.ok(km("jupiter", vec(466, 45, -200), "jupiter_underground", vec(-49, 8, 440)) < 0.2)
end)
T.test("the same level is a straight line", function()
	T.near(km("l01_escape", vec(0, 0, 0), "l01_escape", vec(300, 0, 400)), 0.5, 0.001)
end)
T.test("Rookie Village to the Swamps, Bar and Zaton", function()
	T.near(km("l01_escape", ROOKIE, "k00_marsh", vec(558, 2, -181)), 0.16, 0.05)
	T.near(km("l01_escape", ROOKIE, "l05_bar", vec(150, 0, 60)), 1.5, 0.3)
	T.near(km("l01_escape", ROOKIE, "zaton", vec(0, 0, 0)), 4.2, 0.4)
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
			T.near(km(c[2], vec(c[3], c[4], c[5]), "l01_escape", ROOKIE), there, 0.001, c[2])
			T.ok(there < 6, c[2])
		end
	end
end)
T.test("only the level is known: from the card's text or the saved data", function()
	local env = world("l01_escape", ROOKIE, { vars = { b = { lvl_target = "l02_garbage" }, c = "wpn_ak74" } })
	local a = env.to_task("a", "T_l02_garbage")
	T.ok(a > 400 and a < 1500, a)
	T.eq(env.to_task("b"), a)
	T.eq(env.to_task("c"), nil)
	T.eq(env.to_task("a", "somewhere"), nil)
	local d, here = env.to_task("a", "T_l01_escape")
	T.eq(d, 0) T.eq(here, true)
end)
T.test("a saved target of an older offer is not used", function()
	local env = world("l01_escape", ROOKIE, { objects = { [7] = { "zaton", vec(0, 0, 0) } }, vars = { t = { target_id = 7 } } })
	T.eq(env.to_task("t", "T_l02_garbage"), env.to_task("x", "T_l02_garbage"))
end)
T.test("a dead target falls back to its level", function()
	local env = world("l01_escape", ROOKIE, { vars = { t = { target_id = 9, lvl_target = "zaton" } } })
	T.ok(env.to_task("t") > 3000)
end)
T.test("the player moves: the distance follows", function()
	local env, _, move = world("l01_escape", ROOKIE, { objects = { [7] = { "l02_garbage", vec(30, 0, -327) } }, vars = { t = { target_id = 7 } } })
	local far = env.to_task("t")
	move(vec(31, 18, 690))
	T.ok(env.to_task("t") < 50 and far > 500)
	move(vec(30, 0, -300), "l02_garbage")
	T.near(env.to_task("t"), 27, 0.1)
end)
T.test("no transitions: one log line, the current level still works", function()
	local env, logged = world("l01_escape", ROOKIE, { empty = true, objects = { [7] = { "l01_escape", ROOKIE }, [8] = { "zaton", ROOKIE } },
		vars = { t = { target_id = 7 }, u = { target_id = 8 } } })
	T.eq(env.to_task("t"), 0)
	T.eq(env.to_task("u"), nil)
	T.eq(#logged, 1)
end)
T.test("text", function()
	local env = world("l01_escape", ROOKIE)
	T.eq(env.text(1260), "~1.3 km")
	T.eq(env.text(40), "<0.1 km")
	T.eq(env.text(60), "~0.1 km")
end)

return T.run()
