local T = require("harness")

local function setup(value, bus)
	local callbacks, sent, log = {}, {}, {}
	local store = { sun_glare_fix = value }
	if bus == nil then
		bus = { try_register = function() return 7 end, set = function(token, x)
			T.eq(token, 7)
			sent[#sent + 1] = x
		end }
	end
	T.load_script("../../00 Core/gamedata/scripts/pdax_sun_flare", {
		shader_bus = bus,
		hpio_mcm = { get = function(key) return store[key] end },
		RegisterScriptCallback = function(name, fn) callbacks[name] = fn end,
		printf = function(...) log[#log + 1] = string.format(...) end,
	}).on_game_start()
	return callbacks, sent, log, store
end

T.test("the switch reaches the shader and applies live", function()
	local callbacks, sent, _, store = setup(true)
	callbacks.actor_on_first_update()
	store.sun_glare_fix = false
	callbacks.on_option_change()
	T.eq(table.concat(sent, ","), "0,1")
end)

T.test("no Shader Bus or a taken lane: one log line, no callbacks", function()
	for _, bus in ipairs({ false, { try_register = function() end } }) do
		local callbacks, _, log = setup(true, bus)
		T.eq(next(callbacks), nil)
		T.eq(#log, 1)
	end
end)

return T.run()
