-- HUD PDA messages: list room, scroll bar, font size, with the engine's own DXML parser and the game's files (reference\)
local T = require("harness")
local ROOT = os.getenv("LUA_TEST_SRC") .. "/../../../../../"
local DXML = "../../../../../reference/repos/xray-monolith-baseline/gamedata/scripts/"

local function explode(str, sep, plain)
	local out, from = {}, 1
	while true do
		local a, b = str:find(sep, from, plain)
		out[#out + 1] = str:sub(from, (a or 0) - 1):match("^%s*(.-)%s*$")
		if not a then return out end
		from = b + 1
	end
end

local handler
local shared = {
	printf = function() end,
	printf_me = function() end,
	is_empty = function(t) return not t or next(t) == nil end,
	str_explode = explode,
	str_explode_lim = function(str, sep, n)
		local a, b = str:find(sep)
		return a and { str:sub(1, a - 1), str:sub(b + 1) } or { str }
	end,
	try = function(f, ...) return f(...) end,
	trim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end,
	one_space = function(s) return (s:gsub("%s+", " ")) end,
	dup_table = function(t) local r = {} for k, v in pairs(t) do r[k] = v end return r end,
	RegisterScriptCallback = function(_, f) handler = f end,
	SendScriptCallback = function(_, ...) handler(...) end,
	k2t_table = function(t) local r = {} for k in pairs(t) do r[#r + 1] = k end return r end,
	getFS = function()
		return { file_list_open_ex = function() return { Size = function() return 0 end } end }
	end,
	FS = { FS_ListFiles = 1, FS_RootOnly = 2 },
	bit_or = function(a, b) return a + b end,
}
shared.slaxml = T.load_script(DXML .. "slaxml", shared)
local shift, ui_rework, above, nearby_only = 0, false, false, false
shared.hpio_mcm = { get = function(key) 
	if key == "message_header_above" then return above end
	if key == "senders_nearby_only" then return nearby_only end
	if key == "message_header_brightness" then return 100 end
	return key == "message_font_size" and shift or 1
end }
shared.device = function() return { width = 1920, height = 1080 } end
shared.vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end
local received
shared.RegisterScriptCallback = function(name, f)
	if name == "on_xml_read" then handler = f else received = f end
end
shared.GetARGB = function(_, r, g, b) return r .. "," .. g .. "," .. b end
shared.IsStalker = function(obj) return obj.stalker end
shared.db = { OnlineStalkers = {}, storage = {} }
local squad_people, squad_searches = {}, 0
shared.pdax_ude_perf = { each_squad_member = function(visit)
	squad_searches = squad_searches + 1
	for _, obj in ipairs(squad_people) do visit(obj) end
end }
shared.get_object_community = function(obj) return obj.community end
shared.get_object_squad = function(obj) return obj.squad and { section_name = function() return obj.squad end } end
shared.ini_sys = { r_string_ex = function(_, section) return section == "doctor_squad" and "ecolog" or nil end }
local frame, talking, history = 0, false, {}
shared.db.actor = { is_talking = function() return talking end }
shared.game = { update_pda_news_from_uiwindow = function(message) history[#history + 1] = message.caption.text end,
get_game_time = function()
	local at = frame * 60	-- seconds; the engine's clock runs on inside a frame
	return { at = at, diffSec = function(s, other) return s.at - other.at end,
		dateToString = function() return "day" end, timeToString = function() return tostring(at) end }
end, translate_string = function(id)
	return ({ st_dyn_news_comm_ecolog_6 = "Ecologist", st_dyn_news_comm_zombied_6 = "Zombie",
		st_dyn_news_comm_trader_6 = "Trader",
		st_faction_ecolog = "Scientists", st_dyn_news_sender_companion = "Companion", garik_name = "Garik" })[id] or id
end }
shared.dynamic_news_helper = {
	GetPointDescription = function(obj) return obj.place end,
	GetCommunityDescription = function() return "Ecologist" end,
}
local made
local clock, broken, log = 0, false, {}
shared.time_global = function() return clock end
shared.printf = function(fmt) log[#log + 1] = fmt end
shared.CScriptXmlInit = function()
	local function init(_, id)
		local w = shared.new_widget(0, 0, 1, 1)
		w.id = id
		made[#made + 1] = w
		return w
	end
	return { ParseFile = function() end, InitStatic = init, InitTextWnd = init }
end
local encrypted = {}	-- communities whose location the PDA doesn't show
shared.pdax_networks = { shows_place = function(community) return not encrypted[community] end }
shared.pdax_news_header = T.load_script("../../07 Larger message portraits/gamedata/scripts/pdax_news_header", shared)
shared.pdax_news_header.on_game_start()
local part = T.load_script("../../07 Larger message portraits/gamedata/scripts/modxml_zzz_pdamps_portrait", shared)
part.on_xml_read()
part.on_game_start()
local dxml = T.load_script(DXML .. "dxml_core", shared)

local function patched(file)
	local f = assert(io.open(ROOT .. "reference/anomaly-1.5.3/configs/ui/" .. file, "rb"))
	local text = f:read("*a")
	f:close()
	if ui_rework then text = text:gsub("letterica16", "arial_14") end
	return dxml.COnXmlRead("ui\\" .. file, text)
end

local function attr(text, name, key)
	local tag = assert(text:match("<" .. name .. "%s[^>]*>"), name)
	return tag:match("%s" .. key .. '="([^"]*)"')
end

local function font(text, name)
	return text:match("<" .. name .. '%s.-<text[^>]-font="([^"]+)"')
end

T.test("the list reaches the top of the screen, its bottom stays, no visible scroll bar", function()
	local text = patched("messages_window.xml")
	T.eq(tonumber(attr(text, "sp_log_list", "y")), 0)
	T.eq(tonumber(attr(text, "sp_log_list", "height")), 365 + 270)
	T.eq(tonumber(attr(text, "sp_log_list", "width")), 1024 - 15)
	T.eq(attr(text, "sp_log_list", "scroll_profile"), "hidden")
	T.eq(attr(text, "sp_log_list", "inverse_dir"), "1")
	T.eq(tonumber(attr(text, "chat_log_list", "y")), 220)
end)

T.test("the font moves along the ladder from the layout's own font", function()
	for _, case in ipairs({ { false, 0, "letterica16" }, { false, -1, "arial_14" }, { false, 1, "graffiti19" },
		{ false, 4, "graffiti32" }, { true, 0, "arial_14" }, { true, -1, "arial_14" }, { true, 1, "letterica16" },
		{ true, 4, "graffiti32" } }) do
		ui_rework, shift = case[1], case[2]
		local text = patched("maingame_pda_msg_16.xml")
		for _, name in ipairs({ "time_static", "caption_static", "msg_static" }) do
			T.eq(font(text, name), case[3], name .. " " .. shift)
		end
	end
	ui_rework = false
end)

T.test("a bigger font widens the text, never past the screen, a smaller one leaves it", function()
	local w = {}
	for s = -1, 4 do
		shift = s
		local text = patched("maingame_pda_msg_16.xml")
		w[s] = tonumber(attr(text, "msg_static", "width"))
		T.ok(15 + tonumber(attr(text, "msg_static", "x")) + w[s] <= 1024)
	end
	T.eq(w[-1], 454)
	T.eq(w[0], 454)
	T.ok(w[1] > w[0] and w[2] > w[1])
end)

local function widget(x, y, w, h)
	return {
		x = x, y = y, w = w, h = h,
		GetWndPos = function(s) return { x = s.x, y = s.y } end,
		SetWndPos = function(s, p) s.x, s.y = p.x, p.y end,
		SetWndSize = function(s, p) s.w, s.h = p.x, p.y end,
		GetWidth = function(s) return s.w end,
		GetHeight = function(s) return s.h end,
		AdjustHeightToText = function(s) s.h = 27 end,
		GetText = function(s) return s.text or "" end,
		SetText = function(s, text) s.text = text end,
		SetTextColor = function(s, c) s.color = c end,
		GetFont = function() return "font" end,
		SetFont = function(s, f) s.font = f end,
		SetEllipsis = function() end,
		InitTexture = function(s, id) assert(not broken, "broken") s.texture = id end,
		SetStretchTexture = function() end,
		Show = function(s, on) s.hidden = not on end,
	}
end
shared.new_widget = widget

local function send(caption, icon_h)
	made, frame = {}, frame + 1
	local w = { message = widget(0, 0, 994, 83), time = widget(46, 0, 25, 14), caption = widget(75, 0, 408, 14),
		msg = widget(46, 20, 500, 60) }
	w.caption.text = caption
	w.message.caption = w.caption
	received(w.message, w.time, w.caption, w.msg, widget(0, 0, 41, icon_h or 29))
	return w
end

local function near(a, b) T.ok(math.abs(a - b) < 0.01, tostring(a) .. " ~= " .. tostring(b)) end

local ROW2 = 27 * 1.4

-- An NPC near the player whose faction text the news asks for
local asked = {}
shared.level = { object_by_id = function(id) return asked[id] end }
local function ask(npc)
	npc.id, npc.stalker, npc.alive = #asked + 1, true, function() return true end
	asked[npc.id] = npc
	return shared.dynamic_news_helper.GetCommunityDescription(npc, 6)
end

T.test("sender: time and location, then patch, name and faction; the caption keeps its text", function()
	shift = 0
	T.eq(ask({ community = "ecolog", place = "in Cordon,", character_name = function() return "Dr. Who, Jr" end }), "Ecologist")
	local w = send("Dr. Who, Jr, Ecologist")
	T.eq(#made, 3)
	local place, patch, name = made[1], made[2], made[3]
	T.eq(place.text, "In Cordon")
	T.eq(place.x, 75)
	T.eq(place.y, 0)
	T.eq(place.color, "255,232,219")
	T.eq(patch.texture, "ui_mm_faction_ecolog")
	T.eq(patch.x, 46)
	T.eq(patch.y, 28)
	near(patch.w * 1920 / 1024, patch.h * 1080 / 768)
	T.eq(name.text, "Dr. Who, Jr, Ecologist")
	near(name.x, 46 + patch.w + 4)
	T.eq(w.caption.hidden, true)
	T.eq(w.caption.text, "Dr. Who, Jr, Ecologist")
	near(w.msg.y, 28 + ROW2 + 3)
	near(w.message.h, w.msg.y + 60 + 3)
end)

T.test("sender: unknown location, faction without a patch, header above", function()
	above = true
	local w = send("Vasya, Zombie", 100)
	above = false
	T.eq(#made, 1)
	T.eq(made[1].text, "Vasya, Zombie")
	T.eq(made[1].x, 46)
	near(w.time.y, (100 - 55) / 2)
	near(made[1].y, w.time.y + 28)
	T.eq(w.msg.y, 103)
end)

T.test("sender_place: the first row's location for other mods, nil without sender or location", function()
	clock = 0
	shared.dynamic_news_helper.GetPointDescription({ stalker = true, place = "near the mill",
		character_name = function() return "Place Probe" end })
	local place = shared.pdax_news_header.sender_place
	assert(place("Place Probe, Ecologist") == "Near the mill")
	assert(place("Nobody Known, Ecologist") == nil and place("Place Probe") == nil and place(nil) == nil)
	clock = 5 * 60 * 1000 + 1
	assert(place("Place Probe, Ecologist") == nil)
	clock = 0
end)

T.test("a faction the PDA can't show: the position is encrypted, also for other mods; unknown stays unknown", function()
	encrypted = { ecolog = true }
	local place = shared.pdax_news_header.sender_place
	ask({ community = "ecolog", place = "in Bar", character_name = function() return "Hidden One" end })
	send("Hidden One, Ecologist")
	T.eq(made[1].text, "st_pdax_net_encrypted")
	T.eq(place("Hidden One, Ecologist"), "st_pdax_net_encrypted")
	T.eq(place("Nobody Known, Ecologist"), nil)
	-- a trader counts as their squad's faction
	local doc = { community = "trader", squad = "doctor_squad", place = "in Bar", character_name = function() return "Doc" end }
	ask(doc)
	T.eq(place("Doc, Trader"), "st_pdax_net_encrypted")
	encrypted = {}
	doc.alive = function() return false end
	T.eq(place("Hidden One, Ecologist"), "In Bar")
end)

T.test("a trader gets the patch of their squad's faction, none when it is unknown", function()
	for _, case in ipairs({ { "doctor_squad", "ui_mm_faction_ecolog" }, { "other_squad" }, {} }) do
		local name = "Doc " .. tostring(case[1])
		ask({ community = "trader", squad = case[1], place = "in Bar", character_name = function() return name end })
		send(name .. ", Trader")
		T.eq(#made, case[2] and 3 or 2)
		T.eq(made[2].texture, case[2])
		T.eq(made[#made].text, name .. ", Trader")
	end
end)

shared.alife_object = function(id)
	for _, obj in ipairs(squad_people) do if obj.id == id then return obj end end
end

local last_id = 100
local function person(name, community, place, dead)
	last_id = last_id + 1
	return { id = last_id, stalker = true, community = community, place = place, character_name = function() return name end,
		alive = function() return not dead end }
end

local function world(online, squads)
	shared.db.OnlineStalkers, shared.db.storage, squad_people, squad_searches = {}, {}, squads or {}, 0
	for i, obj in ipairs(online) do
		shared.db.OnlineStalkers[i], shared.db.storage[i] = i, { object = obj }
	end
end

T.test("a name alone: faction, patch and location of the online NPC; met again in the squads they stay one person", function()
	local miroha = person("Miroha Dulin", "ecolog", "in Cordon,")
	world({ person("Other Guy", "zombied", "in Bar"), miroha }, { miroha })
	local w = send("Miroha Dulin")
	T.eq(made[1].text, "In Cordon")
	T.eq(made[2].texture, "ui_mm_faction_ecolog")
	T.eq(made[3].text, "Miroha Dulin, Ecologist")
	T.eq(w.caption.text, "Miroha Dulin, Ecologist")
	T.eq(w.caption.hidden, true)
	T.eq(shared.pdax_news_header.sender_place(w.caption.text), "In Cordon")
	send("Miroha Dulin")
	T.eq(squad_searches, 2, "once for the name, once for the name with its faction")
end)

T.test("a name alone, one near and one far away: no location, with different factions no change", function()
	world({ person("Pair One", "ecolog", "in Cordon") }, { person("Pair One", "ecolog", "in Bar") })
	send("Pair One")
	T.eq(made[2].text, "Pair One, Ecologist")
	world({ person("Pair Two", "ecolog", "in Cordon") }, { person("Pair Two", "zombied", "in Bar") })
	send("Pair Two")
	T.eq(#made, 0)
end)

T.test("a distant sender comes from the squads, also with a string id as name, not with the switch on", function()
	world({}, { { alive = function() return true end }, person("garik_name", "ecolog", "in Yantar") })
	nearby_only = true
	send("Garik")
	T.eq(#made, 0)
	T.eq(squad_searches, 0)
	nearby_only = false
	send("Garik")
	T.eq(made[1].text, "In Yantar")
	T.eq(made[3].text, "Garik, Ecologist")
	squad_people[2].place = "in Bar"
	send("Garik")
	T.eq(made[1].text, "In Bar")
	T.eq(squad_searches, 1)
end)

T.test("message history: name, faction and location; the caption on the screen stays as it was", function()
	world({ person("Miroha Dulin", "ecolog", "in Cordon,") })
	history = {}
	local w = send("Miroha Dulin")
	T.eq(history[1], "Miroha Dulin, Ecologist - In Cordon")
	T.eq(w.caption.text, "Miroha Dulin, Ecologist")
	encrypted = { ecolog = true }
	send("Miroha Dulin")
	T.eq(history[2], "Miroha Dulin, Ecologist - st_pdax_net_encrypted")
	encrypted = {}
	send("New task")
	T.eq(#history, 2, "no sender, no change")
	send("Nobody Known, Ecologist")
	T.eq(history[3], "Nobody Known, Ecologist")
end)

T.test("message history: an entry that shares its time with another one is left alone", function()
	world({ person("Miroha Dulin", "ecolog", "in Cordon,") })
	history = {}
	send("New task")
	frame = frame - 1 + 0.0001	-- the next one comes in the same frame, milliseconds later
	send("Miroha Dulin")
	T.eq(#history, 0)
	talking = true
	send("Miroha Dulin")
	T.eq(#history, 0)
	talking = false
	send("Miroha Dulin")
	T.eq(#history, 1)
end)

T.test("nobody has the name, or only a dead NPC: one row, the squads are searched once", function()
	world({}, { person("Dead Man", "ecolog", "in Bar", true) })
	for _, caption in ipairs({ "Task done", "Dead Man" }) do
		squad_searches = 0
		send(caption)
		local w = send(caption)
		T.eq(#made, 0)
		T.eq(w.caption.text, caption)
		T.eq(squad_searches, 1)
	end
end)

T.test("two people of one name: no location; with different factions one row", function()
	world({ person("Twin One", "ecolog", "in Bar"), person("Twin One", "ecolog", "in Yantar"),
		person("Twin Two", "ecolog", "in Bar"), person("Twin Two", "zombied", "in Yantar") })
	send("Twin One")
	T.eq(#made, 2)
	T.eq(made[2].text, "Twin One, Ecologist")
	send("Twin Two")
	T.eq(#made, 0)
	send("Twin Two, Zombie")
	T.eq(made[1].text, "In Yantar")
	world({}, { person("Twin Three", "ecolog", "in Bar"), person("Twin Three", "zombied", "in Yantar"),
		person("Twin Four", "ecolog", "in Bar"), person("Twin Four", "ecolog", "in Yantar") })
	for _ = 1, 2 do
		send("Twin Three")
		T.eq(#made, 0)
	end
	T.eq(squad_searches, 1)
	for _ = 1, 2 do
		send("Twin Four")
		T.eq(#made, 2)
	end
	T.eq(squad_searches, 2)
	send("Twin Three, Zombie")
	T.eq(made[1].text, "In Yantar")
end)

T.test("UDE: conversations with the faction's other name, companions keep their word", function()
	world({ person("Talker", "ecolog", "in Bar"), person("Buddy", "ecolog", "near the mill") })
	send("Talker, Scientists")
	T.eq(made[1].text, "In Bar")
	T.eq(made[2].texture, "ui_mm_faction_ecolog")
	T.eq(made[3].text, "Talker, Scientists")
	local w = send("Buddy, Companion")
	T.eq(made[1].text, "Near the mill")
	T.eq(made[2].texture, "ui_mm_faction_ecolog")
	T.eq(made[3].text, "Buddy, Companion")
	T.eq(shared.pdax_news_header.sender_place(w.caption.text), "Near the mill")
	send("Stranger, Companion")
	T.eq(#made, 0)
	world({})
end)

T.test("no sender: one row as before, only brighter", function()
	for _, caption in ipairs({ "New task", "Obituary, page 2", "" }) do
		local w = send(caption)
		T.eq(#made, 0)
		T.eq(w.caption.hidden, nil)
		T.eq(w.caption.color, "255,232,219")
		T.eq(w.msg.y, 20)
	end
end)

T.test("locations: Russian first letter, missing texts, monsters", function()
	local function place_of(place, stalker)
		shared.dynamic_news_helper.GetPointDescription({ stalker = stalker, place = place, character_name = function() return "Petr" end })
		send("Petr, Zombie")
		return made[2] and made[1].text
	end
	T.eq(place_of("\237\224 \202", true), "\205\224 \202")
	T.eq(place_of("st_dyn_news_nil", true), nil)
	T.eq(place_of("in Bar", false), nil)
end)

T.test("a location older than five minutes is unknown", function()
	local npc = { stalker = true, place = "in Bar", character_name = function() return "Old" end }
	shared.dynamic_news_helper.GetPointDescription(npc)
	clock = 5 * 60 * 1000
	send("Old, Zombie")
	T.eq(made[1].text, "In Bar")
	clock = clock + 1
	send("Old, Zombie")
	T.eq(#made, 1)
	T.eq(made[1].text, "Old, Zombie")
end)

T.test("an error while the rows are built: the game's one row, one log line", function()
	shared.dynamic_news_helper.GetPointDescription({ stalker = true, place = "in Bar", character_name = function() return "Eve" end })
	broken, log = true, {}
	for _ = 1, 2 do
		local w = send("Eve, Ecologist")
		T.eq(#made, 2)
		for _, wnd in ipairs(made) do T.eq(wnd.hidden, true) end
		T.eq(w.caption.hidden, false)
		T.eq(w.msg.y, 20)
	end
	broken = false
	T.eq(#log, 1)
end)

T.test("a caption taller than its row pushes the text down and the message grows", function()
	for _, s in ipairs({ 0, 3 }) do
		shift = s
		local message, caption, msg = widget(0, 0, 994, 83), widget(75, 0, 408, 14), widget(46, 20, 700, 60)
		received(message, widget(46, 0, 25, 14), caption, msg, widget(0, 0, 41, 29))
		T.eq(msg.y, s == 0 and 20 or 30)
		T.eq(message.h, s == 0 and 83 or 93)
	end
end)

T.test("header above: the text starts at the portrait's edge, its right edge stays", function()
	shift = 0
	local before = patched("maingame_pda_msg_16.xml")
	above = true
	local text = patched("maingame_pda_msg_16.xml")
	above = false
	local function right(t) return tonumber(attr(t, "msg_static", "x")) + tonumber(attr(t, "msg_static", "width")) end
	T.eq(tonumber(attr(text, "msg_static", "x")), 0)
	T.ok(math.abs(right(text) - right(before)) < 0.01)
	T.eq(attr(text, "caption_static", "x"), attr(before, "caption_static", "x"))
	T.eq(attr(text, "icon_static", "width"), attr(before, "icon_static", "width"))
end)

T.test("header above: the header is centred on a tall portrait, the text is below the taller one", function()
	above = true
	for _, case in ipairs({ { 47, 10, 50 }, { 15, 0, 30 } }) do	-- portrait height, header y, text y (header is 27 high)
		local message, time, caption = widget(0, 0, 994, 83), widget(46, 0, 25, 14), widget(75, 0, 408, 14)
		local msg = widget(0, 20, 500, 60)
		received(message, time, caption, msg, widget(0, 0, 41, case[1]))
		T.eq(time.y, case[2])
		T.eq(caption.y, case[2])
		T.eq(caption.x, 75)
		T.eq(msg.y, case[3])
		T.eq(message.h, case[3] + 60 + 3)
	end
	above = false
end)

return T.run()
