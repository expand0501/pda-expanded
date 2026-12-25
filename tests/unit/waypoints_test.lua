local T = require("harness")

-- Loads part 65 the way the game does; ini files and other scripts are stubs.
local function load()
	local common = T.permissive("utils_catspaw_common")
	common.logdiv = ""
	return T.load_script("../../65 Waypoint and Map Pins/gamedata/scripts/tasks_placeable_waypoints", {
		utils_catspaw_common = common,
		placed_waypoint = false, -- nil in the game
		catsy_paw_mcm = { pin_icons = {} },
		ini_file_ex = function()
			return { get_sections = function() return {} end, collect_section = function() return {} end }
		end,
	})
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

return T.run()
