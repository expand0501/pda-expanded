local T = require("harness")

-- 3.0.6: MCM switches of the parts that stay installed, and what they do without the mod they need

local function portraits(opts)
	local callbacks, exists_calls = {}, 0
	local rows = { models = { { "actors/a/1", "ui_dux_face" } }, fallback = { { "ui_inGame3_ico_dolg", "ui_face_1, ui_face_2" } } }
	T.load_script("../../08 NPC portraits fix/gamedata/scripts/dux_npc_portraits", {
		printf = function() end,
		hpio_mcm = { get = function(key) T.eq(key, "npc_portraits") return opts.on end },
		getFS = function() return { exist = function(_, root, path)
			exists_calls = exists_calls + 1
			T.eq(root, "$game_config$")
			T.eq(path, "ui\\textures_descr\\ui_actor_d_portraits.xml")
			return opts.kit and {} or nil
		end } end,
		ini_file = function() return {
			section_exist = function(_, s) return rows[s] ~= nil end,
			line_count = function(_, s) return #rows[s] end,
			r_line = function(_, s, i) return true, rows[s][i + 1][1], rows[s][i + 1][2] end,
		} end,
		RegisterScriptCallback = function(name, f) callbacks[name] = f end,
	}).on_game_start()
	return function(icon, visual)
		local data = { icon = icon, visual = visual }
		callbacks.on_specific_character_init("npc", data)
		return data.icon
	end, function() return exists_calls end
end

T.test("portraits: emblems get a face with Dux's kit, other icons stay", function()
	local icon, calls = portraits({ on = true, kit = true })
	T.eq(icon("ui_inGame2_face", "actors\\a\\1"), "ui_inGame2_face")
	T.eq(calls(), 0)
	T.eq(icon("ui_inGame3_ico_dolg", "actors\\A\\1"), "ui_dux_face")
	T.eq(icon("ui_inGame3_ico_dolg", "actors\\b\\2"):match("^ui_face_%d$") ~= nil, true)
	T.eq(calls(), 1)
end)

T.test("portraits: nothing changes without the kit or with the switch off", function()
	T.eq(portraits({ on = true })("ui_inGame3_ico_dolg", "actors\\a\\1"), "ui_inGame3_ico_dolg")
	T.eq(portraits({ on = false, kit = true })("ui_inGame3_ico_dolg", "actors\\a\\1"), "ui_inGame3_ico_dolg")
end)

local function relations(class_table)
	local on, stock = { value = true }, { calls = 0 }
	local tab = { pda_relations_tab = class_table, get_ui = function(...) stock.calls = stock.calls + 1 return "stock", ... end }
	local env = {
		printf = function() end,
		hpio_mcm = { get = function(key) T.eq(key, "relations_tab") return on.value end },
		ui_pda_relations_tab = tab,
		RegisterScriptCallback = function() end,
		super = function() end,
	}
	env.class = function(name)
		env[name] = setmetatable({}, { __call = function() return { Reset = function() end } end })
		return function() end
	end
	T.load_script("../../35 PDA Relations Redesign/gamedata/scripts/zzz_xpr_pda_relations", env).on_game_start()
	return tab, on, stock
end

T.test("relations: the switch picks our tab or the one below, at every opening", function()
	local tab, on, stock = relations({ autoupdate = function() end })
	T.eq(type(tab.get_ui()), "table")
	T.eq(stock.calls, 0)
	on.value = false
	T.eq(tab.get_ui(), "stock")
	on.value = true
	T.eq(type(tab.get_ui()), "table")
end)

T.test("relations: a tab without autoupdate is left alone", function()
	local tab = relations({})
	T.eq(tab.get_ui(), "stock")
end)

T.test("notes: the main switch turns off the app and the Encyclopedia category too", function()
	local store = {}
	local mcm = T.load_script("../../40 PDA Notes/gamedata/scripts/expand_pda_notes_mcm", {
		DIK_keys = { DIK_HOME = 199 }, ui_mcm = { get = function(path) return store[path] end } })
	T.eq(mcm.get("encyclopedia"), true)
	T.eq(mcm.get("mac_app"), true)
	store["pdax/expand_pda_notes/enabled"] = false
	T.eq(mcm.get("enabled"), false)
	T.eq(mcm.get("encyclopedia"), false)
	T.eq(mcm.get("mac_app"), false)
	T.eq(mcm.get("opacity"), 85)
end)

return T.run()
