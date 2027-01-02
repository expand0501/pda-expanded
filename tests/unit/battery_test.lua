-- The PDA battery: usable charge at the icon, one warning when it falls to the threshold
local T = require("harness")

local function setup()
	local w = { callbacks = {}, alarms = 0, open = false, hovered = false, cond = 1, id = 7, xml = "pda.xml", threshold = 15, now = 0, attached = 0 }
	local function window()
		local s = { Show = function(self, v) self.visible = v end, SetText = function(self, t) self.text = t end,
			SetWndPos = function() end, SetWndSize = function() end, IsCursorOverWindow = function() return w.hovered end }
		return s
	end
	local pda = { section = function() return "device_pda_1" end, condition = function() return w.cond end, id = function() return w.id end }
	local menu = { IsShown = function() return w.open end, DetachChild = function() assert(w.attached > 0, "not a child") w.attached = w.attached - 1 end,
		GetPdaXml = function() return w.xml end }
	local script = T.load_script("../../00 Core/gamedata/scripts/pdax_battery", {
		db = { actor = { item_in_slot = function() return pda end } },
		item_device = { get_power_critical = function() return 0.05 end },
		clamp = function(v, a, b) return math.max(a, math.min(b, v)) end,
		hpio_mcm = { get = function() return w.threshold end },
		modxml_pdax_header = { battery = { x = 708, y = 28, width = 24, height = 15 } },
		ActorMenu = { get_pda_menu = function() return menu end },
		actor_menu = { inventory_opened = function() return false end, set_notification = function() w.alarms = w.alarms + 1 end },
		main_hud_shown = function() return true end,
		vector2 = function() return { set = function(self) return self end } end,
		CScriptXmlInit = function() return {
			ParseFile = function() end,
			InitStatic = function() w.attached = w.attached + 1 return window() end,
			InitTextWnd = function() w.attached = w.attached + 1 w.label = window() return w.label end,
		} end,
		time_global = function() return w.now end,
		RegisterScriptCallback = function(name, f) w.callbacks[name] = f end,
	})
	script.on_game_start()
	function w.step() w.now = w.now + 2000 w.callbacks.actor_on_update() end
	return w
end

T.test("hover shows the usable charge; a second opening leaves no old label", function()
	local w = setup()
	w.open, w.cond = true, 0.525
	w.step()
	T.eq(w.label.visible, false)
	w.hovered = true
	w.step()
	T.eq(w.label.text, "50%")
	T.eq(w.label.visible, true)
	w.open = false
	w.step()
	w.open = true
	w.step()
	T.eq(w.attached, 2)
end)

T.test("one warning per fall, again after a recharge, also when flat, none with 0", function()
	local w = setup()
	w.step()
	T.eq(w.alarms, 0)
	w.cond, w.open = 0.15, true
	w.step()
	T.eq(w.alarms, 0)	-- waits until the PDA is closed
	w.open = false
	w.step()
	w.step()
	T.eq(w.alarms, 1)
	local data = {}
	w.callbacks.save_state(data)
	w.callbacks.load_state(data)
	w.step()
	T.eq(w.alarms, 1)
	w.cond = 1
	w.step()
	w.cond = 0.15
	w.step()
	T.eq(w.alarms, 2)
	w.cond, w.id = 0.04, 8	-- flat: it can drain past the threshold while the PDA is open
	w.step()
	T.eq(w.alarms, 3)
	w.cond, w.threshold, w.id = 0.1, 0, 9
	w.step()
	T.eq(w.alarms, 3)
end)

T.test("a rebuilt PDA window is not asked to detach the old label", function()
	local w = setup()
	w.open = true
	w.step()
	w.attached = 0	-- resolution change: the engine deleted the window and its children
	w.callbacks.on_screen_resolution_changed()
	w.step()
	T.eq(w.attached, 2)
end)

T.test("the PDA closes before an engine that deletes its children rebuilds it: no old label is touched", function()
	local w = setup()
	w.open = true
	w.step()
	w.open = false
	if w.callbacks.actor_on_info_callback then w.callbacks.actor_on_info_callback(nil, "ui_pda_hide") end
	T.eq(w.attached, 0)
	w.attached, w.xml = 0, "pda_one.xml"	-- the engine deleted the window's children
	w.open = true
	w.step()
	T.eq(w.attached, 2)
end)

return T.run()
