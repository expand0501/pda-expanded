local T = require("harness")

-- Zone news with every sound setting on default: which theme plays after dynamic_news_helper.send_tip
local function run(result, sound, icon_by, settings)
	local themes, loaded = {}, nil
	local mods = {
		dynamic_news_helper = { send_tip = function() return result end },
		xr_sound = { set_sound_play = function(_, theme) themes[#themes + 1] = theme end },
		utils_obj = { play_sound = function() end },
		news_manager = { send_task = function() end, send_tip = function() end, send_treasure = function() end },
	}
	local stubs = { AC_ID = 0, ui_mcm = { get = function(path) return (settings or {})[path] end }, db = { actor = {} }, time_global = function() return 0 end,
		RegisterScriptCallback = function(name, f) if name == "actor_on_first_update" then loaded = f end end, _G = mods }
	for k, v in pairs(mods) do stubs[k] = v end
	T.load_script("../../50 Expanded Notification Sounds/gamedata/scripts/zzz_pda_notif_sounds", stubs).on_game_start()
	loaded()
	mods.dynamic_news_helper.send_tip("text", "header", 0, 10, "icon", sound, icon_by)
	return table.concat(themes, ",")
end

T.test("UDE's NPC messages play the game's tip sound on default settings", function()
	T.eq(run(true, "news", "npc"), "pda_tips")
end)

-- 2.14.4: silent when another mod's wrapper around the helper returned nothing
T.test("a wrapper of another mod that loses the return value doesn't silence the news", function()
	T.eq(run(nil, "news", "npc"), "pda_tips")
	T.eq(run(nil, "beep_1", "gr"), "pda_beep_1")
end)

T.test("cancelled news and news without a sound stay silent", function()
	T.eq(run(false, "news", "npc"), "")
	T.eq(run(true, "no_sound", "gr"), "")
end)

T.test("deaths and replies: silent by default, a sound when switched on", function()
	local on = { ["pdax/pda_notif_sounds/pdans_news/news_deaths_snd"] = "default" }
	T.eq(run(true, "no_sound", "gr", on), "pda_tips")
	T.eq(run(false, "no_sound", "gr", on), "")
	on["pdax/pda_notif_sounds/pdans_general/enabled"] = false
	T.eq(run(true, "no_sound", "gr", on), "")
end)

return T.run()
