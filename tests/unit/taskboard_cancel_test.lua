-- The "Cancel task" category of the board (part 20), only without Better Tasklist
local T = require("harness")

local function load(tasklist, can)
	local now, cancelled = 1000, {}
	local env = T.load_script("../../20 Better Taskboard/gamedata/scripts/pdax_taskboard_cancel", {
		getFS = function() return { exist = function() return tasklist end } end,
		time_global = function() return now end,
		pdax_tasks = {
			collect_tasks = function() return { { id = "a" }, { id = "story" } } end,
			can_cancel = function(t) return t.id ~= "story" end,
			cancel = function(id) cancelled[#cancelled + 1] = id return can ~= false end,
		},
	})
	return env, cancelled, function(ms) now = now + ms end
end

local function ids(list)
	local s = {}
	for _, t in ipairs(list) do s[#s + 1] = t.id end
	return table.concat(s, ",")
end

T.test("tasks the giver would cancel, none with Better Tasklist", function()
	T.eq(ids(load(false).list()), "a")
	T.eq(ids(load(true).list()), "")
end)

T.test("a cancelled task leaves the list at once, and returns if the engine never fails it", function()
	local env, cancelled, wait = load(false)
	T.eq(env.cancel("a"), true)
	T.eq(cancelled[1], "a")
	T.eq(ids(env.list()), "")
	wait(5000)
	T.eq(ids(env.list()), "a")
end)

T.test("a refused cancel changes nothing", function()
	local env = load(false, false)
	T.eq(env.cancel("a"), false)
	T.eq(ids(env.list()), "a")
end)

T.test("window: a click asks first; Back cancels nothing, Yes cancels the asked task once", function()
	local stubs, done = {}, {}
	stubs.class = function(name) stubs[name] = {} return function() end end
	stubs.pdax_taskboard_cancel = { cancel = function(id) done[#done + 1] = id return true end }
	stubs.strformat = string.format
	stubs.game = { translate_string = function(id) return id end }
	T.load_script("../../20 Better Taskboard/gamedata/scripts/ui_pda_taskboard_tab", stubs)
	local item = { task_info = { id = "a" }, card = { task_id = "a", title = "A" } }
	local tab = setmetatable({
		current_category = "cancel_tasks",
		cancel_confirm = { Show = function() end }, cancel_confirm_text = { SetText = function() end },
		HoveredTaskItem = function() return item end, InfoIconHovered = function() return false end,
		HideDetailsPopup = function() end, DrawCategoryList = function() end, RefreshTaskList = function() end,
	}, { __index = stubs.pda_taskboard_tab })
	tab:OnTaskClicked()
	T.eq(tab.confirm_id, "a")
	tab:HideCancelConfirm()
	tab:OnCancelConfirmYes()
	T.eq(#done, 0)
	tab:OnTaskClicked()
	tab:OnCancelConfirmYes()
	tab:OnCancelConfirmYes()
	T.eq(#done, 1)
	T.eq(done[1], "a")
end)

T.test("the board redraws when the tasks to cancel differ from the row it drew, not otherwise", function()
	local stubs, tasks, rows, draws = {}, {}, {}, 0
	stubs.class = function(name) stubs[name] = setmetatable({}, { __call = function(_, category) return { category_name = category } end }) return function() end end
	stubs.pdax_taskboard_cancel = { list = function() return tasks end }
	T.load_script("../../20 Better Taskboard/gamedata/scripts/ui_pda_taskboard_tab", stubs)
	local tab = setmetatable({
		backend = { get_data = function() return {} end, get_sorted_keys = function() return {} end },
		category_list = { RemoveAll = function() rows, draws = {}, draws + 1 end, AddExistingItem = function(_, item) rows[item.category_name] = true end },
		cancel_list = { RemoveAll = function() end, AddExistingItem = function(_, item) rows[item.category_name] = "bottom" end },
		RefreshTaskList = function() end,
	}, { __index = stubs.pda_taskboard_tab })
	tab:SyncCancel()
	T.eq(draws, 0)
	tasks = { { id = "a" } }
	tab:SyncCancel()
	tab:SyncCancel()
	T.eq(draws, 1)
	T.eq(rows.cancel_tasks, "bottom")
	tasks = {}
	tab:DrawCategoryList() -- as after Yes
	tasks = { { id = "a" } } -- the same task taken again
	tab:SyncCancel()
	T.eq(rows.cancel_tasks, "bottom")
end)

T.test("the card of a task shows its giver and the level of its target, neither when unknown", function()
	local person = { id = 7, character_name = function() return "Wolf" end, community = function() return "stalker" end, character_icon = function() return "face" end }
	local function card(giver, target)
		local env = T.load_script("../../20 Better Taskboard/gamedata/scripts/pdax_taskboard_cancel", {
			game = { translate_string = function(id) return id end },
			pdax_task_state = { get_person = function() return giver end, is_secret = function() return false end },
			pdax_task_giver = { get_giver_id = function() return 7 end },
			pdax_tasks = { get_level_id = function() return 1 end },
			level = { object_by_id = function() return nil end },
			alife_object = function() return target end,
			alife = function() return { level_name = function() return "l01_escape" end } end,
		})
		return env.card({ id = "a", obj = { current_target = 5 }, game_task = { get_title = function() return "T" end, get_icon_name = function() return "i" end } })
	end
	local c = card(person, { m_game_vertex_id = 3 })
	T.eq(c.npc_name, "Wolf")
	T.eq(c.npc_icon, "face")
	T.eq(c.body, "st_location l01_escape")
	c = card(nil, { m_game_vertex_id = 65535 })
	T.eq(c.npc_name, "")
	T.eq(c.body, nil)
end)

return T.run()
