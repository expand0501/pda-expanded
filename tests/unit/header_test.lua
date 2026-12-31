-- The panel behind the tab buttons, with the engine's own DXML parser and the game's own PDA files (reference\)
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
	clamp = function(v, lo, hi) return math.max(lo, math.min(hi, v)) end,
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
local header = T.load_script("../../00 Core/gamedata/scripts/modxml_pdax_header", shared)
header.on_xml_read()
local fix = handler
shared.modxml_pdax_header, shared.pda_taskboard_mcm = header, { has_our_launcher = function() return false end, config = {} }
T.load_script("../../20 Better Taskboard/gamedata/scripts/modxml_pdax_taskboard_tab", shared).on_xml_read()
local widen = handler
T.load_script("../../00 Core/gamedata/scripts/modxml_zzz_pdax_filters", shared).on_xml_read()
local lay = handler
-- what UI Rework G.A.M.M.A. Style does to the row, between our two scripts
local function ui_rework(_, xml_obj)
	local last = xml_obj:query("filter_quest_npcs")[1]
	if last then xml_obj:setElementAttr(last, { x = 615 }) end
end
local rework = false
local function fix_all(name, xml_obj)
	shared.modxml_ui_pda_fixes = rework and {} or false
	fix(name, xml_obj)
	if rework then ui_rework(name, xml_obj) end
	lay(name, xml_obj)
end
handler = fix_all
local dxml = T.load_script(DXML .. "dxml_core", shared)

local function patched(file, as_file, change)
	local f = assert(io.open(ROOT .. "reference/anomaly-1.5.3/configs/ui/" .. file, "rb"))
	local text = f:read("*a")
	f:close()
	return dxml.COnXmlRead("ui\\" .. (as_file or file), change and change(text) or text)
end

local function node(text, name)
	local tag = assert(text:match("<" .. name .. "%s[^>]*>"), name)
	return tonumber(tag:match('%sx="([^"]+)"')), tonumber(tag:match('%sy="([^"]+)"')), tonumber(tag:match('height="([^"]+)"'))
end

T.test("a panel behind the buttons alone leaves the screen, the node stays", function()
	for file, name in pairs({ pda_tasks_16 = "background", pda_logs_16 = "background", pda_encyclopedia_16 = "frame1",
		pda_radio_16 = "frame1", pda_warfare_16 = "frame1" }) do
		local x, y = node(patched(file .. ".xml"), name)
		T.eq(x, -5000)
		T.eq(y, -5000)
	end
	local _, y = node(patched("pda_tasks_16.xml"), "line_devider")
	T.eq(y, -5000)
end)

T.test("a panel with content begins below the buttons, its lines stay where they were", function()
	local text = patched("pda_ranking_16.xml")
	local x, y, h = node(text, "background")
	T.eq(x, 28)
	T.eq(y, 87)
	T.eq(h, 152)
	local _, line_y = node(text, "auto_frameline")
	T.eq(line_y, 95 - 46)
	_, y, h = node(patched("pda_relations_16.xml"), "frame")
	T.eq(y, 87)
	T.eq(h, 444)
end)

T.test("the map begins below its filter buttons, its bottom and the navigation buttons stay", function()
	local text = patched("pda_tasks_16.xml")
	local map = text:match("<map_wnd.-</map_wnd>")
	local _, y, h = node(map, "main_wnd")
	T.eq(y, 156)
	T.eq(y + h, 149 + 555)
	_, _, h = node(map, "level_frame")
	T.eq(h, 516)
	_, _, h = node(map, "main_map_frame")
	T.eq(h, 544)
	T.eq(map:match('<main_map_frame.-<auto_frameline[^>]-height="(%d+)"'), "519")
	_, y = node(text, "btn_nav_parent")
	T.eq(156 + y, 149 + 458)
	T.ok(map:match("<main_wnd.-<texture>%s*ui_pdax_map_background%s*<"))
end)

T.test("Messages tab: the check boxes stand in line with the buttons and end before them", function()
	local text = patched("pda_logs_16.xml")
	for name, left in pairs({ filter_news = 35, filter_talk = 123 }) do
		local x, y, h = node(text, name)
		T.eq(x, left)
		T.eq(y + h / 2, 97 + 21 / 2)
		T.ok(text:match("<" .. name .. "%s.-<text[^>]*>%s*st_pdax_net_check_"), name)
	end
end)

T.test("Messages tab: more room and a line between the messages", function()
	local text = patched("pda_logs_16.xml")
	T.ok(text:match('<logs_list[^>]-vert_interval="4"'))
	local item = text:match("<logs_item.-</logs_item>")
	T.ok(item:match('<auto_static[^>]-width="724"'))
	for name, want in pairs({ date_static = 9, caption_static = 9, text_static = 24, image = 10 }) do
		local _, y = node(item, name)
		T.eq(y, want)
	end
end)

T.test("the map's filters fill the row, the last one has a round end, the ornament behind it is gone", function()
	for _, with_rework in ipairs({ false, true }) do
	rework = with_rework
	local text = patched("pda_tasks_16.xml")
	rework = false
	T.ok(not text:find("smallbuttons_rightside", 1, true))
	local at = 190
	for _, name in ipairs({ "filter_treasures", "filter_primary_objects", "filter_secondary_tasks", "filter_quest_npcs" }) do
		T.eq((node(text, name)), at)
		T.eq(text:match("<" .. name .. '%s[^>]-width="(%d+)"'), "147")
		at = at + 147
	end
	T.eq(at, 820 - 42)
	T.ok(text:match("<filter_quest_npcs.-<texture[^>]*>%s*" .. (with_rework and "ui_inGame2_pda_smallbutton" or "ui_pdax_smallbutton_end") .. "%s*<"))
	T.ok(text:match("<filter_treasures.-<texture[^>]*>%s*ui_inGame2_pda_smallbutton%s*<"))
	end
end)

T.test("with UI Rework the last buttons of Messages and Taskboard are the game's too, each state its own", function()
	for name, part in pairs({ pdax_networks = "00 Core", pda_taskboard_16 = "20 Better Taskboard" }) do
		local f = assert(io.open(ROOT .. "mods/pda-expanded/src/" .. part .. "/gamedata/configs/ui/" .. name .. ".xml", "rb"))
		local source = f:read("*a")
		f:close()
		local _, ours = source:gsub("ui_pdax_smallbutton_end", "")
		T.ok(ours > 0, name)
		for _, with_rework in ipairs({ false, true }) do
			rework = with_rework
			local text = dxml.COnXmlRead("ui\\" .. name .. ".xml", source)
			rework = false
			local _, left = text:gsub("ui_pdax_smallbutton_end", "")
			T.eq(left, with_rework and 0 or ours)
			if with_rework then
				local want = source:gsub("ui_pdax_smallbutton_end", "ui_inGame2_pda_smallbutton")
				for _, state in ipairs({ "", "_e", "_t" }) do
					local pattern = ">%s*ui_inGame2_pda_smallbutton" .. state .. "%s*<"
					local _, a = want:gsub(pattern, "")
					local _, b = text:gsub(pattern, "")
					T.eq(b, a)
				end
			end
		end
	end
end)

-- the pieces of the tab bar: name = { x, width }, in the order of the file
local function ends(text)
	local out = {}
	for x, w, name in text:gmatch('<auto_static x="([^"]+)" y="57.00" width="([^"]+)"[^>]*>%s*<texture>ui_pdax_head2_(%a+)<') do
		out[#out + 1] = { name = name, x = tonumber(x), to = tonumber(x) + tonumber(w) }
	end
	return out
end

local function check_ends(text, first, last_end, width)
	local p = ends(text)
	T.eq(#p, 5)
	T.eq(p[5].name, "slant")
	T.ok(math.abs(p[5].to - last_end) < 0.02)
	T.ok(not text:find(">%s*ui_inGame2_pda_button%s*<"))
	T.eq(p[1].x, 34)
	T.eq(p[2].x, 34)
	T.ok(math.abs(p[1].to - (first + width * 28 / 172)) < 0.02)
	T.ok(math.abs(p[2].to - (first + width * 2 / 172)) < 0.02)
	T.ok(math.abs(p[3].x - (last_end - width * 2 / 172)) < 0.02)
	T.ok(math.abs(p[4].x - (last_end - width * 28 / 172)) < 0.02)
	T.eq(p[3].to, 783)
	T.eq(p[4].to, 783)
	-- all as high as the bar: pieces of another height made the lower line jump by a pixel
	for piece in text:gmatch("<auto_static[^>]*>%s*<texture>ui_pdax_head2_") do T.ok(piece:find('height="27"', 1, true)) end
	local count = select(2, text:gsub('<auto_frameline[^>]-y="%-5000"', ""))
	T.eq(count, 2)
end

T.test("the ends of the tab bar meet the first and the last button, also after the Taskboard button was added", function()
	local text = patched("pda_16.xml")
	local _, _, x, w = text:find('<button x="([^"]+)" y="[^"]+" width="([^"]+)"[^>]-id="eptLogs"')
	check_ends(text, 142, 142 + tonumber(x) + tonumber(w), tonumber(w))
	handler = function(...) fix(...) widen(...) end
	text = patched("pda_16.xml")
	handler = fix_all
	_, _, x, w = text:find('<button[^>]-x="([^"]+)"[^>]-id="eptLogs"')
	T.ok(text:find('id="eptTaskboard"', 1, true))
	x = tonumber(text:match('<button([^>]-id="eptLogs"[^>]*)>'):match('x="([^"]+)"'))
	w = tonumber(text:match('<button([^>]-id="eptLogs"[^>]*)>'):match('width="([^"]+)"'))
	check_ends(text, 142, 142 + x + w, w)
end)

T.test("the even frame is laid over the Axim's case only, below the ends of the tab bar", function()
	local text = patched("pda_16.xml")
	T.ok(not text:find("ui_pdax_case_frame", 1, true))
	text = patched("pda_16.xml", "pda_one_16.xml", function(xml) return (xml:gsub("ui_inGame2_pda_texture", "ui_inGame1_pda_texture")) end)
	local frame, ends_at = text:find("ui_pdax_case_frame", 1, true), text:find("ui_pdax_head", 1, true)
	T.ok(frame and ends_at and frame < ends_at)
end)

T.test("the battery icon: grey outline, green to red bar, 5 units further right", function()
	local text = patched("pda_16.xml")
	T.ok(text:find('<battery_bar[^>]-x="708"'))
	T.ok(text:find(">%s*ui_pdax_battery_bar_background%s*<") and text:find(">%s*ui_pdax_battery_bar%s*<"))
	for name, rgb in pairs({ min = { 196, 18, 18 }, middle = { 205, 175, 25 }, max = { 60, 165, 50 } }) do
		local node = text:match("<" .. name .. "_color[^>]*>")
		T.ok(node:find('r="' .. rgb[1] .. '"', 1, true) and node:find('g="' .. rgb[2] .. '"', 1, true) and node:find('b="' .. rgb[3] .. '"', 1, true))
	end
end)

return T.run()
