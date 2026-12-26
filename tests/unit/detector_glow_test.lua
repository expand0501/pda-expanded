local T = require("harness")

-- The engine unloads a texture that nothing uses: a held window must exist for the base and for every level used
T.test("fading globe: each texture is held once, from its first use until the level is left", function()
	local made, handlers, now, swaps = {}, {}, 0, 0
	local det = { id = function() return 9 end, section = function() return "detector_advanced" end,
		get_state = function() return 0 end, condition = function() return 1 end, is_device_enabled = function() return true end,
		bone_transform = function() error("no model") end, bone_position = function() return { x = 0, y = 0, z = 0, distance_to = function() return 1 end } end,
		set_bone_visible = function() end,
		get_shaders = function() return { ["3"] = { texture = "item\\item_emissions" } } end,
		set_shader = function() swaps = swaps + 1 end }
	local vec = { x = 0, y = 0, z = 1 }
	local env = T.load_script("../../100 FE Living Devices Patch/gamedata/scripts/detector_glow", {
		printf = function() end,
		ui_mcm = { get = function() return nil end },
		db = { actor = { active_detector = function() return det end } },
		time_global = function() return now end,
		getFS = function() return { exist = function() return true end } end,
		device = function() return { cam_pos = vec, cam_dir = vec, cam_right = vec, cam_top = vec, fov = 75 } end,
		ini_sys = { r_string_ex = function() return nil end, r_float_ex = function() return nil end },
		RegisterScriptCallback = function(name, f) handlers[name] = handlers[name] or {} table.insert(handlers[name], f) end,
		CUIStatic = function() return { InitTexture = function(_, tex) made[tex] = (made[tex] or 0) + 1 end } end,
	})
	env.on_game_start()
	env.on_option_change()
	local update = handlers.actor_on_update[2]
	for _ = 1, 600 do now = now + 16 update() end
	T.ok(swaps > 10 and swaps < 40, "9.6 s of fading, not a change per frame: " .. swaps)
	local count = 0
	for tex, n in pairs(made) do
		T.eq(n, 1, tex)
		count = count + 1
	end
	T.eq(count, 5)
	handlers.actor_on_net_destroy[2]()
	for _ = 1, 600 do now = now + 16 update() end
	T.eq(made["item\\item_emissions"], 2)
end)

return T.run()
