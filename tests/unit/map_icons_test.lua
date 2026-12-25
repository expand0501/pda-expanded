-- Pictures of the "Important objects" markers (part 64)
local T = require("harness")

local PART = "../../64 Map Icons/gamedata/"

local function load()
	local callback
	local env = T.load_script(PART .. "scripts/modxml_zzz_pdax_map_icons", {
		RegisterScriptCallback = function(_, f) callback = f end,
	})
	env.on_xml_read()
	return callback
end

-- runs the callback on a file where the spots in `missing` don't exist; returns query -> new texture
local function read(callback, file, missing)
	local set, n = {}, 0
	callback(file, {
		query = function(_, q) return missing and q:find(missing, 1, true) and {} or { { q = q } } end,
		setText = function(_, el, text) set[el.q] = text; n = n + 1 end,
	})
	return set, n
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
	T.eq(set["ui_pda2_scout_location_spot > texture"], "ui_pdax_map_guide")
	T.eq(set["ui_pda2_quest_npc_location_mini_spot > texture"], "ui_pdax_map_person_small")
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

T.test("a marker the file doesn't have is skipped", function()
	T.eq(select(2, read(load(), [[ui\map_spots.xml]], "ui_pda2_barman_")), 16)
end)

return T.run()
