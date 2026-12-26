local T = require("harness")

local FILE = "../../20 Better Taskboard/gamedata/scripts/z_taskboard_bounty_variants"

-- Members of squads 100+; every target rule has one person who breaks only that rule.
local function setup()
	local w = { now = 0, reads = 0, objects = {}, squads = {}, story = {}, squad_relation = {}, saved = {} }

	local function squad(id, target, relation)
		local s = { id = id, assigned_target_id = target, members = {}, clsid = function() return "squad" end }
		s.squad_members = function(self)
			local i = 0
			return function()
				i = i + 1
				return self.members[i] and { id = self.members[i] }
			end
		end
		w.objects[id], w.squads[id], w.squad_relation[id] = s, true, relation
		return s
	end
	w.person = function(id, group, o)
		o = o or {}
		w.objects[id] = {
			id = id, group_id = group, m_game_vertex_id = o.level or "l01_escape", comm = o.comm or "bandit",
			clsid = function() return o.monster and "monster" or "stalker" end,
			alive = function() return not o.dead end,
			section_name = function() return o.section or "sim_default_bandit_1" end,
			character_name = function() return "n" .. id end,
			character_icon = function() return "icon" end,
		}
		if group ~= 65535 and w.objects[group] then table.insert(w.objects[group].members, id) end
	end
	w.squad = squad

	local sim = {
		object = function(_, id) w.reads = w.reads + 1 return w.objects[id] end,
		level_name = function(_, id) return id end,
		actor = function() return {} end,
	}
	w.manager = { bounties_by_id = {} }
	w.effects = {}
	w.env = T.load_script(FILE, {
		AC_ID = 0, time_global = function() return w.now end, printf = function() end,
		alife = function() return sim end, alife_object = function(id) return w.objects[id] end,
		game_graph = function() return { vertex = function(_, v) return { level_id = function() return v end } end } end,
		IsStalker = function(_, class) return class == "stalker" end,
		get_object_story_id = function(id) return w.story[id] end,
		alife_character_community = function(o) return o.comm end,
		game_relations = { get_squad_goodwill_to_actor_by_id = function(id) return w.squad_relation[id] end },
		simulation_objects = {
			base_smarts = { base = true },
			is_on_the_nearby_level = function(_, o) return o.m_game_vertex_id == "l01_escape" end,
		},
		SIMBOARD = { squads = w.squads, smarts = { [1] = { smrt = { name = function() return "base" end } } } },
		blacklist_helper = {
			TaskBlacklist = {}, GetNorthernMaps = function() return { north = true } end, GetSouthernMaps = function() return {} end,
			ShouldBlacklistNorth = function() return true end,
		},
		level = { name = function() return "l01_escape" end }, db = { actor = {} },
		axr_task_manager = w.manager, xr_effects = w.effects, save_var = function() end,
		game = { translate_string = function(s) return s end }, task_manager = { task_ini = { r_string_ex = function() return "x" end } },
		sim_offline_combat = { task_squads = {} }, CreateTimeEvent = function() end,
		RegisterScriptCallback = function(_, f) w.install = f end,
	})
	w.env.on_game_start()
	w.install()
	w.offer = function(nearby) w.effects.setup_bounty_task(nil, nil, { "job", "false", nearby or "false", "bandit" }) end
	-- all targets the player can switch between
	w.targets = function()
		local out, first = {}, w.manager.bounties_by_id.job
		if not first then return "" end
		out[1] = first
		for _ = 1, 3 do
			w.env.SelectVariant("job", 1)
			local id = w.manager.bounties_by_id.job
			if id == first then break end
			out[#out + 1] = id
		end
		table.sort(out)
		return table.concat(out, ",")
	end
	return w
end

local function spoil(w)
	w.squad(110, nil, "enemy")
	w.person(20, 110, { dead = true })
	w.person(21, 110, { comm = "dolg" })
	w.person(22, 110, { section = "unique_bandit" })
	w.person(23, 110, { monster = true })
	w.person(24, 110, { level = "north" })
	w.person(25, 110, { level = "l10_radar" })
	w.person(26, 110)
	w.story[26] = "boss"
	w.squad(111, nil, "friend")
	w.person(27, 111)
	w.squad(112, nil, "enemy")
	w.person(28, 112)
	w.story[112] = "story_squad"
	w.squad(113, 1, "enemy") -- on its way to a base
	w.person(29, 113)
	w.person(30, 65535) -- no squad
	w.squads[114] = true -- listed, but its object is gone
end

T.test("the squads give every valid target and none that breaks a rule", function()
	local w = setup()
	w.squad(100, nil, "enemy")
	w.person(5, 100)
	w.person(6, 100)
	w.squad(101, nil, "neutral")
	w.person(7, 101)
	spoil(w)
	w.offer()
	T.eq(w.targets(), "5,6,7")
end)

T.test("enemies come before neutrals, near before far", function()
	local w = setup()
	w.squad(100, nil, "enemy")
	for id = 1, 3 do w.person(id, 100) end
	w.squad(101, nil, "neutral")
	w.person(7, 101)
	w.offer()
	T.eq(w.targets(), "1,2,3")

	w = setup()
	w.squad(100, nil, "enemy")
	w.person(1, 100, { level = "far" })
	w.squad(101, nil, "neutral")
	for id = 7, 9 do w.person(id, 101) end
	w.offer("true")
	T.eq(w.targets(), "7,8,9")
end)

T.test("the search reads squads and their members only", function()
	local w = setup()
	w.squad(100, nil, "enemy")
	w.person(5, 100)
	w.offer()
	T.ok(w.reads < 10, "objects read: " .. w.reads)
end)

T.test("nobody found: cards don't search again for 5 seconds, a refresh does", function()
	local w = setup()
	spoil(w)
	w.offer()
	T.eq(w.targets(), "")
	w.reads = 0
	w.now = 4999
	T.eq(w.env.GetVariantInfo("job"), nil)
	T.eq(w.reads, 0)
	w.now = 5000
	w.env.GetVariantInfo("job")
	T.ok(w.reads > 0)

	w.squad(100, nil, "enemy")
	w.person(5, 100)
	w.offer() -- same moment as the last empty search
	T.eq(w.targets(), "5")
end)

T.test("plain Anomaly, without GAMMA's blacklist: targets are offered, none found is no error", function()
	local w = setup()
	rawset(w.env, "blacklist_helper", false)
	w.offer()
	T.eq(w.targets(), "")
	w.squad(100, nil, "enemy")
	w.person(5, 100)
	w.offer()
	T.eq(w.targets(), "5")
end)

return T.run()
