-- MCM tooltips stand above the mouse cursor (3.3.1: the arrow covered the first words)
local T = require("harness")

local function place(tip, height, size, menu, pda)
	local pos
	local utils_ui = { UIHint = { Update = function(self, txt)
		self.txt = txt
		pos = { x = 100, y = 768 - tip < height and math.max(tip - height, 0) or tip }		-- utils_xml.sync_cursor
	end } }
	local in_menu
	local mod = T.load_script("../../00 Core/gamedata/scripts/pdax_tooltips", {
		utils_ui = utils_ui, GetCursorPosition = function() return { x = 100, y = tip } end,
		getFS = function() return { exist = function() return size end } end,
		ini_file = function() return { r_float_ex = function() return size end } end,
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		db = { actor = pda ~= nil and {} or nil },
		ActorMenu = { get_pda_menu = function() return { IsShown = function() return pda end } end },
		RegisterScriptCallback = function(_, f) in_menu = f end,
	})
	if menu then mod.watch_menu() in_menu() end
	mod.on_game_start()
	utils_ui.UIHint.Update({ dialog = {
		GetWndPos = function() return pos end, GetHeight = function() return height end, SetWndPos = function(_, p) pos = p end,
	} }, "text")
	return pos.y
end

T.test("above the arrow, whatever its size", function()
	T.eq(place(200, 90), 110)
	T.eq(place(200, 90, 40), 110)
	T.eq(place(700, 90, 32), 610)
end)

T.test("menu and game: moved once", function()
	T.eq(place(200, 90, 32, true), 110)
end)

T.test("no room above: below the arrow, by the size of the installed cursor", function()
	T.eq(place(60, 90), 86)
	T.eq(place(60, 90, 32), 92)
	T.eq(place(60, 90, 40), 100)
end)

T.test("a box that fits on neither side stays on the screen", function()
	T.eq(place(400, 440, 32), 328)
end)

T.test("in the PDA the box stays below the upper edge of its screen", function()
	T.eq(place(120, 90, 32, false, true), 152)
	T.eq(place(130, 90, 32, false, true), 40)
	T.eq(place(120, 90, 32, false, false), 30)
end)

return T.run()
