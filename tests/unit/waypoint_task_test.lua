-- The placed waypoint (65) and the rest of the mod: real pins, task rules and vanilla task manager, the engine's order of calls
local T = require("harness")
local ID = "task_placeable_waypoint"

local function make()
	local W = { engine = {}, sent = {}, stats = {}, spots = {}, cb = {}, now = 0 }
	local env
	local common = T.permissive("utils_catspaw_common") common.logdiv = ""
	common.get_mcm_or_default_val = function(_, d) return d end
	local actor = { get_task = function(_, id) local t = W.engine[id] return t and t.state == 1 and t or nil end, is_active_task = function() return false end,
		position = function() return {} end }
	local function mk(id)
		local t = { id = id, state = 1 }
		function t:get_id() return id end function t:get_title() return "Placed waypoint" end function t:get_icon_name() return "i" end
		function t:change_map_location(s, o) self.spot, self.obj = s, o end function t:get_map_location() return self.spot end function t:get_map_object_id() return self.obj end
		return t
	end
	local ini = { r_string_ex = function(_, s, k) return nil end, r_float_ex = function(_, s, k) if s == ID and k == "stage_complete" then return 2 end end,
		r_bool_ex = function(_, _, _, d) return d end, r_string_to_condlist = function() end, section_exist = function() return true end }
	local shared = {
		class = function(n) return function() end end, super = function() end, USE_MARSHAL = true, printf = function() end, printe = function(f, a) W.err = (W.err or "") .. "[" .. f:format(a) .. "]" end,
		db = { actor = actor }, device = function() return { precache_frame = 0 } end, task = { completed = 2, fail = 0, in_progress = 1 },
		news_manager = { send_task = function(_, kind) W.sent[#W.sent + 1] = kind end }, game_statistics = { increment_statistic = function(n) W.stats[n] = (W.stats[n] or 0) + 1 end },
		game = { translate_string = function(s) return s end, get_game_time = function() return 0 end }, load_var = function() end, save_var = function() end,
		ini_file = function() return ini end, xr_logic = { pick_section_from_condlist = function() end }, time_global = function() return W.now end,
		alife_storage_manager = { get_state = function() return {} end }, alife_object = function(id) return { id = id, name = function() return "zone" end, online = true, position = { distance_to = function() return 0 end }, clsid = function() return 1 end } end,
		RegisterScriptCallback = function(n, f) W.cb[n] = f end, ui_mcm = false, rawget = rawget, AC_ID = 0, get_speaker = function() end,
		level = { map_add_object_spot = function(id, s) W.spots[id .. s] = true end, map_remove_object_spot = function(id, s) W.spots[id .. s] = nil end, map_has_object_spot = function() return 0 end },
		xr_effects = {}, imt_core = {}, dialogs = {}, treasure_manager = {}, xr_sound = { set_sound_play = function() end },
		task_functor = {}, imt_advance = {}, pdax_task_state = { is_ready = function() return false end, is_real = function(id) return id ~= ID end },
	}
	-- task class: the give_task part of the vanilla object the waypoint needs
	shared.task_objects = { CGeneralTask = function(id) return { id = id, status = "normal", stage = 0, spot = "secondary_task_location", check_task = function() end,
		give_task = function(s) W.engine[id] = mk(id) s.t = W.engine[id] s.status = "selected" s.inited_time = 0
			s.current_target = env.get_current_waypoint() s.t:change_map_location(s.spot, s.current_target) W.sent[#W.sent + 1] = "new" end } end }
	-- luabind class of task_manager
	local tmenv = setmetatable({}, { __index = function(_, k) if shared[k] ~= nil then return shared[k] end return _G[k] end })
	tmenv.class = function(n) return function() end end
	tmenv.class = setmetatable({}, { __call = function(_, n) local C = {} C.__index = C tmenv[n] = setmetatable(C, { __call = function() local o = setmetatable({}, C) o:__init() return o end }) end })
	local f = assert(io.open("reference/anomaly-1.5.3/scripts/task_manager.script", "rb")) local src = f:read("*a") f:close()
	local chunk = assert(loadstring(src, "task_manager")) setfenv(chunk, tmenv) chunk()
	tmenv.task_ini = ini
	shared.task_manager = tmenv
	shared.utils_catspaw_common, shared.placed_waypoint, shared.catsy_paw_mcm = common, false, nil
	shared.catsy_paw_mcm = T.load_script("../../65 Waypoint and Map Pins/gamedata/scripts/catsy_paw_mcm", shared)
	shared.ini_file_ex = function() return { get_sections = function() return {} end, collect_section = function() return {} end } end
	env = T.load_script("../../65 Waypoint and Map Pins/gamedata/scripts/tasks_placeable_waypoints", shared)
	env.placed_waypoint = nil
	env.dotip = function() end
	env.on_game_start()
	W.paw, W.tm = env, tmenv.get_task_manager()
	W.rules = T.load_script("../../12 Task Rules/gamedata/scripts/pdax_tasks", shared)
	-- engine: CGameTaskManager::UpdateTasks -> CGameTask::UpdateState (fail functor first, then complete), then the state callback,
	-- which is bind_stalker_ext.actor_on_task_callback
	function W.frame()
		for id, t in pairs(W.engine) do
			if t.state == 1 then
				local s = tmenv.task_fail(id) and 0 or tmenv.task_complete(id) and 2 or 1
				if s ~= 1 then
					t.state = s
					if s ~= shared.task.fail then shared.news_manager.send_task(actor, "complete", t) end
					tmenv.task_callback(t, s)
				end
			end
		end
	end
	return W
end

T.test("the waypoint is no row of the task list and can't be abandoned", function()
	local w = make()
	w.paw.func_wp_set({ se_obj = { id = 5 } })
	T.eq(#w.rules.collect_tasks(), 0)
	T.eq((w.rules.can_cancel({ id = ID, obj = w.tm.task_info[ID] })), false)
end)

T.test("a removed waypoint sends no \"Task completed\", a reached one does", function()
	local w = make()
	w.paw.func_wp_set({ se_obj = { id = 5 } })
	w.paw.func_wp_del()
	w.frame()
	T.eq(table.concat(w.sent, ","), "new")
	w.paw.func_wp_set({ se_obj = { id = 5, online = true } })
	w.paw.check_waypoint_proximity(5)
	w.frame()
	T.eq(table.concat(w.sent, ","), "new,new,complete")
end)

return T.run()
