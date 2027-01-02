-- The counter (part 13) stands in the line of the active task (part 10), above the filter buttons.
-- Both are placed in different windows: the counter in the PDA window, the line in the tab inside background_static.
local T = require("harness")

local MAIN_X, MAIN_Y = 112, 34					-- pda_16.xml: main
local TAB_X, TAB_Y = MAIN_X - 10, MAIN_Y - 34	-- pda_16.xml: background_static, the tab is at 0, 0 in it
local LINE_X, LINE_Y, LINE_W, LINE_H = 43, 96, 739, 27	-- pda_map_tasks_16.xml: active
local TITLE_LIMIT = 529							-- ui_pda_map_tasks: active_width_counter

local function world(better_tasklist, secret)
	local callbacks, now = {}, 1000
	local w = { callbacks = callbacks, open = true, made = 0, detached = 0 }
	local text = { x = 0, y = 0, w = 360, h = 18, s = "" }
	function text:SetText(s) self.s = s end
	function text:SetTextComplexMode() end
	function text:AdjustWidthToText() self.w = #self.s * 7 end
	function text:GetWidth() return self.w end
	function text:GetHeight() return self.h end
	function text:SetWndSize(v) self.w, self.h = v.x, v.y end
	function text:SetWndPos(v) self.x, self.y = v.x, v.y end
	function text:Show(b) self.shown = b end
	local menu = {
		GetPdaXml = function() return "pda.xml" end, IsShown = function() return w.open end, DetachChild = function() w.detached = w.detached + 1 end,
		GetActiveSection = function() return "eptTasks" end,
	}
	local mod = T.load_script("../../13 Active Task Info/gamedata/scripts/atue_counter", {
		ActorMenu = { get_pda_menu = function() return menu end },
		CScriptXmlInit = function() return { ParseFile = function() end, InitTextWnd = function() w.made = w.made + 1 return text end } end,
		getFS = function() return { exist = function() return better_tasklist end } end,
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		time_global = function() return now end,
		game = { translate_string = function(s) return s:match("[^_]+$"):upper() end },
		atue_journal = { option = function() return true end, get_counts = function() return 13, 0, secret or 0 end },
		RegisterScriptCallback = function(name, f) callbacks[name] = f end,
		pda = {},
	})
	mod.on_game_start()
	callbacks.actor_on_update()
	function w.tick() now = now + 1000 callbacks.actor_on_update() end
	return text, mod, w
end

T.test("counter: in the line of the active task, right of the title, above the filters", function()
	for _, better_tasklist in ipairs({ true, false }) do
		local text = world(better_tasklist)
		T.ok(text.shown)
		local y = MAIN_Y + text.y - TAB_Y
		T.ok(y >= LINE_Y and y + text.h <= LINE_Y + LINE_H, "y " .. y)
		if better_tasklist then
			local x = MAIN_X + text.x - TAB_X
			local plain = #"13 ACTIVE  /  0 COMPLETE" * 7
			T.eq(x + plain, LINE_X + LINE_W)
			T.ok(x >= LINE_X + TITLE_LIMIT, "x " .. x)
		end
	end
end)

T.test("counter: contracts of Immersive Tasks are a third number, the line still ends at the right margin", function()
	for _, better_tasklist in ipairs({ true, false }) do
		local text, mod = world(better_tasklist, 9)
		local plain = "13 ACTIVE  /  9 UNCONFIRMED  /  0 COMPLETE"
		T.eq((text.s:gsub("%%c%[.-%]", "")), plain)
		T.eq(mod.get_width(), #plain * 7)
		T.eq(text.x + #plain * 7, 772)
	end
	T.eq(world(false).x, 602)
end)

T.test("counter: removed as the PDA closes, before an engine that deletes its children rebuilds it", function()
	local _, _, w = world(true)
	w.open = false
	if w.callbacks.actor_on_info_callback then w.callbacks.actor_on_info_callback(nil, "ui_pda_hide") end
	T.eq(w.detached, 1)
	w.tick()
	T.eq(w.made, 1)		-- nothing new on a closed PDA
	w.open = true
	w.tick()
	T.eq(w.made, 2)
end)

return T.run()
