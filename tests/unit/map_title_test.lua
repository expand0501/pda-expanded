-- The active task above the map (part 10): what it shows, how wide, what a click does
local T = require("harness")

-- one character is 10 units wide
local function widget(x, y, w, h)
	local o = { x = x, y = y, w = w, h = h, shown = true, text = "" }
	function o:SetText(s) self.text = s end
	function o:AdjustWidthToText() self.w = #self.text * 10 end
	function o:GetWidth() return self.w end
	function o:GetHeight() return self.h end
	function o:SetWndSize(v) self.w, self.h = v.x, v.y end
	function o:SetWndPos(v) self.x, self.y = v.x, v.y end
	function o:GetWndPos() return { x = self.x, y = self.y } end
	function o:SetEllipsis() end
	function o:Show(b) self.shown = b end
	function o:InitTexture(s) self.texture = s end
	function o:GetTextureRect()
		local hd = self.texture == "hd_icon"
		return { x1 = 2, y1 = 4, x2 = hd and 254 or 128, y2 = hd and 147 or 75 }
	end
	return o
end

local function vec(x) return { x = x, y = 0, distance_to = function(self, o) return math.abs(self.x - o.x) end } end

local function world(opt)
	local w = { now = 0, panned = {} }
	local task = opt.task and { current_title = opt.task, current_target = 5, get_icon_name = function() return opt.icon or "icon" end }
	local engine_task = { get_title = function() return "engine" end, get_icon_name = function() end }
	local env
	env = {
		CUIScriptWnd = { Update = function() end },
		super = function() end,
		class = function(name)
			local cls = {}
			env[name] = cls
			return function() end
		end,
		CScriptXmlInit = function()
			return {
				ParseFile = function() end, InitWindow = function() end,
				Init3tButton = function() return widget(0, 2, 739, 25) end,
				InitStatic = function() return widget(4, 4, 32, 23) end,
				InitTextWnd = function(_, name) return name == "active_title" and widget(40, 2, 600, 26) or widget(0, 2, 200, 26) end,
			}
		end,
		vector2 = function() return { set = function(_, x, y) return { x = x, y = y } end } end,
		ui_events = {}, time_global = function() return w.now end,
		game = { translate_string = function(s) return s == "st_pmap_metres" and "%s m" or s end },
		pdax_tasks = {
			log_debug = function() end, log_error = function() end,
			get_task_spot = function() return opt.spot end,
			pan_map_to = function(id) w.panned[#w.panned + 1] = id end,
			get_level_id = function(se) return se.level end,
		},
		pdax_task_state = { is_secret = function() return opt.secret end },
		pdax_travel_distance = opt.board ~= false and { to_server_object = function() return 1700 end, text = function(m) return "~" .. m / 1000 .. " km" end },
		atue_journal = opt.counter and { option = function() return true end } or false,
		atue_counter = { get_width = function() return w.counter_width or 165 end },
		hpio_mcm = { get = function() return opt.mode end },
		task_manager = { get_task_manager = function() return { task_info = { t1 = task } } end },
		db = { actor = { get_task = function() return engine_task end, is_active_task = function() return true end, position = function() return vec(0) end } },
		alife_object = function(id) return id and { m_game_vertex_id = 1, level = opt.level or 1, position = vec(240) } end,
		alife = function() return { level_id = function() return 1 end, level_name = function() return "marsh" end } end,
		level = { object_by_id = function() end },
	}
	local mod = T.load_script("../../10 Better Tasklist/gamedata/scripts/ui_pda_map_tasks", env)
	local cls = env.pda_map_tasks_active
	local wnd = setmetatable(widget(43, 96, 739, 27), { __index = cls })
	wnd.Register, wnd.AddCallback = function() end, function() end
	cls.__init(wnd)
	wnd:Sync()
	wnd:Update()
	w.wnd, w.mod = wnd, mod
	return w
end

T.test("title only: picture, title and a click area as long as both", function()
	local w = world({ mode = "title", task = "Noise", spot = 5 })
	local wnd = w.wnd
	T.eq(wnd.title.text, "Noise")
	T.eq(wnd.title.x, 40)
	T.eq(wnd.icon.texture, "icon")
	T.eq(wnd.distance.shown, false)
	T.eq(wnd.btn.w, 40 + 52)
	wnd:OnClick()
	T.eq(w.panned[1], 5)
end)

T.test("an HD picture of ours is shown by its small version", function()
	T.eq(world({ mode = "title", task = "Noise", spot = 5, icon = "hd_icon" }).wnd.icon.texture, "hd_icon_pdax_small")
end)

T.test("distance: metres on this level, level and way on another one, the name alone without Better Taskboard", function()
	T.eq(world({ mode = "distance", task = "Noise", spot = 5 }).wnd.distance.text, "240 m")
	T.eq(world({ mode = "distance", task = "Noise", spot = 5, level = 2 }).wnd.distance.text, "marsh, ~1.7 km")
	T.eq(world({ mode = "distance", task = "Noise", spot = 5, level = 2, board = false }).wnd.distance.text, "marsh")
end)

T.test("no distance for a secret target or one the map doesn't show", function()
	T.eq(world({ mode = "distance", task = "Noise", spot = 5, secret = true }).wnd.distance.shown, false)
	local wnd = world({ mode = "distance", task = "Noise" }).wnd
	T.eq(wnd.distance.shown, false)
	T.eq(wnd.btn.shown, false)
end)

T.test("a long title leaves room for the distance and the counter", function()
	local long = string.rep("x", 100)
	local wnd = world({ mode = "distance", task = long, spot = 5, counter = true }).wnd
	T.eq(wnd.distance.x + wnd.distance.w, 529)
	T.eq(wnd.title.x + wnd.title.w + 10, wnd.distance.x)
	T.eq(world({ mode = "title", task = long, spot = 5 }).wnd.title.w, 699)
end)

T.test("a longer counter shortens the title at once, a shorter one gives the room back", function()
	local w = world({ mode = "title", task = string.rep("x", 100), spot = 5, counter = true })
	T.eq(w.wnd.title.x + w.wnd.title.w, 529)
	w.counter_width = 300
	w.wnd:Update()
	T.eq(w.wnd.title.x + w.wnd.title.w, 739 - 10 - 300)
	w.counter_width = 165
	w.wnd:Update()
	T.eq(w.wnd.title.x + w.wnd.title.w, 529)
end)

T.test("no task: only the text; off: hidden and no work", function()
	local wnd = world({ mode = "title" }).wnd
	T.eq(wnd.title.text, "st_pmap_no_active_task")
	T.eq(wnd.title.x, 4)
	T.eq(wnd.icon.shown, false)
	T.eq(wnd.btn.shown, false)
	wnd = world({ mode = "off", task = "Noise" }).wnd
	T.eq(wnd.shown, false)
	T.eq(wnd.title.text, "")
end)

return T.run()
