local T = require("harness")

T.test("turning in from the PDA: every model except the h1930, not without a PDA", function()
	local section
	local env = T.load_script("../../80 FE PDA App Access/gamedata/scripts/expand_fe_pda_app_access", {
		db = { actor = { item_in_slot = function(_, slot)
			T.eq(slot, 8)
			return section and { section = function() return section end } or nil
		end } },
	})
	T.eq(env.can_report(), false)
	section = "device_pda_0"
	T.eq(env.can_report(), false)
	for _, name in ipairs({ "1", "2", "3", "4", "getac", "milspec", "new" }) do
		section = "device_pda_" .. name
		T.eq(env.can_report(), true, name)
	end
end)

return T.run()
