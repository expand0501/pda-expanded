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
local shift, ui_rework, above = 0, false, false
shared.hpio_mcm = { get = function(key) 
	if key == "message_header_above" then return above end
	return key == "message_font_size" and shift or 1
end }
shared.device = function() return { width = 1920, height = 1080 } end
shared.vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end
local received
shared.RegisterScriptCallback = function(name, f)
	if name == "on_xml_read" then handler = f else received = f end
end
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
	}
end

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
