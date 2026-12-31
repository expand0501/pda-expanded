local T = require("harness")

local DIR = "../../20 Better Taskboard/gamedata/scripts/"

T.test("async refresh: an NPC gone between two steps is skipped, the others are processed", function()
	local world, events, generated, collected = {}, {}, {}, {}
	local function npc(id)
		return {
			id = function() assert(world[id], "called on a deleted object") return id end,
			section = function() assert(world[id], "called on a deleted object") return "sim_" .. id end,
		}
	end
	for id = 1, 3 do world[id] = npc(id) end
	local env = T.load_script(DIR .. "pda_taskboard_refresh", {
		level = { object_by_id = function(id) return world[id] end },
		CreateTimeEvent = function(_, _, _, fn) events[#events + 1] = fn end,
		axr_task_manager = { generate_available_tasks = function(obj) generated[#generated + 1] = obj:id() end },
		z_taskboard_overrides = { StartOverride = function() end, StopOverride = function() end, PauseOverride = function() end },
	})
	local config = { refresh_speed = "normal" }
	local ctx = {
		debug_stats = {},
		actually_is_sim_lookup = {},
		config = function() return config end,
		now_ms = function() return 0 end,
		debug_mode_enabled = function() return false end,
		get_nearby_npcs = function() return { world[1], world[2], world[3] } end,
		get_prepared_task_data = function(list)
			for _, obj in ipairs(list) do collected[#collected + 1] = obj:id() end
			return {}
		end,
		clear_tasks_details = function() end,
		set_prepared_tasks_data = function() end,
		set_currently_processed_npc_id = function() end,
		get_prepared_tasks_data = function() return {} end,
		remove_already_accepted_tasks = function() end,
		deduplicate_tasks_by_id = function(d) return d end,
		get_sorted_keys = function() return {} end,
		sort_fetch_tasks = function() end,
		remove_blacklisted_tasks = function() end,
		reward_cache_counts = function() return 0, 0 end,
		task_count = function() return 0 end,
		table_count = function() return 0 end,
	}
	local done, failed
	env.refresh_tasks_async(ctx, function() done = true end, function(e) failed = e end)
	local function step() table.remove(events, 1)() end
	step()	-- nearby
	step()	-- generate NPC 1
	world[2] = nil
	while events[1] do step() end
	T.eq(failed, nil)
	T.eq(done, true)
	T.eq(table.concat(generated, ","), "1,3")
	T.eq(table.concat(collected, ","), "1,3")
end)

T.test("taskboard key: opens only with a free HUD, always closes", function()
	local free, alive, shown, opened, typing = true, true, false, 0, false
	local stubs = { DIK_keys = { DIK_J = 36 } }
	stubs.class = function(name) stubs[name] = {} return function() end end
	local menu = {
		IsShown = function() return shown end,
		ShowDialog = function() opened = opened + 1 shown = true end,
		HideDialog = function() shown = false end,
	}
	stubs.ActorMenu = { get_pda_menu = function() return menu end }
	stubs.get_console_cmd = function() return false end
	stubs.db = { actor = { item_in_slot = function() return {} end, alive = function() return alive end } }
	stubs.actor_menu = { is_hud_free = function() return free end }
	stubs.pda_taskboard = { config = { taskboard_key = 36 } }
	stubs.pdax_pda = { is_typing = function() return typing end, open_tab = function() end }
	local env = T.load_script(DIR .. "ui_pda_taskboard_tab", stubs)
	free = false
	env.on_key_release(36)
	free, alive = true, false
	env.on_key_release(36)
	T.eq(opened, 0)
	alive = true
	env.on_key_release(36)
	T.eq(opened, 1)
	free, typing = false, true	-- a letter in the name of a pin
	env.on_key_release(36)
	T.eq(shown, true)
	typing = false	-- the open PDA itself makes the HUD busy
	env.on_key_release(36)
	T.eq(shown, false)
end)

T.test("taskboard key: still registered after Fatal Error removed it at game start", function()
	local callbacks = {}
	local stubs = {
		RegisterScriptCallback = function(name, fn)
			callbacks[name] = callbacks[name] or {}
			callbacks[name][fn] = true
		end,
	}
	stubs.class = function(name) stubs[name] = {} return function() end end
	local env = T.load_script(DIR .. "ui_pda_taskboard_tab", stubs)
	env.on_game_start()
	callbacks.on_key_release[env.on_key_release] = nil	-- zzzzzzzzzz_fatal_error_overrides.on_game_start
	for fn in pairs(callbacks.actor_on_first_update or {}) do fn() end
	T.eq(callbacks.on_key_release[env.on_key_release], true)
end)

return T.run()
