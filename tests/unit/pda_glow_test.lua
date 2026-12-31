local T = require("harness")

-- The light of the PDA under interference. Fatal Error blurs the screen itself: with it only strong interference (above 0.50) flickers.
local function pda_world(o)
	local w = { now = 0, handlers = {}, options = { pda_batt_flicker = false }, glitch = 0, psi = false, lights = {} }
	local vec = { x = 0, y = 0, z = 1 }
	local pda = { id = function() return 7 end, section = function() return "device_pda_3" end, get_state = function() return 0 end,
		condition = function() return w.cond or 1 end, is_device_enabled = function() return true end, psy_factor = function() return 0 end,
		get_shaders = function() return {} end, set_shader = function() end,
		get_attachment = function() return nil end, remove_attachment = function() end,
		bone_transform = function() return { i = { x = 1, y = 0, z = 0 }, j = { x = 0, y = 1, z = 0 }, k = { x = 0, y = 0, z = 1 }, c = { x = 0, y = 0, z = 0 } } end }
	if o.attach then
		function pda.add_attachment() return o.attach() end
	end
	w.env = T.load_script("../../100 FE Living Devices Patch/gamedata/scripts/pda_glow", {
		printf = function(...) w.log = string.format(...) end,
		ui_mcm = { get = function(path) return w.options[path:match("([^/]+)$")] end },
		db = { actor = { active_slot = function() return 8 end, active_item = function() return pda end } },
		level = { object_by_id = function() return pda end },
		level_environment = { get_light_flicker = function() return w.psi end },
		drx_da_main = setmetatable({}, { __index = function(_, k) if k == "pda_glitch_value" then return w.glitch end end }),
		fatal_error_mcm = o.fatal_error and {} or false,	-- false: not installed (nil would get a stand-in)
		get_console_cmd = function() return true end,
		time_global = function() return w.now end,
		device = function() return { cam_pos = vec, fov = 75 } end,
		ini_sys = { r_string_ex = function() return o.attach and "model" or nil end, r_float_ex = function() return nil end },
		script_light = function()
			local l = { update = function() end, set_position = function() end }
			w.lights[#w.lights + 1] = l
			return l
		end,
		attachment_script_light = o.attach and function()
			local l = {}
			w.lights[#w.lights + 1] = l
			return l
		end or nil,
		fcolor = function() return { set = function(c, r) c.r = r return c end } end,
		vector = function() return { set = function(v) return v end } end,
		RegisterScriptCallback = function(name, f) w.handlers[name] = f end,
	})
	w.env.on_game_start()
	-- 8 s of the raised PDA: in how many frames the screen light was out
	function w.dark()
		local n = 0
		for i = 1, 530 do
			w.now = w.now + 16
			w.handlers.actor_on_update()
			if i > 30 and w.lights[1].color.r == 0 then n = n + 1 end	-- the first half second: fading in, last dropout ending
		end
		T.eq(w.log, nil, "no error line")
		T.ok(w.lights[1].color.r, "the light is driven")
		return n
	end
	return w
end

T.test("below the engine's power saving charge the screen light dims with the screen", function()
	local function light(cond)
		local w = pda_world{}
		w.cond = cond
		w.dark()
		return w.lights[1].color.r
	end
	local full = light(1)
	T.ok(math.abs(light(0.2) - full) < 1e-9, "at 20 % as full")
	T.ok(math.abs(light(0.12) - 0.5 * full) < 1e-9, "at 12 % dimmed to 50 %")
end)

for _, fe in ipairs({ false, true }) do
	local with = fe and "with Fatal Error: " or "without Fatal Error: "
	T.test(with .. "no interference, steady light", function()
		T.eq(pda_world{ fatal_error = fe }.dark(), 0)
	end)

	T.test(with .. "weak interference " .. (fe and "leaves the light steady" or "flickers"), function()
		local w = pda_world{ fatal_error = fe }
		for _, v in ipairs({ 0.4, 0.5 }) do
			w.glitch = v
			local n = w.dark()
			if fe then T.eq(n, 0, "at " .. v) else T.ok(n > 10, "at " .. v .. ": dark frames " .. n) end
		end
	end)

	T.test(with .. "strong interference flickers and the light is steady again afterwards", function()
		local w = pda_world{ fatal_error = fe }
		w.glitch = 0.8
		local n = w.dark()
		T.ok(n > 10 and n < 490, "dark frames " .. n)
		w.glitch = 0
		T.eq(w.dark(), 0)
	end)

	T.test(with .. "a psi area or emission flickers without interference", function()
		local w = pda_world{ fatal_error = fe }
		w.psi = true
		T.ok(w.dark() > 10)
	end)

	T.test(with .. "switched off in MCM the light stays steady", function()
		local w = pda_world{ fatal_error = fe }
		w.options.pda_stress_flicker = false
		w.env.on_option_change()
		w.glitch, w.psi = 0.8, true
		T.eq(w.dark(), 0)
	end)
end

-- The attachment copy of the PDA model holds the light: its light bone can stand turned against the PDA's bone
-- (Reworked Devices: a quarter turn, 4.9 mm up). The light must still sit at the screen, in the PDA's frame.
T.test("a turned light bone of the attachment does not move the light off the screen", function()
	local function v(x, y, z) return { x = x, y = y, z = z } end
	local function frame(i, j, k, c) return { i = i, j = j, k = k, c = c } end
	local function placed(turned)
		local atts = {}
		local w = pda_world{ attach = function()
			local a = { l = {}, set_type = function() end, set_parent_bone = function() end, set_position = function() end,
				set_rotation = function() end, set_scale = function() end, set_bone_visible = function() end,
				set_light_bone = function() end,
				get_transform = function() return frame(v(1, 0, 0), v(0, 1, 0), v(0, 0, 1), v(1, 2, 3)) end,
				bone_transform = function()
					if turned then return frame(v(0, 0, 1), v(0, 1, 0), v(-1, 0, 0), v(1, 2.0049, 3)) end
					return frame(v(1, 0, 0), v(0, 1, 0), v(0, 0, 1), v(1, 2, 3))
				end }
			function a.attach_light(_, l) function l.set_position(_, x, y, z) a.light_at = { x, y, z } end end
			atts[#atts + 1] = a
			return a
		end }
		w.dark()
		assert(atts[1] and atts[1].light_at, "atts " .. #atts .. ", lights " .. #w.lights .. ", log " .. tostring(w.log))
		return atts[1].light_at
	end
	local function near(got, x, y, z) return math.abs(got[1] - x) + math.abs(got[2] - y) + math.abs(got[3] - z) < 1e-9 end
	local p = placed(false)
	T.ok(near(p, 0.0004, 0.0103, 0.0070), "same pose: the screen offset as it is")
	p = placed(true)
	T.ok(near(p, 0.0070, 0.0103 - 0.0049, -0.0004), "turned pose: " .. table.concat(p, " "))
end)

return T.run()
