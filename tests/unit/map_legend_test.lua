-- The symbols list of the PDA map with the real XML library: vanilla and AlphaLion's file (part 64)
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
	clamp = function(v, lo, hi) return math.max(lo, math.min(hi, v)) end,
	bit_or = function(a, b) return a + b end,
}
shared.slaxml = T.load_script(DXML .. "slaxml", shared)
T.load_script("../../64 Map Icons/gamedata/scripts/modxml_zzz_pdax_map_icons", shared).on_xml_read()
local dxml = T.load_script(DXML .. "dxml_core", shared)


local FILES = { "reference/anomaly-1.5.3/configs/ui/pda_tasks_16.xml",
	"reference/repos/gamma-main/G.A.M.M.A/modpack_addons/AlphaLion's Reworked Stash Quest and Map Markers/gamedata/configs/ui/pda_tasks_16.xml" }
local style = "coloured"
shared.hpio_mcm = { get = function(key) return key == "map_icons_style" and style or 100 end }

local function legend(path, name)
	local f = assert(io.open(ROOT .. path, "rb"))
	local text = f:read("*a")
	f:close()
	text = (dxml.COnXmlRead(name or [[ui\pda_tasks_16.xml]], text) or text):match("<legend_list.-</legend_list>")
	local rows, order = {}, {}
	for item in text:gsub("<!%-%-.-%-%->", ""):gmatch("<item.-</item>") do
		local attrs, picture = item:match("<texture([^>]*)>%s*([^<%s]+)")
		local label = item:match("<text [^>]*>%s*([^<]-)%s*</text>")
		rows[label] = { picture = picture, attrs = attrs }
		order[#order + 1] = label
	end
	return rows, order
end

T.test("every row of our icons shows the picture of the chosen style, untinted; other rows stay", function()
	for _, path in ipairs(FILES) do
		for id, suffix in pairs({ coloured = "_round", square = "", white = "_white" }) do
			style = "game"
			local before, count = legend(path)
			style = id
			local rows, order = legend(path)
			local ours = { st_ui_pda_legend_trader = "trader", st_ui_pda_legend_barman = "barman", st_ui_pda_legend_mechanic = "mechanic",
				st_ui_pda_legend_medic = "medic", st_ui_pda_legend_scout = "guide", st_ui_pda_legend_special = "special",
				st_ui_pda_actor_box = "box", st_pdax_legend_quest_npc = "person", st_ui_pda_sleep_place = "bed" }
			for label, icon in pairs(ours) do
				T.eq(rows[label].picture, "ui_pdax_map_" .. icon .. suffix)
				T.eq(rows[label].attrs:find("color"), nil)
			end
			for label, row in pairs(before) do
				if not ours[label] then T.eq(rows[label].picture, row.picture) end
			end
			T.eq(#order, #count + 2)
			for i, label in ipairs(order) do
				if label == "st_ui_pda_legend_medic" then
					T.eq(order[i + 1], "st_pdax_legend_quest_npc")
					T.eq(order[i + 2], "st_ui_pda_sleep_place")
				end
			end
		end
	end
end)

T.test("Fatal Error's copies of the file are changed too", function()
	style = "coloured"
	T.eq(legend(FILES[1], [[ui\pda_tasks_zero_16.xml]]).st_ui_pda_legend_trader.picture, "ui_pdax_map_trader_round")
end)

return T.run()
