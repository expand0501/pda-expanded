local T = require("harness")

local DIR = "../../20 Better Taskboard/gamedata/scripts/"

T.test("titles lose an empty dash at the end, also the long ones of Windows-1251", function()
	local u = T.load_script(DIR .. "pda_taskboard_utils", {})
	for _, dash in ipairs({ "-", "\150", "\151" }) do
		T.eq(u.clean_title("Hunt " .. dash .. " "), "Hunt")
		T.eq(u.clean_title("A " .. dash .. " B"), "A " .. dash .. " B")
	end
	T.eq(u.clean_title("Hunt"), "Hunt")
	T.eq(u.clean_title("Quest:", { reject_generic = true }), nil)
end)

T.test("a counter is a body, not a subtitle", function()
	local u = T.load_script(DIR .. "pda_taskboard_utils", {})
	T.ok(u.looks_like_counter_text("x3 in inventory"))
	T.ok(u.looks_like_counter_text("\2453"))
	T.ok(not u.looks_like_counter_text("Bring 3 tails"))
end)

T.test("a language change drops the window and its running refresh; the old window can't touch the new one", function()
	local stubs, handlers, cancelled = { gui = false }, {}, 0
	stubs.class = function(name) stubs[name] = {} return function() end end
	stubs.RegisterScriptCallback = function(name, f) handlers[name] = f end
	local env = T.load_script(DIR .. "ui_pda_taskboard_tab", stubs)
	env.on_game_start()
	handlers.on_localization_change() -- never opened
	local old = { refresh_token = 1, backend = { cancel_refresh_async = function() cancelled = cancelled + 1 end } }
	env.gui = old
	handlers.on_localization_change()
	T.eq(rawget(env, "gui"), nil)
	T.eq(old.destroyed, true)
	T.eq(old.refresh_token, 2)
	T.eq(cancelled, 1)
	env.gui = "new"
	stubs.pda_taskboard_tab.__finalize(old)
	T.eq(env.gui, "new")
	T.eq(cancelled, 1)
end)

return T.run()
