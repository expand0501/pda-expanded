local T = require("harness")

local DIR = "../../12 Task Rules/gamedata/scripts/"

local function setup()
	local w = { money = 0, news = {} }
	local actor = { give_money = function(_, n) w.money = w.money + math.floor(n) end }
	w.news_manager = { relocate_money = function(_, direction, amount) w.news[#w.news + 1] = direction .. " " .. amount end }
	w.pay = function(n)
		actor:give_money(n)
		w.news_manager.relocate_money(actor, "in", n)
	end
	w.reward = T.load_script(DIR .. "better_tasklist_reward", { news_manager = w.news_manager, db = { actor = actor } })
	return w
end

T.test("money and two compensations become one rounded message", function()
	local w = setup()
	local show = w.news_manager.relocate_money
	w.reward.collect(function() w.pay(1230) w.pay(300) w.pay(115) end)
	T.eq(w.money, 1650)
	T.eq(table.concat(w.news, "|"), "in 1650")
	T.eq(w.news_manager.relocate_money, show)
end)

T.test("exact multiple of 50 gets nothing on top", function()
	local w = setup()
	w.reward.collect(function() w.pay(1650) end)
	T.eq(w.money, 1650)
	T.eq(w.news[1], "in 1650")
end)

T.test("fractions: the message equals the money received", function()
	local w = setup()
	w.reward.collect(function() w.pay(1000.6) w.pay(10.7) end)
	T.eq(w.money, 1050)
	T.eq(w.news[1], "in 1050")
end)

T.test("no money: no message, no rounding", function()
	local w = setup()
	w.reward.collect(function() end)
	T.eq(w.money, 0)
	T.eq(#w.news, 0)
end)

T.test("money taken from the player keeps its own message", function()
	local w = setup()
	w.reward.collect(function() w.news_manager.relocate_money(nil, "out", 70) w.pay(20) end)
	T.eq(table.concat(w.news, "|"), "out 70|in 50")
end)

T.test("an error still shows the money and restores the message function", function()
	local w = setup()
	local show = w.news_manager.relocate_money
	local ok = pcall(w.reward.collect, function() w.pay(120) error("x") end)
	T.eq(ok, false)
	T.eq(w.news[1], "in 150")
	T.eq(w.news_manager.relocate_money, show)
end)

T.test("statistics: reward, later compensation and rounding all count as task pay", function()
	local money, cb = 0, {}
	local actor = { money = function() return money end, give_money = function(_, n) money = money + n end }
	local news = { relocate_money = function() end }
	local dialogs = { relocate_money = function(_, n) actor:give_money(n) news.relocate_money(actor, "in", n) end }
	local gs = { increment_statistic = function() end }
	local stats = T.load_script("../../30 Expanded PDA Statistic/gamedata/scripts/socpda_core", {
		db = { actor = actor }, dialogs = dialogs, game_statistics = gs, task = { completed = 1 }, printf = function() end,
		socpda_outcomes = setmetatable({}, { __index = function() return function() end end }),
		RegisterScriptCallback = function(name, fn) cb[name] = fn end,
	})
	stats.on_game_start()
	cb.load_state({ socpda = {} })
	local reward = T.load_script(DIR .. "better_tasklist_reward", { news_manager = news, db = { actor = actor } })
	-- as in game: the exes' task callback and the "tasks_completed" counter fire inside the turn-in
	local tm = { task_info = { t1 = {} } }
	stats.count_task_pay(reward.collect, function()
		cb.actor_on_task_callback(nil, 1, tm, "t1")
		dialogs.relocate_money(actor, 1230)
		gs.increment_statistic("tasks_completed")
	end)
	local m = {}
	cb.save_state(m)
	T.eq(money, 1250)
	T.eq(m.socpda.money.task, 1250)
	T.eq(m.socpda.money.other, nil)
end)

return T.run()
