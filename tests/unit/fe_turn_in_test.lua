local T = require("harness")

T.test("turning in from the PDA: every model except the h1930 and one marked by PDA Rebalance, not without a PDA", function()
	local section, marked
	local env = T.load_script("../../80 FE PDA App Access/gamedata/scripts/expand_fe_pda_app_access", {
		db = { actor = { item_in_slot = function(_, slot)
			T.eq(slot, 8)
			return section and { section = function() return section end } or nil
		end } },
		ini_sys = { r_bool_ex = function(_, sec, key) return key == "pdax_no_turn_in" and sec == marked end },
	})
	T.eq(env.can_report(), false)
	section = "device_pda_0"
	T.eq(env.can_report(), false)
	for _, name in ipairs({ "1", "2", "3", "4", "getac", "milspec", "new" }) do
		section = "device_pda_" .. name
		T.eq(env.can_report(), true, name)
	end
	marked = "device_pda_new"
	T.eq(env.can_report(), false, "Kulon with PDA Rebalance")
end)

T.test("Interactive 3D PDA's own script finds its mark and leaves Fatal Error's Network limit alone", function()
	local callbacks, fe_check = {}, function() return "not available" end
	local pda = { set_active_subdialog = fe_check }
	local env = T.load_script("../../80 FE PDA App Access/gamedata/scripts/expand_fe_pda_app_access", {
		pda = pda,
		RegisterScriptCallback = function(name, f)
			callbacks[name] = callbacks[name] or {}
			table.insert(callbacks[name], f)
		end,
	})
	env.on_game_start()
	for _, f in ipairs(callbacks.on_game_load) do f() end
	-- zzzzzzzzzzz_pda_inter_fe_tier.script (2.2), install_override, at actor_on_first_update
	if not pda.__pdax_fe_tier then pda.set_active_subdialog = function() return "network" end end
	T.eq(pda.set_active_subdialog, fe_check)
end)

return T.run()
