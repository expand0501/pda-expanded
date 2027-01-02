-- The map's toggle button and active task (part 10) sit on the engine's map window only while the PDA is open.
-- Newer exes delete that window when Fatal Error changes the PDA layout: a pointer kept over that crashes DetachChild.
local T = require("harness")

local function world()
	local w = { callbacks = {}, shown = false }
	local function window()
		local s = { name = "pda_tasks", children = {} }
		function s:WindowName() assert(not self.dead, "deleted window used") return self.name end
		function s:SetWindowName(n) assert(not self.dead, "deleted window used") self.name = n end
		function s:AttachChild(c) assert(not self.dead, "deleted window used") self.children[c] = true end
		function s:DetachChild(c) assert(not self.dead and self.children[c], "not a child") self.children[c] = nil end
		function s:count() local n = 0 for _ in pairs(self.children) do n = n + 1 end return n end
		return s
	end
	w.task_wnd = window()
	local menu = { IsShown = function() return w.shown end, GetActiveDialog = function() return w.task_wnd end }
	local env = T.load_script("../../10 Better Tasklist/gamedata/scripts/ui_pda_map_tasks", {
		CUIScriptWnd = {}, CUIWindow = {}, super = function() end,
		class = function() return function() end end,
		CScriptXmlInit = function() return { ParseFile = function() end } end,
		GetARGB = function() return 0 end,
		game = { translate_string = function(s) return s end },
		pdax_tasks = { log_debug = function() end, log_error = error },
		ActorMenu = { get_pda_menu = function() return menu end },
		pda = { set_active_subdialog = function() end },
		RegisterScriptCallback = function(name, f) w.callbacks[name] = f end,
	})
	env.pda_map_tasks_active = function() return { Sync = function() end } end
	env.pda_map_tasks_toggle = function() return {} end
	env.on_game_start()
	w.callbacks.actor_on_first_update()
	function w.open() w.shown = true env.pda.set_active_subdialog("eptTasks") end
	-- Fatal Error asks a closed PDA for its map (an error screen, a reboot)
	function w.ask_closed() env.pda.set_active_subdialog("eptTasks") end
	function w.close() w.shown = false if w.callbacks.actor_on_info_callback then w.callbacks.actor_on_info_callback(nil, "ui_pda_hide") end end
	-- the engine deletes the old map window with its children and makes another
	function w.rebuild() w.task_wnd.dead = true w.task_wnd = window() end
	return w
end

T.test("attached at every opening, once", function()
	local w = world()
	w.open() w.open()
	T.eq(w.task_wnd:count(), 2)
	w.close()
	T.eq(w.task_wnd:count(), 0)
	w.open()
	T.eq(w.task_wnd:count(), 2)
end)

T.test("another PDA layout after closing: the deleted window is not touched", function()
	local w = world()
	w.open() w.close()
	w.rebuild()
	w.open()
	T.eq(w.task_wnd:count(), 2)
	w.close() w.rebuild()
	w.callbacks.actor_on_net_destroy()		-- a save loaded, the map never shown on the new window
end)

T.test("a closed PDA asked for its map gets nothing attached", function()
	local w = world()
	w.ask_closed()
	T.eq(w.task_wnd:count(), 0)
	w.rebuild()
	w.callbacks.actor_on_net_destroy()
	w.open()
	T.eq(w.task_wnd:count(), 2)
end)

T.test("network buttons: nothing attached to a closed PDA", function()
	local shown, attached, callbacks = false, 0, {}
	local owner = { WindowName = function() return "pda_logs" end, SetWindowName = function() end,
		AttachChild = function() attached = attached + 1 end }
	local env = T.load_script("../../00 Core/gamedata/scripts/ui_pdax_networks", {
		CUIScriptWnd = {}, super = function() end, class = function() return function() end end,
		ActorMenu = { get_pda_menu = function() return { IsShown = function() return shown end, GetActiveDialog = function() return owner end } end },
		CScriptXmlInit = function() return { ParseFile = function() end } end,
		GetARGB = function() return 0 end,
		pda = { set_active_subdialog = function() end }, printf = error,
		RegisterScriptCallback = function(name, f) callbacks[name] = f end,
	})
	env.pdax_networks_strip = function() return { SetAutoDelete = function() end } end
	env.on_game_start()
	callbacks.actor_on_first_update()
	env.pda.set_active_subdialog("eptLogs")
	T.eq(attached, 0)
	shown = true
	env.pda.set_active_subdialog("eptLogs")
	T.eq(attached, 1)
end)

return T.run()
