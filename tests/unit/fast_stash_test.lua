local T = require("harness")

-- stashes: id = game vertex; vertex(65535) crashes the game, here it is an error
local function setup(stashes)
	local on_load, vars, picked, xr, caches = nil, {}, {}, {}, {}
	for id in pairs(stashes) do caches[id] = false end
	local graph = { vertex = function(_, id)
		if id == 65535 then error("vertex(65535)") end
		return { level_id = function() return id end }
	end }
	local function object(id)
		return stashes[id] and { clsid = function() return 5 end, m_game_vertex_id = stashes[id] }
	end
	T.load_script("../../20 Better Taskboard/gamedata/scripts/z_taskboard_fast_stash", {
		RegisterScriptCallback = function(_, f) on_load = f end,
		CreateTimeEvent = function() end, tasks_stash = false, task_manager = false, blacklist_helper = false, pda_taskboard = false,
		xr_effects = xr, db = { actor = {} }, clsid = { inventory_box_s = 5 }, printf = function() end, printe = function() end, printdbg = false,
		game_graph = function() return graph end, level = { name = function() return "level_9" end },
		alife = function() return { level_name = function(_, id) return "level_" .. id end } end,
		alife_object = object,
		-- vanilla's box_in_valid_map asks the graph without a check
		treasure_manager = { caches = caches, box_in_valid_map = function(id) graph:vertex(object(id).m_game_vertex_id) return true end },
		load_var = function(_, k) return vars[k] end, save_var = function(_, k, v) vars[k] = v if type(v) == "table" then picked[#picked + 1] = v end end,
	}).on_game_start()
	on_load()
	return xr, picked
end

T.test("a stash without a place on the map is never picked and doesn't crash the game", function()
	for _ = 1, 20 do
		local xr, picked = setup({ [10] = 65535, [11] = 3, [12] = 65535 })
		xr.drx_sl_create_quest_stash(nil, nil, { "task", "1" })
		T.eq(#picked, 1)
		T.eq(picked[1].target_id, 11)
		T.eq(picked[1].lvl_target, "level_3")
	end
end)

T.test("only stashes without a place: no quest target, no error", function()
	local xr, picked = setup({ [10] = 65535 })
	xr.drx_sl_create_quest_stash(nil, nil, { "task", "1" })
	T.eq(#picked, 0)
end)

return T.run()
