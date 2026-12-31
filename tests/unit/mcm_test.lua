local T = require("harness")

local PARTS = {
	pda_map_tasks_mcm = "12 Task Rules", pda_taskboard_mcm = "20 Better Taskboard",
	pdax_contacts_mcm = "11 Better Contacts", atue_mcm = "13 Active Task Info", socpda_mcm = "30 Expanded PDA Statistic",
	expand_pda_notes_mcm = "40 PDA Notes", pda_notif_sounds_mcm = "50 Expanded Notification Sounds",
	catsy_paw_mcm = "65 Waypoint and Map Pins", pda_screen_shader_mcm = "61 PDA Screen Shader", pdax_map_labels_mcm = "62 Map Labels", mac_mcm = "80 FE PDA App Access",
}

local function setup(store, foreign)
	local config = { saves = 0 }
	function config:r_value(_, key) return store[key] end
	function config:w_value(_, key, value) store[key] = value end
	function config:save() self.saves = self.saves + 1 end
	local stubs = {
		axr_main = { config = config }, device = function() return { height = 1080 } end,

		atue_journal = { DEFAULTS = setmetatable({}, { __index = function() return true end }) },
		pdax_map_zoom = { register = function() end },
		modxml_zzz_pdax_map_icons = {}, modxml_zzz_pdamps_portrait = {}, zzz_quest_item_pictures = {}, trop_offline_portraits = {},
		dux_npc_portraits = {}, zzz_quest_item_pictures_scope = {}, taskboard_icon_frames = {}, zzz_xpr_pda_relations = {},
		item_milpda = {}, pdax_networks = { can_read_progress = function() return true end },
		DIK_keys = setmetatable({}, { __index = function() return 1 end }),
		socpda_core = { get_defaults = function() return setmetatable({}, { __index = function() return true end }) end },
		zzz_pda_notif_sounds = {
			get_categories = function() return { { "task", "pdans_tasks" } }, { "pdans_tasks" } end,
			get_sound_choices = function() return { { "default" } } end,
		},
	}
	-- engine UI classes of mac_mcm
	stubs.class = function(name) stubs[name] = T.permissive(name) return function() end end
	stubs.super = function() end
	stubs.pda_screen_shader = T.load_script("../../61 PDA Screen Shader/gamedata/scripts/pda_screen_shader", stubs)
	stubs.pdax_map_labels = T.load_script("../../62 Map Labels/gamedata/scripts/pdax_map_labels", stubs)
	for name, folder in pairs(PARTS) do
		stubs[name] = name == foreign and {} or T.load_script("../../" .. folder .. "/gamedata/scripts/" .. name, stubs)
	end
	stubs.pda_taskboard_mcm.taskboard_text_fit_mcm = T.load_script("../../20 Better Taskboard/gamedata/scripts/taskboard_text_fit_mcm", stubs)
	return T.load_script("../../00 Core/gamedata/scripts/hpio_mcm", stubs), config
end

local function options(group, path, out)
	for _, item in ipairs(group.gr) do
		if item.gr then
			options(item, path .. "/" .. item.id, out)
		else
			out[path .. "/" .. item.id] = item
		end
	end
	return out
end

T.test("every part is a page of one entry and keeps its string ids", function()
	local root = setup({}).on_mcm_load()
	T.eq(root.id, "pdax")
	local ids = {}
	for i, page in ipairs(root.gr) do ids[i] = page.id end
	T.eq(table.concat(ids, " "), "hpio pdax_map_labels pawsys pdax_messages pdax_pictures pda_map_tasks atue pdax_contacts pda_taskboard socpda pdax_relations expand_pda_notes pda_notif_sounds pda_screen_shader")
	local all = options(root, "pdax", {})
	for _, path in ipairs({ "pda_map_tasks/compensation_percent", "pda_taskboard/taskboard_key", "pdax_contacts/nearby_radius",
		"socpda/socpda_stats/stats_tab", "expand_pda_notes/opacity", "pda_screen_shader/glow", "pdax_map_labels/patch_size",
		"hpio/lower_pda_key" }) do
		T.eq(all["pdax/" .. path] and all["pdax/" .. path].hint, (path:gsub("/", "_")))
	end
	for _, page in ipairs({ "pda_map_tasks", "pda_taskboard", "socpda/socpda_general", "pawsys", "pda_screen_shader" }) do
		T.eq(all["pdax/" .. page .. "/credits"].clr[3], 200)
	end
	for path, hint in pairs({ ["pdax_map_labels/map_zoom"] = "hpio_map_zoom", ["pdax_messages/portrait_scale"] = "hpio_portrait_scale",
		["pdax_pictures/brightness"] = "hpio_brightness", ["pdax_relations/relations_colours"] = "hpio_relations_colours",
		["hpio/big_icons"] = "pda_apps_big_icons" }) do
		T.eq(all["pdax/" .. path].hint, hint)
	end
	T.eq(all["pdax/hpio/credits_tasklist"].clr[3], 200)
	T.eq(all["pdax/pda_taskboard/text_fit_long_name"].hint, "taskboard_text_fit_long_name")
	T.eq(all["pdax/pawsys/uisound"].hint, "pawsys_pawgen_uisound")
	T.eq(all["pdax/pda_notif_sounds/pdans_tasks/task_snd"].hint, "pda_notif_sounds_snd")
end)

T.test("old values move once, newer ones stay", function()
	local store = { ["expand_pda_notes/opacity"] = 55, ["pda_apps/big_icons"] = false, ["socpda/socpda_stats/stats_tab"] = false,
		["hpio/map_zoom"] = 12, ["pdax/hpio/map_zoom"] = 20, ["pdax/hpio/frames"] = false }
	local mcm, config = setup(store)
	mcm.on_mcm_load()
	T.eq(store["pdax/expand_pda_notes/opacity"], 55)
	T.eq(store["pdax/hpio/big_icons"], false)
	T.eq(store["pdax/socpda/socpda_stats/stats_tab"], false)
	T.eq(store["pdax/pdax_map_labels/map_zoom"], 20)
	T.eq(store["pdax/pdax_pictures/frames"], false)
	T.eq(store["pdax/pdax_map_labels/map_icons_style"], nil)
	T.eq(config.saves, 1)
	mcm.on_mcm_load()
	T.eq(config.saves, 1)
end)

T.test("glass sliders of the PDA screen: a value of the old scale moves to 0-1, once", function()
	local store = { ["pdax/pda_screen_shader/reflection"] = 1.55, ["pda_screen_shader/frost"] = 2 }
	local mcm, config = setup(store)
	local all = options(mcm.on_mcm_load(), "pdax", {})
	T.eq(store["pdax/pda_screen_shader/reflection_level"], 0.52)
	T.eq(store["pdax/pda_screen_shader/frost_level"], 1)
	T.eq(all["pdax/pda_screen_shader/reflection_level"].hint, "pda_screen_shader_reflection")
	for _, id in ipairs({ "sunlight", "roughness", "reflection_level", "frost_level", "glow" }) do
		local item = all["pdax/pda_screen_shader/" .. id]
		T.eq(item.min .. "-" .. item.max, "0-1")
	end
	mcm.on_mcm_load()
	T.eq(config.saves, 1)
end)

T.test("PDA screen: a resolution moves the sliders that exist, the defaults are those of the monitor", function()
	local all = options(setup({}).on_mcm_load(), "pdax", {})
	local item = all["pdax/pda_screen_shader/resolution"]
	T.eq(item.type, "preset")
	T.eq(#item.content, 3)
	for _, entry in ipairs(item.content) do
		local n = 0
		for id, value in pairs(item.presets[entry[1]]) do
			local slider = all["pdax/pda_screen_shader/" .. id]
			T.eq(slider.type, "track")
			T.eq(value >= slider.min and value <= slider.max, true)
			T.eq(math.abs(value / slider.step - math.floor(value / slider.step + 0.5)) < 1e-6, true)
			n = n + 1
		end
		T.eq(n, 2)
	end
	T.eq(all["pdax/pda_screen_shader/rows"].def[1](), 650)
	T.eq(all["pdax/pda_screen_shader/grid"].def[1](), 0.65)
end)

T.test("PDA screen: values of the look Custom are kept, Off stays off, the other looks get the defaults", function()
	local function values(look, root)
		local store = { [root .. "look"] = look, [root .. "pixel_rows"] = 200, [root .. "pixel_grid"] = 0.9, [root .. "fringing"] = 0.7 }
		setup(store).on_mcm_load()
		local p = "pdax/pda_screen_shader/"
		return tostring(store[p .. "rows"]) .. " " .. tostring(store[p .. "grid"]) .. " " .. tostring(store[p .. "fringe"])
	end
	for _, root in ipairs({ "pdax/pda_screen_shader/", "pda_screen_shader/" }) do
		T.eq(values(3, root), "200 0.9 0.7")
		T.eq(values(0, root), "nil 0 0")
		T.eq(values(2, root), "nil nil nil")
		T.eq(values(4, root), "nil nil nil")
	end
end)

T.test("Active Task Info takes over the switches of the standalone mod", function()
	local store = { ["atue/counter"] = false, ["atue/tag_list"] = true, ["atue/counter_x"] = 43 }
	local root = setup(store).on_mcm_load()
	T.eq(store["pdax/atue/counter"], false)
	T.eq(store["pdax/atue/tag_list"], true)
	T.eq(store["pdax/atue/counter_x"], nil)
	T.eq(options(root, "pdax", {})["pdax/atue/counter"].hint, "atue_counter")
end)

T.test("waypoint options leave their sub-page with their values", function()
	local store = { ["pdax/pawsys/pawgen/uisound"] = false, ["pawsys/pawgen/uisound"] = true, ["pawsys/pawgen/wp_clear_dist"] = 20 }
	setup(store).on_mcm_load()
	T.eq(store["pdax/pawsys/uisound"], false)
	T.eq(store["pdax/pawsys/wp_clear_dist"], 20)
	T.eq(store["pdax/pawsys/debuglogs"], nil)
end)

T.test("Map Icons switched off before: the game's own pictures on the map and the compass, once", function()
	local store = { ["pdax/hpio/map_icons"] = false }
	local mcm, config = setup(store)
	mcm.on_mcm_load()
	T.eq(store["pdax/pdax_map_labels/map_icons_style"], "game")
	T.eq(store["pdax/pdax_map_labels/compass_icons_style"], "game")
	store["pdax/pdax_map_labels/map_icons_style"] = "pale"
	mcm.on_mcm_load()
	T.eq(store["pdax/pdax_map_labels/map_icons_style"], "pale")
	T.eq(config.saves, 1)
end)

T.test("get reads an option from its page, the default without a value", function()
	local asked
	local mcm = T.load_script("../../00 Core/gamedata/scripts/hpio_mcm", { DIK_keys = {}, ui_mcm = { get = function(path) asked = path end } })
	T.eq(mcm.get("map_zoom"), 15)
	T.eq(asked, "pdax/pdax_map_labels/map_zoom")
	mcm.get("lower_pda_key_alone")
	T.eq(asked, "pdax/hpio/lower_pda_key_alone")
end)

T.test("text fit values of the former page move to Better Taskboard, the newest one wins", function()
	local store = { ["pdax/taskboard_text_fit/enabled"] = false, ["taskboard_text_fit/enabled"] = true, ["taskboard_text_fit/long_name"] = 2 }
	local mcm, config = setup(store)
	mcm.on_mcm_load()
	T.eq(store["pdax/pda_taskboard/text_fit_enabled"], false)
	T.eq(store["pdax/pda_taskboard/text_fit_long_name"], 2)
	mcm.on_mcm_load()
	T.eq(config.saves, 1)
end)

T.test("defaults and option counts of the sorted pages", function()
	local all = options(setup({}).on_mcm_load(), "pdax", {})
	T.eq(all["pdax/pdax_messages/hide_disassembly_messages"].def, true)
	T.eq(all["pdax/expand_pda_notes/opacity"].def, 85)
	local counts = {}
	for path, item in pairs(all) do
		if item.val then
			local page = path:match("^pdax/([^/]+)")
			counts[page] = (counts[page] or 0) + 1
		end
	end
	T.eq(counts.pda_taskboard, 14)
	T.eq(counts.pdax_map_labels, 17)
	T.eq(counts.hpio, 7)
	T.eq(counts.pdax_messages, 8)
	T.eq(counts.pdax_pictures, 10)
	T.eq(counts.pdax_relations, 4)
	T.eq(counts.pawsys, 14)
end)

T.test("every setting of the taskboard is read by it, the verbose log comes from the page General", function()
	local page = options(setup({}).on_mcm_load(), "pdax", {})
	local values = { ["pdax/pda_taskboard/refresh_speed"] = "fast" }
	local board = T.load_script("../../20 Better Taskboard/gamedata/scripts/pda_taskboard", {
		pda_taskboard_mcm = T.load_script("../../20 Better Taskboard/gamedata/scripts/pda_taskboard_mcm", {}),
		ui_mcm = { get = function(path) return values[path] end },
		hpio_mcm = { get = function(key) return key == "verbose_log" end },
	})
	board.load_settings()
	T.eq(board.config.refresh_speed, "fast")
	T.eq(board.config.debug_mode, true)
	for path, item in pairs(page) do
		local key = path:match("^pdax/pda_taskboard/([^/]+)$")
		if key and item.val and not key:find("^text_fit") and key ~= "taskboard_tab" then -- modxml_pdax_taskboard_tab reads that one
			T.eq(board.config[key] ~= nil, true, key)
		end
	end
end)

T.test("another mod's script without our page is skipped", function()
	T.eq(options(setup({}, "mac_mcm").on_mcm_load(), "pdax", {})["pdax/hpio/big_icons"], nil)
	T.eq(#setup({}, "pda_taskboard_mcm").on_mcm_load().gr, 13)
end)

T.test("an XML file read while MCM collects the options: saved value, else the default, no crash", function()
	local callback
	local gathering, saved, asked = true, { ["pdax/pdax_map_labels/map_icons_style"] = "off", ["pdax/pda_taskboard/taskboard_tab"] = false }, {}
	local stubs = {
		DIK_keys = setmetatable({}, { __index = function() return 1 end }),
		axr_main = { config = { r_value = function(_, section, key, kind) T.eq(section, "mcm") asked[key] = kind return saved[key] end } },
		-- MCM 1.7.1, ui_mcm.script:688 and 716
		ui_mcm = { is_gathering = function() return gathering end, get = function() assert(not gathering, "ui_mcm.get() cannot be called") return "white" end },
		RegisterScriptCallback = function(_, f) callback = f end,
	}
	stubs.hpio_mcm = T.load_script("../../00 Core/gamedata/scripts/hpio_mcm", stubs)
	T.eq(stubs.hpio_mcm.get("map_icons_style"), "off")
	T.eq(stubs.hpio_mcm.get("map_icons_size"), 100)
	T.eq(asked["pdax/pdax_map_labels/map_icons_size"], 2)
	T.eq(stubs.hpio_mcm.read("pdax/pda_taskboard/taskboard_tab", true), false)
	T.eq(asked["pdax/pda_taskboard/taskboard_tab"], 1)
	T.load_script("../../64 Map Icons/gamedata/scripts/modxml_zzz_pdax_map_icons", stubs).on_xml_read()
	callback([[ui\map_spots_16.xml]], { query = function() return {} end })
	gathering = false
	T.eq(stubs.hpio_mcm.get("map_icons_style"), "white")
	stubs.ui_mcm.is_gathering = nil		-- an older MCM
	T.eq(stubs.hpio_mcm.get("map_icons_style"), "white")
end)

return T.run()
