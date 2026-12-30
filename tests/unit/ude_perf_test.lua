local T = require("harness")

local METHODS = { "TickConversation", "NewsToggle", "ShouldFirePlayerRepGossip", "GossipAboutPlayer", "CountGroupConvs",
	"StartGroupConversation", "PickFreshConvId", "ProcessConversationTurn" }

-- A class like the engine's: reading a name it doesn't have is a Lua error (luabind, "no static ... in class")
local function class_with(names, extra)
	local members = {}
	for _, name in ipairs(names) do members[name] = function() return "UDE" end end
	for k, v in pairs(extra or {}) do members[k] = v end
	return setmetatable({}, {
		__index = function(_, k)
			if members[k] == nil then error("no static '" .. k .. "' in class 'DynamicNewsManager'") end
			return members[k]
		end,
		__newindex = function(_, k, v) members[k] = v end,
	}), members
end

local function start(manager)
	local lines = {}
	T.load_script("../../00 Core/gamedata/scripts/pdax_ude_perf", {
		dynamic_news_manager = manager or false,
		clsid = { online_offline_group_s = 1 },
		printf = function(f) lines[#lines + 1] = f end,
	}).on_game_start()
	return #lines
end

T.test("without UDE nothing happens: no error, no log line, no change", function()
	T.eq(start(nil), 0)
	T.eq(start({}), 0)
	local cls, members = class_with({ "NewsToggle" })
	T.eq(start({ DynamicNewsManager = cls }), 0)
	T.eq(members.NewsToggle(), "UDE")
	T.eq(members.TickConversation, nil)
end)

T.test("with UDE only the two scanning functions are replaced", function()
	local cls, members = class_with(METHODS)
	local tick, gossip, turn = members.TickConversation, members.GossipAboutPlayer, members.ProcessConversationTurn
	T.eq(start({ DynamicNewsManager = cls }), 1)
	T.eq(members.TickConversation ~= tick, true)
	T.eq(members.GossipAboutPlayer ~= gossip, true)
	T.eq(members.ProcessConversationTurn, turn)
end)

T.test("another UDE version, or the standalone patch: nothing is replaced", function()
	local cls, members = class_with({ "TickConversation", "NewsToggle" })
	local tick = members.TickConversation
	T.eq(start({ DynamicNewsManager = cls }), 1)
	T.eq(members.TickConversation, tick)
	cls, members = class_with(METHODS, { __ude_perf_patch = true })
	tick = members.TickConversation
	T.eq(start({ DynamicNewsManager = cls }), 0)
	T.eq(members.TickConversation, tick)
end)

T.test("UDE is told from the game's own news manager", function()
	local function has(manager)
		return T.load_script("../../00 Core/gamedata/scripts/pdax_ude_perf", { dynamic_news_manager = manager }).has_ude()
	end
	T.eq(has({ DynamicNewsManager = (class_with(METHODS)) }), true)
	T.eq(has({ DynamicNewsManager = (class_with({ "NewsToggle" })) }), false)
	T.eq(has(false), false)
end)

-- One squad per faction in a small world; talks(...) = how often each faction talked in 400 tries
local PEOPLE = { stalker = 6, dolg = 6, bandit = 3, renegade = 4, isg = 1, trader = 5 }
local function talks(opt)
	local objects, squads, id = {}, {}, 0
	for comm, n in pairs(opt.people or PEOPLE) do
		local members = {}
		for i = 1, n do
			id = id + 1
			local npc_id = 1000 + id
			objects[npc_id] = { id = npc_id, group_id = 1, m_game_vertex_id = 1, clsid = function() return 2 end,
				alive = function() return true end, community = function() return comm end }
			members[i] = { id = npc_id }
		end
		id = id + 1
		squads[id] = true
		objects[id] = { clsid = function() return 1 end, squad_members = function()
			local i = 0
			return function() i = i + 1 return members[i] end
		end }
	end
	local cls, methods = class_with(METHODS)
	local heard = {}
	local function said(self, faction)
		heard[faction] = (heard[faction] or 0) + 1
		return false
	end
	methods.NewsToggle = function() return false end
	methods.ShouldFirePlayerRepGossip = function() return false end
	methods.CountGroupConvs = function() return 1 end
	methods.StartGroupConversation = said
	methods.PickFreshConvId = function() return 1 end
	methods.ProcessConversationTurn = said
	T.load_script("../../00 Core/gamedata/scripts/pdax_ude_perf", {
		dynamic_news_manager = { DynamicNewsManager = cls },
		clsid = { online_offline_group_s = 1 }, AC_ID = 0, printf = function() end,
		SIMBOARD = { squads = squads }, IsStalker = function(_, c) return c == 2 end,
		alife = function() return { object = function(_, i) return objects[i] end, level_name = function() return "far" end } end,
		game_graph = function() return { vertex = function() return { level_id = function() return 1 end } end } end,
		level = { name = function() return "here" end }, db = { actor = { position = function() end } },
		game = { get_game_time = function() return 0 end, translate_string = function(s)
			return (string.find(s, "renegade") and not opt.renegade_texts or string.find(s, "zombied")) and s or (string.find(s, "_1_turn_1$") or string.find(s, "_msg_1$")) and "text" or s
		end },
		ranks = { get_obj_rank_name = function() return "novice" end }, item_device = { is_pda_charged = function() return true end },
		get_actor_true_community = function() return opt.own or "stalker" end, ResetTimeEvent = function() end,
		pdax_networks = T.load_script("../../00 Core/gamedata/scripts/pdax_networks", {
			hpio_mcm = { get = function() return opt.on end }, pdax_pda = { faction_rule = function() return opt.sees end },
			get_actor_true_community = function() return opt.own or "stalker" end, time_global = function() return 0 end,
			game_relations = { is_factions_enemies = function() return true end }, item_milpda = false,
		}),
	}).on_game_start()
	math.randomseed(7)
	for _ = 1, 400 do
		methods.TickConversation({ conv_timer = 240, last_speaker_time = {}, NewsToggle = methods.NewsToggle,
			ShouldFirePlayerRepGossip = methods.ShouldFirePlayerRepGossip, CountGroupConvs = methods.CountGroupConvs,
			StartGroupConversation = said, PickFreshConvId = methods.PickFreshConvId, ProcessConversationTurn = said })
	end
	return heard
end
local function all() return true end

T.test("overhearing: factions the PDA shows, half of the time", function()
	local h = talks({ on = true, sees = all })
	T.eq(h.loner > 70 and h.loner < 130, true)
	T.eq(h.dolg + h.bandit > 70 and h.dolg + h.bandit < 130, true)
	T.eq(h.dolg > h.bandit, true) -- more people
	T.eq(h.renegade, nil) -- UDE has no texts
	T.eq(h.isg, nil) -- one person only
	T.eq(h.trader, nil)
	h = talks({ on = true, sees = function(comm) return comm == "bandit" end })
	T.eq(h.bandit > 70, true)
	T.eq(h.dolg, nil)
end)

T.test("overhearing: only the own faction when off, without a rule, or when the PDA shows nobody", function()
	for _, opt in ipairs({ { on = false, sees = all }, { on = true }, { on = true, sees = function() return false end } }) do
		local h = talks(opt)
		T.eq(h.loner > 150, true)
		h.loner = nil
		T.eq(next(h), nil)
	end
end)

T.test("overhearing: others still talk when the own faction can't; nobody at all is no error", function()
	local h = talks({ on = true, sees = all, people = { stalker = 1, dolg = 4 } })
	T.eq(h.loner, nil)
	T.eq(h.dolg > 150, true)
	T.eq(next(talks({ on = true, sees = all, people = { stalker = 1 } })), nil)
	-- a player whose faction has no texts: every conversation is another faction's (175-225 of 400 tries)
	h = talks({ on = true, sees = all, own = "zombied", people = { zombied = 4, dolg = 4 } })
	T.eq(h.zombied, nil)
	T.eq(h.dolg > 160, true)
end)

T.test("a Renegade player always hears Bandits, UDE has nothing for Renegades", function()
	for _, opt in ipairs({ { on = false, sees = all }, { on = true }, { on = true, sees = function() return false end } }) do
		opt.own = "renegade"
		local h = talks(opt)
		T.eq(h.bandit > 160, true)
		h.bandit = nil
		T.eq(next(h), nil)
	end
	local h = talks({ on = true, sees = all, own = "renegade" })
	T.eq(h.bandit > 70 and h.loner + h.dolg > 70, true)
end)

T.test("a Renegade player hears Renegades once their texts exist (UDE Russian Revised)", function()
	local h = talks({ on = false, sees = all, own = "renegade", renegade_texts = true })
	T.eq(h.renegade > 160, true)
	h.renegade = nil
	T.eq(next(h), nil)
	h = talks({ on = true, sees = all, renegade_texts = true })
	T.eq(h.renegade > 20, true) -- and other factions' players can overhear them
end)

-- Gossip about the player, four turns long. state.off = emission, state.empty = PDA without charge.
-- Returns the text ids sent; before_turn(turn, state) runs before each delayed turn
-- texts(id) = a text of its own for that id
local function gossip(reputation, before_turn, extra, texts, player)
	local state, sent, events = {}, {}, {}
	local people, members = {}, {}
	for i = 1, 3 do
		people[i] = { id = i, group_id = 1, clsid = function() return 2 end, alive = function() return true end,
			community = function() return "stalker" end, character_name = function() return "Name" end, character_icon = function() return "icon" end }
		members[i] = { id = i }
	end
	people[9] = { clsid = function() return 1 end, squad_members = function()
		local i = 0
		return function() i = i + 1 return members[i] end
	end }
	local cls, methods = class_with(METHODS, extra)
	T.load_script("../../00 Core/gamedata/scripts/pdax_ude_perf", {
		dynamic_news_manager = { DynamicNewsManager = cls },
		clsid = { online_offline_group_s = 1 }, AC_ID = 0, printf = function() end, strformat = string.format,
		SIMBOARD = { squads = { [9] = true } }, IsStalker = function(_, c) return c == 2 end,
		alife = function() return { object = function(_, i) return people[i] end,
			actor = function() return { character_name = function() return player or "Player" end } end } end,
		db = { actor = { character_reputation = function() return 0 end } },
		utils_obj = { get_reputation_name = function() return reputation end },
		ranks = { get_obj_rank_name = function() return "novice" end },
		game = { get_game_time = function() return 0 end, translate_string = function(s)
			return texts and texts(s) or string.find(s, "_conv_1_[1-4]$") and "text " .. s or s
		end },
		urr_names = texts and T.load_script("../../../../ude-russian-revised/src/gamedata/scripts/urr_names", {}) or nil,
		item_device = { is_pda_charged = function() return not state.empty end },
		get_actor_true_community = function() return "stalker" end,
		pdax_networks = { is_muted = function() return false end },
		dynamic_news_helper = { send_tip = function(msg) sent[#sent + 1] = msg end },
		CreateTimeEvent = function(_, _, _, f) events[#events + 1] = f end,
	}).on_game_start()
	methods.GossipAboutPlayer({ NewsToggle = function() return state.off or false end })
	local turn = 1
	while events[1] do
		turn = turn + 1
		if before_turn then before_turn(turn, state) end
		T.eq(table.remove(events, 1)(), true) -- the event is over
	end
	return sent
end

T.test("gossip: every reputation gets its own tier", function()
	local TIERS = { terrible = 1, really_bad = 1, very_bad = 1, bad = 1, neutral = 2, good = 2, very_good = 3, really_good = 3, excellent = 3 }
	math.randomseed(7)
	for name, tier in pairs(TIERS) do
		local seen = 0
		for _ = 1, 30 do
			local found = string.match(gossip("st_reputation_" .. name)[1], "gossip_rep_(%d)")
			if found then
				seen = seen + 1
				T.eq(found, tostring(tier))
			end
		end
		T.eq(seen > 0, true)
	end
end)

T.test("gossip: ends for good in an emission or without a charged PDA", function()
	T.eq(#gossip("st_reputation_good"), 4)
	for _, what in ipairs({ "off", "empty" }) do
		-- the reason is there at turn 3 only: turn 4 must not come either
		T.eq(#gossip("st_reputation_good", function(turn, state) state[what] = turn == 3 end), 2)
	end
end)

T.test("gossip: the faction's own texts with UDE Russian Revised, the common ones with UDE", function()
	local own = { GossipTexts = function(self, comm, kind) return "own_" .. comm .. "_" .. kind .. "_conv_" end }
	local sent = gossip("st_reputation_good", nil, own)
	T.eq(#sent, 4)
	T.eq(string.match(sent[1], "^text own_stalker_r%a+_%d_conv_1_1$") ~= nil, true)
	T.eq(string.match(gossip("st_reputation_good")[1], "^text st_dyn_news_player_gossip_r%a+_%d_conv_1_1$") ~= nil, true)
end)

-- cp1251: "u Volka", "so Strelkom" (join adds the o), Latin names stay
T.test("gossip: UDE Russian Revised's _case lines decline the player's name, the others keep it", function()
	local U, SO, S = "\243 ", "\241\238 ", "\241 "
	local function lines(id)
		if string.find(id, "_conv_1_1_case$") then return U .. "%player_name:gen%, %player_name%." end
		if string.find(id, "_conv_1_2_case$") then return S .. "%player_name:ins%." end
		if string.find(id, "_conv_1_3$") then return "%player_name%!" end
	end
	local STRELOK = "\209\242\240\229\235\238\234"
	local sent = gossip("st_reputation_good", nil, nil, lines, STRELOK)
	T.eq(sent[1], U .. "\209\242\240\229\235\234\224, " .. STRELOK .. ".")
	T.eq(sent[2], SO .. "\209\242\240\229\235\234\238\236.")
	T.eq(sent[3], STRELOK .. "!")
	T.eq(#sent, 4)
	T.eq(gossip("st_reputation_good", nil, nil, lines)[1], U .. "Player, Player.")
end)

return T.run()
