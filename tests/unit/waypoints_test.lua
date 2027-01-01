local T = require("harness")

-- Loads part 65 the way the game does; ini files and other scripts are stubs.
local function load(extra)
	local common = T.permissive("utils_catspaw_common")
	common.logdiv = ""
	local stubs = {
		utils_catspaw_common = common,
		placed_waypoint = false, -- nil in the game
		catsy_paw_mcm = { pin_icons = {} },
		ini_file_ex = function()
			return { get_sections = function() return {} end, collect_section = function() return {} end }
		end,
	}
	for k, v in pairs(extra or {}) do stubs[k] = v end
	return T.load_script("../../65 Waypoint and Map Pins/gamedata/scripts/tasks_placeable_waypoints", stubs)
end

T.test("Interaction Dot Marks: the functions it calls unchecked exist and show nothing", function()
	local paw = load()
	T.eq(type(rawget(paw, "hide_hud_pin")), "function")
	paw.hide_hud_pin(123)
	for _, name in ipairs({ "marker_dist_shown", "marker_hint_shown" }) do
		T.eq(type(rawget(paw, name)), "function", name)
		T.eq(paw[name]("wp"), false, name)
		T.eq(paw[name]("pins"), false, name)
	end
end)

T.test("Interaction Dot Marks: its other calls work without a waypoint", function()
	local paw = load()
	T.ok(not paw.get_current_waypoint())
	T.ok(not paw.is_current_waypoint(123))
	T.eq(type(rawget(paw, "pins")), "table")
end)

T.test("a PDA without waypoints: no marker, no menu, also with Ctrl and Alt; the others as before", function()
	for _, allowed in ipairs({ false, true }) do
		for _, held in ipairs({ 0, 2, 3 }) do
			local paw, calls = load(), {}
			local function count(name) return function() calls[#calls + 1] = name end end
			paw.valid_pda = function() return allowed end -- as Fatal Error does it
			paw.ui_mcm = { get_mod_key = function(code) return code == held end }
			paw.register_script_zone = function() calls[#calls + 1] = "zone" return { id = 5 } end
			paw.do_paw_action = count("action")
			paw.get_context_menu_options = count("menu")
			paw.on_map_right_click({}, { object_id = 65535 })
			paw.map_spot_menu_add_property({}, 9)
			local expected = held == 0 and "zone,menu,menu" or "zone,action,menu"
			T.eq(table.concat(calls, ","), allowed and expected or "", "key " .. held)
		end
	end
end)

T.test("the pin window builds with the methods the engine gives each control (3.0.0 crashed on a button's SetText)", function()
	local paw = load()
	local texts = {}
	-- Only the methods that UIStatic_script.cpp, UIButton_script.cpp and UIEditBox_script.cpp export.
	local function control(node, own)
		local c = { SetWndPos = function() end, GetWndPos = function() return { x = 0, y = 0 } end, Show = function() end }
		local function set_text(_, s) texts[node] = s end
		if own == "text" then
			c.SetText = set_text
		else
			c.InitTexture = function() end
			c.TextControl = function() return { SetText = set_text } end
		end
		return c
	end
	local function static(_, node) return control(node) end
	local function text(_, node) return control(node, "text") end
	paw.CScriptXmlInit = function()
		return { ParseFile = function() end, InitStatic = static, Init3tButton = static, InitCheck = static,
			InitTextWnd = text, InitEditBox = text }
	end
	paw.game = { translate_string = function(id) return id end }
	local wnd = { pin_id = 5, is_new = true, cell = {}, cap = {} }
	for _, name in ipairs({ "SetWndRect", "SetAutoDelete", "Register", "AddCallback" }) do wnd[name] = function() end end
	paw.UIPinSettingsWnd.InitControls(wnd)
	T.ok(texts["pin_dialog:btn_icon"] ~= nil, "the icon button has a text")
	for _, name in ipairs({ "pers", "hud", "text", "lock", "argb" }) do -- moved by UI Rework
		T.ok(wnd["check_" .. name] and wnd.cap["check_" .. name], name)
	end
end)

-- A game with a waypoint on object 7; records what reaches the map.
local function with_waypoint()
	local spots, tm = {}, { task_info = { task_placeable_waypoint = {} } }
	local function note(what) return function(id) spots[#spots + 1] = what .. " " .. id end end
	local paw = load({
		level = setmetatable({ map_add_object_spot = note("add"), map_add_object_spot_ser = note("add"),
			map_remove_object_spot = note("remove"), map_change_spot_hint = note("hint"),
			map_has_object_spot = function() return 0 end }, { __index = T.permissive("level") }),
		game = { translate_string = function(id) return id end },
		task_manager = { get_task_manager = function() return tm end },
		clamp = function(v, lo, hi) return math.max(lo, math.min(hi, v)) end,
	})
	paw.placed_waypoint, paw.waypoint_active = { id = 7, name = "Wolf" }, true
	return paw, spots, tm
end

T.test("the waypoint ends when its target is removed, without a map call; other objects don't matter", function()
	local paw, spots, tm = with_waypoint()
	local handlers = {}
	paw.RegisterScriptCallback = function(name, f) handlers[name] = f end
	paw.register_all_callbacks()
	handlers.server_entity_on_unregister({ id = 8 })
	T.eq(paw.get_current_waypoint(), 7)
	handlers.server_entity_on_unregister({ id = 7 })
	T.ok(not paw.get_current_waypoint())
	T.eq(paw.waypoint_active, false)
	T.eq(tm.task_info.task_placeable_waypoint, nil)
	T.eq(#spots, 0)
end)

T.test("waypoint settings: no window when the waypoint ended while the menu was open; a missing name is no error", function()
	local paw = with_waypoint()
	local opened = 0
	paw.GUI_WP = false
	paw.UIWPSettings = function() opened = opened + 1 return { IsShown = function() return true end } end
	paw.placed_waypoint = false
	paw.open_waypoint_settings()
	T.eq(opened, 0)
	paw.placed_waypoint = { id = 7 }
	paw.open_waypoint_settings()
	T.eq(opened, 1)
	T.eq(paw.default_waypoint_name():sub(-2), ": ")
end)

T.test("a pin made or changed while pins are hidden stays hidden, and shows with the others later", function()
	for _, shown in ipairs({ false, true }) do
		local paw, spots = with_waypoint()
		paw.get_mapspot_static = function() return { GetWidth = function() return 15 end } end
		paw.show_pins = shown
		paw.init_new_pin = function(id) paw.pins[id] = { id = id, name = "", text = "", icon = "a" } end
		local function edit(new, icon)
			local wnd = { pin_id = 5, is_new = new, icon_spot = icon, Close = function() end }
			wnd.input_name = { GetText = function() return "camp" end }
			wnd.input_desc = wnd.input_name
			paw.UIPinSettingsWnd.OnAccept(wnd)
		end
		edit(true, "a")
		edit(false, "b")
		T.eq(paw.pins[5].icon, "b")
		T.eq(paw.pins[5].name, "camp")
		T.eq(#spots > 0, shown)
	end
end)

T.test("waypoint window: colour tags are read also when a word follows without a space", function()
	local paw, shown = load(), nil
	paw.UIWPSettings.ShowHint({ hint_wnd = { Update = function(_, s) shown = s end } }, "$clr_whtResets all, $clr_yelWolf")
	T.eq(shown, "%c[255,220,220,220]Resets all, %c[255,255,255,0]Wolf")
end)

return T.run()
