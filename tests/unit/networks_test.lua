-- Which factions the Zone news lets through, the mute list, the notices and the state shown by the PDA hacking panel
local T = require("harness")

local HOUR = 3600
local ENEMY = { bandit = true, renegade = true, monolith = true }

-- opt: on, warn = MCM; sees = set of factions the PDA shows (nil = no rule); mil = fields of item_milpda; now = game seconds
local function setup(opt)
	local env = { clock = 0, sent = {}, callbacks = {}, events = {} }
	local made = {}
	made.__init = function(self)
		self.channel_status = { general = true, stalker = true, dolg = true, bandit = true, army = false, monolith = false, army_npc = true }
	end
	made.PushToChannel = function(_, name, message, fifo) return name .. tostring(message.Mg) .. tostring(fifo) end
	for name, f in pairs(opt.class or {}) do made[name] = f end
	env.class_table = made
	local mil = opt.mil or false
	if mil then
		mil.data = mil.data or {}
		mil.get_faction_data = function(c) return mil.data[c] end
		mil.is_actor_enemy = function(c) return ENEMY[c] end
		mil.is_blacklisted = function(c) return c == "greh" end
		mil.actor_pda_can_see_mapspot = function(c) return opt.sees[c] end
		mil.gain_modes = { take = 1, read = 2, scrap = 4 }
	end
	env.net = T.load_script("../../00 Core/gamedata/scripts/pdax_networks", {
		hpio_mcm = { get = function(key) if key == "messages_follow_pda" then env.asked = true return opt.on end return opt.warn end },
		pdax_pda = { faction_rule = function() return opt.sees and function(c) return opt.sees[c] end or nil end },
		get_actor_true_community = function() return opt.own or "stalker" end,
		time_global = function() env.clock = env.clock + 2000 return env.clock end,
		game_relations = { is_factions_enemies = function(_, c) return ENEMY[c] or false end },
		item_milpda = mil, ui_mcm = { get = function() return opt.decrypt end }, dynamic_news_manager = { DynamicNewsManager = made },
		utils_catspaw_common = { get_time_elapsed = function() return opt.now or 0 end },
		game = { translate_string = function(id) return opt.text and opt.text[id] or id end }, printf = function(...) env.logged = string.format(...) end,
		db = { actor = { alive = function() return true end } }, item_device = { is_pda_charged = function() return true end },
		dynamic_news_helper = { send_tip = function(text) env.sent[#env.sent + 1] = text end },
		RegisterScriptCallback = function(name, f) env.callbacks[name] = f end, ResetTimeEvent = function() end,
		CreateTimeEvent = function(_, _, _, f) env.tick = f end,
	})
	env.net.on_game_start()
	env.callbacks.actor_on_first_update()
	env.manager = {}
	made.__init(env.manager)
	return env
end

T.test("the rule: own and neutral always, enemies and the four private factions as the PDA shows them", function()
	local net = setup({ on = true, sees = { stalker = true, dolg = true, monolith = true } }).net
	for comm, want in pairs({ stalker = "full", dolg = "full", freedom = "no_place", bandit = "none", army = "none", monolith = "full" }) do
		T.eq(net.access(comm), want)
	end
	T.eq(net.shows_place("freedom"), false)
	T.eq(net.shows_place("dolg"), true)
	T.eq(net.shows_place("zombied"), true)
	T.eq(net.shows_place(nil), true)
	net = setup({ on = true, own = "army", sees = {} }).net
	T.eq(net.access("army"), "full")
	T.eq(net.shows_place("army"), true)
end)

T.test("switch off, or no rule: the game's own channels, everyone's location", function()
	for _, opt in ipairs({ { on = false, sees = {} }, { on = true } }) do
		local env = setup(opt)
		T.eq(env.net.access("bandit"), "full")
		T.eq(env.net.access("army"), "news")
		T.eq(env.net.shows_place("bandit"), true)
		T.eq(env.manager.channel_status.bandit, true)
		T.eq(env.manager.channel_status.army, false)
		T.eq(env.class_table.PushToChannel({}, "army", { Mg = "x" }, 5), "armyx5")
	end
end)

T.test("channel_status answers by the rule, other channels and writes keep working", function()
	local env = setup({ on = true, sees = { army = true } })
	local channels = env.manager.channel_status
	T.eq(channels.army, true)
	T.eq(channels.bandit, false)
	T.eq(channels.general, true)
	T.eq(channels.army_npc, true)
	T.eq(channels.unheard_of, nil)
	channels.monolith = true		-- UDE writes its four private factions
	T.eq(channels.monolith, false)
	channels.general = false
	T.eq(channels.general, false)
end)

T.test("announcements of a faction that isn't heard are dropped, companions and the general channel pass", function()
	local env = setup({ on = true, sees = {}, text = { st_dyn_news_sender_companion = "Companion" } })
	local push = env.class_table.PushToChannel
	T.eq(push({}, "bandit", { Mg = "x" }), false)
	T.eq(push({}, "bandit", { Mg = "x", Se = "Vasya, Companion" }, 1), "banditx1")
	T.eq(push({}, "general", { Mg = "x" }, 1), "generalx1")
	T.eq(push({}, "stalker", { Mg = "x" }, 1), "stalkerx1")
end)

T.test("a muted faction is silent with the switch on and off, the choice is saved", function()
	for _, on in ipairs({ true, false }) do
		local env = setup({ on = on, sees = { stalker = true, dolg = true } })
		env.net.set_muted("dolg", true)
		T.eq(env.manager.channel_status.dolg, false)
		T.eq(env.class_table.PushToChannel({}, "dolg", { Mg = "x" }), false)
		T.eq(env.net.overhears("dolg", "stalker"), false)
		local save = {}
		env.callbacks.save_state(save)
		local loaded = setup({ on = on, sees = { stalker = true, dolg = true } })
		loaded.callbacks.load_state(save)
		T.eq(loaded.net.is_muted("dolg"), true)
		loaded.net.set_muted("dolg", false)
		T.eq(loaded.manager.channel_status.dolg, true)
		loaded.callbacks.load_state({})		-- a save from before this version
		T.eq(loaded.net.is_muted("dolg"), false)
	end
end)

T.test("a muted own faction: its conversations stop, also those of a Renegade's stand-in", function()
	local net = setup({ on = true, own = "renegade", sees = {} }).net
	T.eq(net.overhears("bandit", "bandit"), true)
	net.set_muted("renegade", true)
	T.eq(net.overhears("bandit", "bandit"), false)
end)

T.test("an older Milspec PDA without the functions for the data (1.15, modpack Zona): no hacking, no crash", function()
	for _, name in ipairs({ "get_faction_data", "is_blacklisted" }) do
		local mil = { progressive_vis = true, access_time = 7, reset_time_coef = 24 * HOUR }
		local env = setup({ on = true, warn = true, sees = {}, mil = mil })
		mil[name] = nil
		env.tick()
		T.eq(env.net.has_progress(), false)
		T.eq(env.net.progress("dolg"), nil)
		T.eq(env.sent[1], "st_pdax_net_intro st_pdax_net_intro_where")
	end
end)

T.test("the explanation comes once, without the hacking part when there is no progression", function()
	local env = setup({ on = true, sees = {} })
	env.tick() env.tick()
	T.eq(#env.sent, 1)
	T.eq(env.sent[1], "st_pdax_net_intro st_pdax_net_intro_where")
	env = setup({ on = true, sees = {}, mil = { progressive_vis = true } })
	env.tick()
	T.eq(env.sent[1], "st_pdax_net_intro st_pdax_net_intro_hack st_pdax_net_intro_where_hack")
	local save = {}
	env.callbacks.save_state(save)
	env = setup({ on = true, sees = {} })
	env.callbacks.load_state(save)
	env.tick()
	T.eq(#env.sent, 0)
	env = setup({ on = false, sees = {} })
	env.tick()
	T.eq(#env.sent, 0)
end)

local TEXT = { st_pdax_net_plural = "eng", st_pdax_net_hour_5 = "%d hours", st_pdax_net_hour_1 = "%d hour", st_pdax_net_day_5 = "%d days",
	st_pdax_net_expires_one = "one %s %s", st_pdax_net_expires_many = "many %s: %s", st_faction_bandit = "\171B\187",
	st_faction_renegade = "R", st_faction_monolith = "M" }
local function hacked(opt)
	local mil = { progressive_vis = true, access_resets = true, only_enemy_resets = true, access_time = opt.days or 7, reset_time_coef = 24 * HOUR,
		data = { bandit = { req = 100, progress = 100, unlocked = 1, reset = 20 * HOUR },
			renegade = { req = 100, progress = 140, unlocked = 2, reset = 21 * HOUR },
			dolg = { req = 100, progress = 100, unlocked = 3, reset = 20 * HOUR },
			monolith = { req = 100, progress = 30 }, greh = { req = 100 } } }
	return setup({ on = false, warn = opt.warn, sees = { bandit = true }, mil = mil, now = opt.now, text = TEXT }), mil
end

T.test("warning: once per access, several in one message, not for muted or friendly factions", function()
	local env, mil = hacked({ warn = true, now = 8.5 * HOUR })
	env.tick() env.tick()
	T.eq(table.concat(env.sent, "|"), "one B 12 hours")
	mil.data.bandit.unlocked, mil.data.bandit.reset = 5, 20 * HOUR		-- hacked again
	env.tick()
	T.eq(#env.sent, 2)
	env = hacked({ warn = true, now = 10 * HOUR })
	env.tick()
	T.eq(env.sent[1], "many 10 hours: \171B\187, R")
	env = hacked({ warn = true, now = 10 * HOUR })
	env.net.set_muted("bandit", true)
	env.tick()
	T.eq(env.sent[1], "one R 11 hours")
end)

T.test("warning: none too early, when switched off, or when the access is that short from the start", function()
	for _, opt in ipairs({ { warn = true, now = 0 }, { warn = false, now = 10 * HOUR }, { warn = true, now = 10 * HOUR, days = 0.5 } }) do
		local env = hacked(opt)
		env.tick()
		T.eq(#env.sent, 0)
	end
end)

T.test("hacking panel: progress is capped, states, only accesses that end have a time", function()
	local net = hacked({ now = 0 }).net
	local function state(comm) return net.network_state(comm, net.progress(comm)) end
	T.eq(net.progress("renegade").have, 100)
	T.eq(state("bandit"), "open")
	T.eq(state("renegade"), "weak")
	T.eq(state("monolith"), "partial")
	T.eq(state("greh"), "hidden")
	T.eq(net.progress("bandit").left, 20 * HOUR)
	T.eq(net.progress("dolg").left, nil)
	T.eq(net.progress("monolith").left, nil)
	-- Milspec PDA asks for data of hostile factions only: a neutral one is open without any
	T.eq(net.network_state("bandit", { have = 0, need = 100 }), "open")
	T.eq(net.time_text(50 * HOUR), "2 days")
	T.eq(net.time_text(10), "1 hour")
	T.eq(setup({ on = true, sees = {} }).net.has_progress(), false)
end)

T.test("Russian number forms", function()
	local net = setup({ on = true }).net
	for n, form in pairs({ [1] = "1", [2] = "2", [4] = "2", [5] = "5", [11] = "5", [12] = "5", [21] = "1", [22] = "2", [30] = "5" }) do
		T.eq(net.plural(n, true), form)
	end
	T.eq(net.plural(21, false), "5")
end)

T.test("the hint names Milspec PDA's own way of collecting data", function()
	for _, case in ipairs({ { 1, true, "take_decrypted" }, { 2, true, "read_decrypted" }, { 2, false, "read" }, { 4, true, "scrap" } }) do
		local net = setup({ sees = {}, decrypt = case[2], mil = { progress_gain_mode = case[1] } }).net
		T.eq(net.hint_id(), "st_pdax_net_hint_" .. case[3])
	end
end)

T.test("Lost to the Zone's soldiers and sinners follow Military and Sin", function()
	local env = setup({ on = false })
	env.net.set_muted("army", true)
	T.eq(env.manager.channel_status.army_npc, false)
	env = setup({ on = true, sees = {} })
	T.eq(env.manager.channel_status.army_npc, false)
	T.eq(env.net.shows_place("army_npc"), false)
end)

T.test("without a rule MCM isn't asked for an option it doesn't list", function()
	local env = setup({ on = true })
	env.net.access("bandit")
	T.eq(env.asked, nil)
end)

T.test("muting a faction also empties its queue, companions stay", function()
	local env = setup({ on = false, class = { TickNews = function(self) self.sent = #self.queue.dolg end,
		CheckFactionChange = function(self) table.insert(self.queue.dolg, 1, { Mg = "welcome", Se = "x" }) end } })
	local news = { queue = { dolg = { { Mg = "a", Se = "Ivan" }, { Mg = "b", Se = "Oleg, st_dyn_news_sender_companion" } }, stalker = { { Mg = "c" } } } }
	env.net.set_muted("dolg", true)
	env.class_table.TickNews(news)
	T.eq(news.sent, 1) T.eq(#news.queue.stalker, 1)
	env.class_table.CheckFactionChange(news)
	T.eq(#news.queue.dolg, 1)
end)

-- The game's own SpamRandom sends the lines of opt.lines one after another
local function chatter(opt)
	local file = assert(io.open(os.getenv("LUA_TEST_SRC") .. "/../../00 Core/gamedata/configs/text/" .. (opt.lang or "eng") .. "/ui_st_pdax_networks.xml", "rb"))
	opt.text = {}
	for id, text in file:read("*a"):gmatch('<string id="(st_pdax_chatter_[^"]+)">%s*<text>(.-)</text>') do opt.text[id] = text end
	file:close()
	local got, asked = {}, 0
	opt.class = {
		PushToChannel = function(_, _, message) got[#got + 1] = message.Mg end,
		SpamRandom = function(self)
			asked = asked + 1
			self:PushToChannel("general", { Mg = opt.lines[(asked - 1) % #opt.lines + 1] })
			return true
		end,
	}
	local env = setup(opt)
	if opt.mute then env.net.set_muted(opt.mute, true) end
	local manager = setmetatable({}, { __index = env.class_table })
	T.eq(manager:SpamRandom(), true)
	manager:PushToChannel("general", { Mg = opt.lines[1] })	-- anything else on the public channel is left alone
	T.eq(table.remove(got), opt.lines[1])
	return got[1], asked, #got
end

local function line(name) return "%c[255,160,160,190]" .. name .. "\\n%c[255,220,220,220]Text, Sultan" end

T.test("public chatter signed by a faction's character follows the faction, another line comes instead", function()
	local sultan, anonymous = line("Sultan"), line(" Anonymous")
	local function first(opt)
		opt.lines = { opt.line or sultan, anonymous }
		local text, _, count = chatter(opt)
		T.eq(count, 1)
		return text
	end
	T.eq(first({ on = true, sees = {} }), anonymous)
	T.eq(first({ on = true, sees = { bandit = true } }), sultan)
	T.eq(first({ on = true, own = "bandit", sees = {} }), sultan)
	T.eq(first({ on = true, sees = { bandit = true }, mute = "bandit" }), anonymous)
	T.eq(first({ on = false, sees = {} }), sultan)
	T.eq(first({ on = false, sees = {}, mute = "bandit" }), anonymous)
	T.eq(first({ on = true, sees = {}, line = line("Petrenko") }), line("Petrenko"))		-- neutral
	T.eq(first({ on = true, sees = {}, line = line("Captain Quarterblad") }), anonymous)
	T.eq(first({ on = true, sees = {}, line = line("Joker") .. "\n" .. sultan }), anonymous)	-- second speaker
	T.eq(first({ on = true, sees = {}, lang = "rus", line = line("\209\243\235\242\224\237") }), anonymous)
end)

T.test("only refused lines left: nothing is sent, the search ends", function()
	local text, asked = chatter({ on = true, sees = {}, lines = { line("Sultan") } })
	T.eq(text, nil)
	T.eq(asked, 20)
end)

return T.run()
