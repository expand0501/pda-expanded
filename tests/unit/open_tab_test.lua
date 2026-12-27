-- A page opened by a script moves the tab bar with it (engine: a click on the tab the bar takes for the active one is ignored)
local T = require("harness")

local function world(buttons)
	local w = { section = "eptTasks", id = "eptTasks", asked = 0 }
	local menu
	local tabs = {
		GetButtonById = function(_, id) return buttons[id] and {} or nil end,
		SetActiveTab = function(_, id) assert(buttons[id], "the engine crashes on an unknown tab") if w.id ~= id then w.id = id menu:SetActiveSubdialog(id) end end,
	}
	menu = { GetTabControl = function() return tabs end, GetActiveSection = function() return w.section end,
		SetActiveSubdialog = function(_, id) w.section, w.asked = id, w.asked + 1 end }
	w.click = function(id) tabs:SetActiveTab(id) end
	w.env = T.load_script("../../00 Core/gamedata/scripts/pdax_pda", { ActorMenu = { get_pda_menu = function() return menu end } })
	return w
end

T.test("a page with a tab: shown once, and the old tab answers the next click", function()
	local w = world({ eptTasks = true, eptTaskboard = true })
	w.env.open_tab("eptTaskboard")
	T.eq(w.section, "eptTaskboard") T.eq(w.id, "eptTaskboard") T.eq(w.asked, 1)
	w.click("eptTasks")
	T.eq(w.section, "eptTasks")
end)

T.test("a page without a tab is shown and leaves the bar alone; back again works", function()
	local w = world({ eptTasks = true, eptLauncher = true })
	w.env.open_tab("eptLauncher")
	w.env.open_tab("eptAlmanac")
	T.eq(w.section, "eptAlmanac") T.eq(w.id, "eptLauncher")
	w.env.open_tab("eptLauncher")
	T.eq(w.section, "eptLauncher")
end)

return T.run()
