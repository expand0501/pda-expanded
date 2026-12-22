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
	local store = { lines = 500 }
	local _, callbacks, sent = setup(store)
	callbacks.actor_on_first_update()
	T.eq(sent[1][1][1], 500)
	T.eq(sent[1][1][2], 0.32)
	T.eq(table.concat(sent[1][4], ","), "1,1,1,1")
	store.use_pda = false
	callbacks.on_option_change()
	T.eq(table.concat(sent[2][4], ","), "0,1,1,1")
	store.use_pda, store.enabled = nil, false
	callbacks.on_option_change()
	T.eq(table.concat(sent[3][4], ","), "0,0,0,1")
end)

T.test("a registered device follows its own switch", function()
	local env, callbacks, sent = setup({ use_vektor = false, use_promin = false })
	T.eq(env.register_device("vektor"), true)
	T.eq(env.register_device("toaster"), false)
	callbacks.actor_on_first_update()
	T.eq(table.concat(sent[1][4], ","), "1,0,1,1")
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

return T.run()
