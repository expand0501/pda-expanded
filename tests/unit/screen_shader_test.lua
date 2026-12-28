local T = require("harness")

local function setup(store, bus)
	local callbacks, sent, log = {}, {}, {}
	if bus == nil then
		bus = { try_register = function() return 5 end, set_array = function(token, first, rows)
			T.eq(token, 5)
			T.eq(first, 0)
			sent[#sent + 1] = rows
		end }
	end
	local env = T.load_script("../../61 PDA Screen Shader/gamedata/scripts/pda_screen_shader", {
		shader_bus = bus,
		ui_mcm = { get = function(path) return store[path:match("^pdax/pda_screen_shader/(.+)$")] end },
		RegisterScriptCallback = function(name, fn) callbacks[name] = fn end,
		printf = function(...) log[#log + 1] = string.format(...) end,
	})
	env.on_game_start()
	return env, callbacks, sent, log
end

T.test("defaults and saved values reach the shader", function()
	local store = { glow = 0.8 }
	local _, callbacks, sent = setup(store)
	callbacks.actor_on_first_update()
	T.eq(sent[1][1][1], 500)
	T.eq(sent[1][1][2], 0.8)
	T.eq(sent[1][1][3], 1)
	T.eq(table.concat(sent[1][4], ","), "1,285,0.75,0.42")
	T.eq(table.concat(sent[1][5], ","), "0.5,1,0,0")
	T.eq(table.concat(sent[1][3], ","), "1,1,1,0.4")
	store.fe_line = false
	store.use_pda = false
	callbacks.on_option_change()
	T.eq(table.concat(sent[2][3], ","), "0,1,1,0.4")
	T.eq(table.concat(sent[2][5], ","), "0.5,0,0,0")
	store.use_pda, store.enabled = nil, false
	callbacks.on_option_change()
	T.eq(table.concat(sent[3][3], ","), "0,0,0,0.4")
end)

T.test("the screen look decides, the sliders only count with Custom", function()
	local store = { pixel_rows = 200, pixel_grid = 1, fringing = 0.8, screen_flicker = 0 }
	local _, callbacks, sent = setup(store)
	for look, want in pairs({ [0] = "1,285,0,0", [1] = "1,340,0.5,0.22", [2] = "1,285,0.75,0.42", [3] = "1,200,1,0.8" }) do
		store.look = look
		callbacks.on_option_change()
		T.eq(table.concat(sent[#sent][4], ","), want)
		T.eq(sent[#sent][5][1], 0)
	end
end)

T.test("the glass sliders end where they always did", function()
	local store = { roughness = 0, reflection_level = 1, frost_level = 1 }
	local _, callbacks, sent = setup(store)
	callbacks.on_option_change()
	T.eq(table.concat(sent[1][2], ","), "0.05,3,2,2")
	store.roughness, store.reflection_level, store.frost_level = 1, 0, 0
	callbacks.on_option_change()
	T.eq(table.concat(sent[2][2], ","), "1,0,0,2")
end)

T.test("a registered device follows its own switch", function()
	local env, callbacks, sent = setup({ use_vektor = false, use_promin = false })
	T.eq(env.register_device("vektor"), true)
	T.eq(env.register_device("toaster"), false)
	callbacks.actor_on_first_update()
	T.eq(table.concat(sent[1][3], ","), "1,0,1,0.4")
end)

T.test("no Shader Bus or a taken lane: one log line, no error", function()
	for _, bus in ipairs({ false, { try_register = function() end } }) do
		local _, callbacks, sent, log = setup({}, bus)
		callbacks.actor_on_first_update()
		callbacks.on_option_change()
		T.eq(#sent, 0)
		T.eq(#log, 1)
	end
end)

T.test("the shader's own defaults are the MCM ones", function()
	local file = assert(io.open(os.getenv("LUA_TEST_SRC") .. "/../../61 PDA Screen Shader/gamedata/shaders/r3/pss_common.h"))
	local text = file:read("*a")
	file:close()
	local env = setup({})
	local defaults = env.defaults
	for name, key in pairs({ LINES = "lines", GLOW = "glow", VIGNETTE = "vignette",
		ROUGHNESS = "roughness", REFLECTION = "reflection_level", FROST = "frost_level", SUN = "sunlight", DIRT = "dirt", ROWS = "pixel_rows", GRID = "pixel_grid", FRINGE = "fringing", FLICKER = "screen_flicker", OCCLUSION = "occlusion" }) do
		local in_shader = tonumber(text:match("#define PSS_DEF_" .. name .. "%s+([%d%.]+)"))
		T.eq(math.abs(in_shader - defaults[key] * (env.FULL[key] or 1)) < 1e-6, true, name)
	end
end)

return T.run()
