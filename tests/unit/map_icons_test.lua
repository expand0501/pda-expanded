-- Pictures of the "Important objects" markers (part 64)
local T = require("harness")

local PART = "../../64 Map Icons/gamedata/"

local function load(style, compass_style, size)
	local callback
	local env = T.load_script(PART .. "scripts/modxml_zzz_pdax_map_icons", {
		RegisterScriptCallback = function(_, f) callback = f end,
		hpio_mcm = { get = function(key)
			return ({ map_icons_style = style or "coloured", compass_icons_style = compass_style or style or "coloured",
				map_icons_size = size or 100 })[key]
		end },
	})
	env.on_xml_read()
	return callback
end

-- runs the callback on a file where the spots in `missing` don't exist; returns query -> new texture
local function read(callback, file, missing)
	local set, n, sizes = {}, 0, {}
	callback(file, {
		query = function(_, q) return missing and q:find(missing, 1, true) and {} or { { q = q } } end,
		setText = function(_, el, text) set[el.q] = text; n = n + 1 end,
		getElementAttr = function() return { width = "20", height = "10" } end,
		setElementAttr = function(_, el, a) sizes[el.q] = a.width .. "x" .. a.height end,
	})
	return set, n, sizes
end

local function ids()
	local f = assert(io.open(os.getenv("LUA_TEST_SRC") .. "/" .. PART .. "configs/ui/textures_descr/ui_pdax_map_icons.xml"))
	local found = {}
	for id in f:read("*a"):gmatch('id="([^"]+)"') do found[id] = true end
	f:close()
	return found
end

T.test("nine markers get a map and a minimap picture that the texture description has", function()
	local set, n = read(load(), [[ui\map_spots_16.xml]])
	T.eq(n, 18)
	T.eq(set["ui_pda2_scout_location_spot > texture"], "ui_pdax_map_guide_round")
	T.eq(set["ui_pda2_quest_npc_location_mini_spot > texture"], "ui_pdax_map_person_round_small")
	local known = ids()
	for _, texture in pairs(set) do T.eq(known[texture], true) end
end)

T.test("every screen format of the file, no other file", function()
	local callback = load()
	for _, file in ipairs({ [[ui\map_spots.xml]], [[ui\map_spots_16.xml]], [[ui\map_spots_21.xml]] }) do
		T.eq(select(2, read(callback, file)), 18)
	end
	T.eq(select(2, read(callback, [[ui\map_spots_paw.xml]])), 0)
	T.eq(select(2, read(callback, [[ui\pda_16.xml]])), 0)
end)

T.test("symbols without a frame: the shadow of the map on the map, the slight one on a compass", function()
	local known = ids()
	for _, style in ipairs({ "plain", "pale", "white" }) do
		local set, n = read(load(style), [[ui\map_spots_16.xml]])
		T.eq(n, 18)
		T.eq(set["ui_pda2_scout_location_spot > texture"], "ui_pdax_map_guide_" .. style)
		T.eq(set["ui_pda2_scout_location_mini_spot > texture"], "ui_pdax_map_guide_" .. style .. "_small")
		for _, texture in pairs(set) do T.eq(known[texture], true) end
		local el = { t = "ui_inGame2_PDA_icon_Stalker_Trader" }
		load("game", style)([[ui\ui_dogma_gui_compass_markers_16.xml]], {
			query = function() return { el } end,
			getText = function() return el.t end,
			setText = function(_, _, text) el.t = text end,
		})
		T.eq(el.t, "ui_pdax_map_trader_" .. style .. "_compass")
		T.eq(known[el.t], true)
	end
end)

T.test("the square of 3.5.1 is still there", function()
	local set = read(load("square"), [[ui\map_spots_16.xml]])
	T.eq(set["ui_pda2_scout_location_spot > texture"], "ui_pdax_map_guide")
	T.eq(set["ui_pda2_scout_location_mini_spot > texture"], "ui_pdax_map_guide_small")
end)

T.test("map and compass have a choice of their own", function()
	T.eq(select(2, read(load("game", "pale"), [[ui\map_spots_16.xml]])), 0)
	T.eq(select(2, read(load("pale", "game"), [[ui\ui_dogma_gui_compass_markers_16.xml]])), 0)
end)

T.test("the game's own in MCM: spots and compass stay as they are", function()
	T.eq(select(2, read(load("game"), [[ui\map_spots_16.xml]])), 0)
	T.eq(select(2, read(load("game"), [[ui\ui_dogma_gui_compass_markers_16.xml]])), 0)
end)

T.test("a marker the file doesn't have is skipped", function()
	T.eq(select(2, read(load(), [[ui\map_spots.xml]], "ui_pda2_barman_")), 16)
end)

T.test("a compass with its own list gets our small pictures, other pictures stay", function()
	local els = { { t = "ui_inGame2_PDA_icon_Stalker_Trader" }, { t = " ui_inGame2_PDA_icon_Stalker_machanik\r\n" },
		{ t = "ui_inGame2_PDA_icon_Stalker_Special_small" }, { t = "ui_inGame2_PDA_icon_Place_to_rest" }, { t = "ui_mm_faction_stalker" }, {} }
	local xml = {
		query = function(_, q) T.eq(q, "texture"); return els end,
		getText = function(_, el) return el.t end,
		setText = function(_, el, text) el.t = text end,
	}
	local callback = load()
	callback([[ui\ui_dogma_gui_compass_markers_16.xml]], xml)
	T.eq(els[1].t, "ui_pdax_map_trader_round_small")
	T.eq(els[2].t, "ui_pdax_map_mechanic_round_small")
	T.eq(els[3].t, "ui_pdax_map_special_round_small")
	T.eq(els[4].t, "ui_pdax_map_bed_round_small")
	T.eq(els[5].t, "ui_mm_faction_stalker")
	local known = ids()
	for i = 1, 4 do T.eq(known[els[i].t], true) end
end)

T.test("texture descriptions of a compass are left alone", function()
	load()([[ui\textures_descr\ui_dogma_gui_compass_markers.xml]], { query = function() error("queried") end })
end)

T.test("size: the slider for all, 15% more without a frame", function()
	local function size(style, percent)
		local _, _, sizes = read(load(style, nil, percent), [[ui\map_spots_16.xml]])
		T.eq(sizes["ui_pda2_scout_location_mini_spot"], sizes["ui_pda2_scout_location_spot"])
		return sizes["ui_pda2_scout_location_spot"]
	end
	T.eq(size("coloured", 100), "20x10")
	T.eq(size("square", 100), "20x10")
	T.eq(size("plain", 100), "23x11.5")
	T.eq(size("coloured", 150), "30x15")
	T.eq(size("game", 150), nil)
end)

return T.run()
