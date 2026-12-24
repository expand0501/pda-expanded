local T = require("harness")

local function board()
	local stubs, handlers = {}, {}
	stubs.class = function(name)
		stubs[name] = setmetatable({}, { __call = function(_, card) return { card = card } end })
		return function() end
	end
	stubs.RegisterScriptCallback = function(name, fn) handlers[name] = fn end
	T.load_script("../../20 Better Taskboard/gamedata/scripts/ui_pda_taskboard_tab", stubs).on_game_start()
	local cards = {
		a = { reward_value = 100, distance = 900 },
		b = { distance = 200 },
		c = { reward_value = 500 },
		d = { reward_value = 100, distance = 200 },
	}
	local tab = setmetatable({
		backend = {
			get_data = function() return { other = { "a", "b", "c", "d" } } end,
			get_sorted_keys = function() return { "other" } end,
			get_task_card = function(t) cards[t].task_id = t return cards[t] end,
		},
		task_list = { RemoveAll = function() end, AddExistingItem = function() end },
		sort_buttons = {},
	}, { __index = stubs.pda_taskboard_tab })
	local function order()
		local s = ""
		for _, item in ipairs(tab.task_items) do s = s .. item.card.task_id end
		return s
	end
	return tab, order, handlers
end

T.test("default, reward (unknown last), distance (unknown last), equal ones keep their order", function()
	local tab, order = board()
	T.eq(tab:DrawTaskList(), 4)
	T.eq(order(), "abcd")
	tab:OnSortClicked("reward")
	T.eq(order(), "cadb")
	tab:OnSortClicked("distance")
	T.eq(order(), "bdac")
	tab:OnSortClicked("default")
	T.eq(order(), "abcd")
end)
T.test("the order is saved; old saves and unknown values mean default", function()
	local tab, order, h = board()
	tab:OnSortClicked("reward")
	local m = {}
	h.save_state(m)
	T.eq(m.pdax_taskboard_sort, "reward")
	h.load_state({})
	tab:DrawTaskList()
	T.eq(order(), "abcd")
	h.load_state(m)
	tab:DrawTaskList()
	T.eq(order(), "cadb")
	h.load_state({ pdax_taskboard_sort = 5 })
	h.save_state(m)
	T.eq(m.pdax_taskboard_sort, nil)
end)

return T.run()
