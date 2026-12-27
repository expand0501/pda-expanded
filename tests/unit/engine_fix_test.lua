local T = require("harness")

-- An engine class: reading a missing name is an error, as in luabind
local function engine_class(methods)
	return setmetatable({}, {
		__index = function(_, name) return methods[name] or error("no static '" .. name .. "'") end,
		__newindex = function(_, name, value) methods[name] = value end,
	})
end

local function load_fix(methods, tabs, utils)
	local env = T.load_script("../../103 FE 1.8 Engine Fix/gamedata/scripts/zzz_expand_fe_engine_fix", {
		game_object = engine_class(methods), CUITabControl = engine_class(tabs), fe_utils = utils, printf = function() end,
	})
	env.on_game_start()
end

local fe18 = { set_battery = function() end, get_brightness = function(obj) return obj.saved end }

T.test("missing methods get stand-ins", function()
	local methods, tabs = {}, {}
	load_fix(methods, tabs, fe18)
	T.eq(methods.SetPdaBrightness({}, 0.5), nil)
	T.eq(methods.GetPdaBrightness({ saved = 0.7 }), 0.7)
	T.eq(tabs.ResetTab({}), nil)
end)

T.test("the engine's own methods stay", function()
	local set, get, reset = function() end, function() end, function() end
	local methods, tabs = { SetPdaBrightness = set, GetPdaBrightness = get }, { ResetTab = reset }
	load_fix(methods, tabs, fe18)
	T.eq(methods.SetPdaBrightness, set)
	T.eq(methods.GetPdaBrightness, get)
	T.eq(tabs.ResetTab, reset)
end)

T.test("nothing is added without Fatal Error 1.8", function()
	for _, utils in ipairs({ false, { get_brightness = function() end } }) do
		local methods, tabs = {}, {}
		load_fix(methods, tabs, utils)
		T.eq(next(methods), nil)
		T.eq(next(tabs), nil)
	end
end)

return T.run()
