-- Offline tests for the Turn in rules with Immersive Tasks: tasks it covers can be reported from the PDA at any time
-- (pdax_tasks.can_turn_in / turn_in / is_remote_report; tools\lua-test.ps1 -Mod pda-expanded).
local T = require("harness")

local DIR = "../../12 Task Rules/gamedata/scripts/"

-- imt = what imt_core says: nil = mod not installed, otherwise { mode = "on" / "off" / nil, verdict = "ok" / "early" }
local function setup(imt, stage, giver_alive)
	local w = { completed = {}, reported = {} }
	local obj = { stage = stage, status = "normal", task_giver_id = 5, on_complete = {} }
	local env = {
		db = { actor = { get_task = function() return {} end } },
		task_manager = {
			task_ini = { r_string_ex = function() return nil end, r_float_ex = function() return nil end },
			get_task_manager = function()
				return { task_info = { a = obj }, set_task_completed = function(_, id) w.completed[#w.completed + 1] = id end }
			end,
		},
		alife_object = function() return { alive = function() return giver_alive ~= false end } end,
		printf = function() end,
	}
	if imt then
		env.imt_core = {
			remote_mode = function(id) return id == "a" and imt.mode or nil end,
			report_remote = function(id)
				w.reported[#w.reported + 1] = id
				return imt.verdict, { text = "answer_" .. tostring(imt.verdict), name = "Wolf" }
			end,
		}
	end
	w.env = T.load_script(DIR .. "pdax_tasks", env)
	w.task = function() return w.env.get_task("a") end
	return w
end

T.test("without Immersive Tasks nothing changes: only a finished task can be turned in", function()
	local w = setup(nil, 0)
	local ok, reason = w.env.can_turn_in(w.task())
	T.eq(ok, false)
	T.eq(reason, "stage 0 ~= 254")
	T.eq(w.env.is_remote_report(w.task()), false)
	w = setup(nil, 254)
	T.eq(w.env.can_turn_in(w.task()), true)
	T.eq(w.env.turn_in("a"), true)
	T.eq(table.concat(w.completed, ","), "a")
end)

T.test("a task Immersive Tasks does not cover keeps the stage rule", function()
	local w = setup({ mode = nil }, 0)
	T.eq(w.env.can_turn_in(w.task()), false)
	T.eq(w.env.is_remote_report(w.task()), false)
end)

T.test("covered, remote report on: can be turned in from the start, also at stage 0", function()
	for _, stage in ipairs({ 0, 1, 254 }) do
		local w = setup({ mode = "on", verdict = "ok" }, stage)
		local ok, reason = w.env.can_turn_in(w.task())
		T.eq(ok, true, "stage " .. stage)
		T.eq(reason, "ok")
		T.eq(w.env.is_remote_report(w.task()), true)
	end
end)

T.test("covered, remote report off: only in person", function()
	local w = setup({ mode = "off" }, 0)
	local ok, reason = w.env.can_turn_in(w.task())
	T.eq(ok, false)
	T.eq(reason, "imt_in_person")
	T.eq(w.env.is_remote_report(w.task()), false)
	local done = w.env.turn_in("a")
	T.eq(done, false)
	T.eq(#w.reported, 0)
	T.eq(#w.completed, 0)
end)

T.test("covered, dead giver: the old rule still applies", function()
	local w = setup({ mode = "on", verdict = "ok" }, 0, false)
	local ok, reason = w.env.can_turn_in(w.task())
	T.eq(ok, false)
	T.eq(reason, "giver_dead")
end)

T.test("covered: the report goes through Immersive Tasks, which completes the task; the answer is returned", function()
	local w = setup({ mode = "on", verdict = "ok" }, 0)
	local done, answer = w.env.turn_in("a")
	T.eq(done, true)
	T.eq(answer.text, "answer_ok")
	T.eq(table.concat(w.reported, ","), "a")
	T.eq(#w.completed, 0, "the game's completion is Immersive Tasks' own call, not repeated here")
end)

T.test("covered, too early: the giver's refusal comes back, nothing is completed", function()
	local w = setup({ mode = "on", verdict = "early" }, 0)
	local done, answer = w.env.turn_in("a")
	T.eq(done, false)
	T.eq(answer.text, "answer_early")
	T.eq(#w.completed, 0)
end)

T.test("covered, task gone while reporting: no success", function()
	local w = setup({ mode = "on", verdict = nil }, 0)
	local done, answer = w.env.turn_in("a")
	T.eq(done, false)
	T.ok(answer)
end)

return T.run()
