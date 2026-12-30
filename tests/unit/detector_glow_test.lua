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

-- One script for Living Devices 1.6, 1.7 and 1.7 for Atmospherics: only the last has the glow shaders
local function detector_world(atmos)
	local w = { now = 0, sent = {}, handlers = {}, enabled = true, held = true, options = {}, flash_on = true, settled = true, }
	local det = { id = function() return 9 end, section = function() return "detector_simple" end,
		get_state = function() return 0 end, condition = function() return 1 end, is_device_enabled = function() return w.enabled end,
		bone_transform = function() error("no model") end, bone_visible = function() return w.flash_on end,
		bone_position = function() return { x = 0, y = 0, z = 0, distance_to = function() return w.settled and 1 or 0 end } end,
		set_bone_visible = function() end, set_shader = function() end,
		get_shaders = function()
			if atmos then
				return { ["1"] = { shader = "models\\ld_glow_globe", texture = "item\\item_gryf_detector_echo" },
					["2"] = { shader = "models\\ld_glow_flash", texture = "item\\item_gryf_detector_echo" } }
			end
			return { ["1"] = { shader = "models\\selflight_det", texture = "item\\item_gryf_detector_echo" } }
		end }
	local vec = { x = 0, y = 0, z = 1 }
	w.env = T.load_script("../../100 FE Living Devices Patch/gamedata/scripts/detector_glow", {
		printf = function() end,
		ui_mcm = { get = function(path) return w.options[path:match("([^/]+)$")] end },
		db = { actor = { active_detector = function() return w.held and det or nil end } },
		time_global = function() return w.now end,
		getFS = function() return { exist = function(_, alias) return alias == "$game_textures$" or atmos end } end,
		shader_bus = { try_register = function() w.registered = true return 5 end,
			set = function(token, x, y, z) T.eq(token, 5) w.sent[#w.sent + 1] = { x + 1, y + 1, z + 1 } end },
		device = function() return { cam_pos = vec, cam_dir = vec, cam_right = vec, cam_top = vec, fov = 75 } end,
		ini_sys = { r_string_ex = function(_, _, key)
			if key == "hud" then return "h" end
			if key == "item_visual" then return "dynamics\\dev_diolator_detector_1_hud.ogf" end
		end, r_float_ex = function() return nil end },
		script_light = function()
			local l = { update = function() end, set_position = function() end }
			w.flash_light = w.flash_light or l	-- the Echo's flash light is the first one made
			return l
		end,
		fcolor = function() return { set = function(c) return c end } end,
		vector = function() return { set = function(v) return v end } end,
		RegisterScriptCallback = function(name, f) w.handlers[name] = w.handlers[name] or {} table.insert(w.handlers[name], f) end,
		CUIStatic = function() return { InitTexture = function() end } end,
	})
	w.env.on_game_start()
	function w.run(frames)
		for _ = 1, frames do
			w.now = w.now + 16
			for _, f in ipairs(w.handlers.actor_on_update) do f() end
		end
		return w.sent[#w.sent]
	end
	return w
end

T.test("Atmospherics models: the globe breathes, goes dark with a broken detector and returns to normal when put away", function()
	local w = detector_world(true)
	w.run(60)
	local low, high = 99, 0
	for _ = 1, 600 do
		local v = w.run(1)[1]
		low, high = math.min(low, v), math.max(high, v)
	end
	T.ok(low > 0 and high - low > 0.1, "breathes between " .. low .. " and " .. high)
	T.eq(w.sent[#w.sent][3], 1, "flash bar at its default")
	w.enabled = false
	local v = w.run(60)
	T.eq(v[1], 0, "globe of a broken detector")
	T.eq(v[3], 0, "flash bar of a broken detector")
	w.enabled = true
	T.ok(w.run(60)[1] > 0, "repaired")
	w.held = false
	v = w.run(5)
	T.near(v[1], 1, 0.003)
	w.held, w.enabled = true, false
	T.eq(w.run(60)[3], 0)
	w.held = false
	T.eq(w.run(5)[3], 1, "flash bar after a broken detector was put away")
	local n = #w.sent
	w.run(100)
	T.eq(#w.sent, n, "nothing is sent while no detector is held")
end)

T.test("Atmospherics models: switched off in MCM means the plain model glow", function()
	local w = detector_world(true)
	w.run(60)
	repeat until w.run(1)[1] < 0.8
	w.options.enabled = false
	w.env.on_option_change()
	T.eq(w.run(5)[1], 1)
end)

T.test("Atmospherics models: dark while the model's bones have not settled after drawing, then fading in", function()
	local w = detector_world(true)
	w.settled = false
	local v = w.run(5)
	T.ok(v, "a value is sent")
	T.eq(v[1], 0)
	T.eq(v[2], 0)
	w.settled = true
	T.ok(w.run(1)[1] < 0.2, "starts dark")
	T.ok(w.run(60)[1] > 0.3, "then lit")
end)

T.test("Living Devices 1.6 and 1.7 without Atmospherics: the shader bus is never touched, lights keep their stretched range", function()
	local w = detector_world(false)
	w.run(300)
	w.held = false
	w.run(5)
	T.near(w.flash_light.range, 0.12 * 1.65, 0.0001, "flash light")
	local plain = detector_world(true)
	plain.run(30)
	T.near(plain.flash_light.range, 0.12, 0.0001, "flash light with Atmospherics")
	T.eq(w.registered, nil)
	T.eq(#w.sent, 0)
end)

T.test("lights of zz_device_light_colors are off for our detectors and come back with the option", function()
	local w = detector_world(false)
	local DEVICES = { detector_simple = { blink = { bone = "b" } } }
	w.env.zz_device_light_colors = { on_game_start = function() return DEVICES end }
	for _, f in ipairs(w.handlers.actor_on_first_update) do pcall(f) end
	T.eq(DEVICES.detector_simple, nil)
	w.options.enabled = false
	w.env.on_option_change()
	T.ok(DEVICES.detector_simple, "back")
end)

return T.run()
