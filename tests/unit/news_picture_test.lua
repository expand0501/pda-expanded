local T = require("harness")

-- The notification picture: stretched (whole) or left in the engine's cover mode
local function shown(tex_w, tex_h, box_w, box_h, cover)
	local callback, whole
	T.load_script("../../00 Core/gamedata/scripts/pdax_news_items", {
		news_manager = { relocate_item = function() end },
		RegisterScriptCallback = function(_, f) callback = f end,
	}).on_game_start()
	callback({}, nil, nil, nil, {
		GetCoverTexture = function() return cover ~= false end,
		GetTextureRect = function() return { x1 = 10, y1 = 20, x2 = 10 + tex_w, y2 = 20 + tex_h } end,
		GetWidth = function() return box_w end,
		GetHeight = function() return box_h end,
		SetStretchTexture = function(_, on) whole = on end,
	})
	return whole == true
end

T.test("wide pictures are shown whole on 16:9, portraits keep the engine's crop", function()
	local h = 58
	local w = h * (83 / 47) * .75 -- the box of part 07 in UI units at 16:9
	T.eq(shown(252, 143, w, h), true)
	T.eq(shown(128, 128, w, h), false)
end)

T.test("nothing is changed where the engine doesn't crop, or without a texture rect", function()
	T.eq(shown(252, 143, 41, 29, false), false)
	T.eq(shown(0, 0, 41, 29), false)
end)

-- 2.5.5: a given-away item had only the game's "Item lost" picture
T.test("received and given items get their icon, dialog messages don't", function()
	local callback, asked, talking
	local news = { relocate_item = function() callback({}, nil, nil, nil, {}) end }
	T.load_script("../../00 Core/gamedata/scripts/pdax_news_items", {
		news_manager = news,
		db = { actor = { is_talking = function() return talking end } },
		ini_sys = { section_exist = function(_, sec) asked = sec return false end },
		RegisterScriptCallback = function(_, f) callback = f end,
	}).on_game_start()
	local function sent(kind)
		asked = nil
		news.relocate_item(nil, kind, "bread")
		return asked
	end
	T.eq(sent("in"), "bread")
	T.eq(sent("out"), "bread")
	talking = true
	T.eq(sent("out"), nil)
end)

T.test("an error of the game's function goes on, and the next message doesn't get that item", function()
	local callback, asked
	local news = { relocate_item = function() error("broken", 0) end }
	T.load_script("../../00 Core/gamedata/scripts/pdax_news_items", {
		news_manager = news,
		db = { actor = { is_talking = function() return false end } },
		ini_sys = { section_exist = function(_, sec) asked = sec return false end },
		RegisterScriptCallback = function(_, f) callback = f end,
	}).on_game_start()
	local ok, err = pcall(news.relocate_item, nil, "in", "bread")
	T.eq(ok, false)
	T.eq(err, "broken")
	callback({}, nil, nil, nil, {})
	T.eq(asked, nil)
end)

T.test("an item with a rendered picture shows it whole, without the icon; others get the icon", function()
	local callback, asked, texture, whole, mark
	local function xml()
		return { ParseFile = function() end, InitStatic = function()
			local function nop() end
			return { InitTexture = function(_, t) mark = t end, SetStretchTexture = nop, SetWndPos = nop, SetWndSize = nop }
		end }
	end
	local icon = {
		GetWndPos = function() return { x = 5, y = 5 } end,
		InitTexture = function(_, name) texture = name end,
		GetCoverTexture = function() return true end,
		GetTextureRect = function() return { x1 = 2, y1 = 2, x2 = 254, y2 = 145 } end,
		GetWidth = function() return 77 end,
		GetHeight = function() return 58 end,
		SetStretchTexture = function(_, on) whole = on end,
	}
	local news = { relocate_item = function() callback({}, nil, nil, nil, icon) end }
	T.load_script("../../00 Core/gamedata/scripts/pdax_news_items", {
		news_manager = news,
		zzz_quest_item_pictures = { texture = function(sec) return sec == "vodka" and "qip_vodka" or nil end },
		db = { actor = { is_talking = function() return false end } },
		ini_sys = {
			section_exist = function(_, sec) asked = sec return false end,
			r_string_ex = function(_, sec, key) return sec == "vodka_scope" and key == "parent_section" and "vodka" or nil end,
		},
		utils_xml = false,
		CScriptXmlInit = xml,
		vector2 = function() return { set = function(self) return self end } end,
		RegisterScriptCallback = function(_, f) callback = f end,
	}).on_game_start()
	news.relocate_item(nil, "out", "vodka_scope") -- a variant shows its base item
	T.eq(texture, "qip_vodka")
	T.eq(asked, nil)
	T.eq(mark, "pdax_news_mark_out")
	texture = nil
	news.relocate_item(nil, "in", "vodka")
	T.eq(mark, "pdax_news_mark_in")
	T.eq(texture, "qip_vodka")
	T.eq(whole, true)
	T.eq(asked, nil)
	texture = nil
	news.relocate_item(nil, "out", "bread")
	T.eq(texture, nil)
	T.eq(asked, "bread")
end)

T.test("without a rendered picture: background by item type, shadows under the icon", function()
	local kinds = { wpn_pm = "w_pistol", outfit = "o_heavy", drug = "i_medical", tool = "i_tool", bread = "i_food" } -- nokind: none
	local callback, bg
	local drawn = {}
	local function vec() return { set = function(self, a, b) self.x, self.y = a, b return self end } end
	local icon = {
		InitTexture = function(_, name) bg = name end,
		SetStretchTexture = function() end,
		GetWndPos = function() return { x = 5, y = 5 } end,
		GetWidth = function() return 77 end,
		GetHeight = function() return 58 end,
	}
	local news = { relocate_item = function() callback({}, nil, nil, nil, icon) end }
	T.load_script("../../00 Core/gamedata/scripts/pdax_news_items", {
		news_manager = news,
		zzz_quest_item_pictures = false, -- part 02 not installed
		db = { actor = { is_talking = function() return false end } },
		ini_sys = {
			section_exist = function() return true end,
			r_string_ex = function(_, sec) return kinds[sec] end,
			r_float_ex = function() return 1 end,
		},
		utils_xml = { screen_ratio = function() return .75 end, get_icons_texture = function() return "icons" end },
		vector2 = vec,
		Frect = function() return { set = function(self) return self end } end,
		GetARGB = function(a, r, g, b) return a .. "," .. r .. "," .. g .. "," .. b end,
		CScriptXmlInit = function()
			return { ParseFile = function() end, InitStatic = function()
				local st = {}
				drawn[#drawn + 1] = st
				st.InitTexture = function(_, t) st.texture = t end
				st.SetTextureRect = function() end
				st.SetStretchTexture = function() end
				st.SetWndPos = function(_, p) st.pos = p end
				st.SetWndSize = function() end
				st.SetTextureColor = function(_, c) st.color = c end
				return st
			end }
		end,
		RegisterScriptCallback = function(_, f) callback = f end,
	}).on_game_start()
	local want = { wpn_pm = "weapon", outfit = "outfit", drug = "medicine", tool = "tool", bread = "other", nokind = "other" }
	for sec, name in pairs(want) do
		news.relocate_item(nil, "in", sec)
		T.eq(bg, "pdax_news_bg_" .. name)
	end
	T.eq(#drawn, 24) -- oval, hard shadow, icon, mark
	T.eq(drawn[1].texture, "pdax_news_shadow")
	T.eq(drawn[1].pos.x >= 5 and drawn[1].pos.y >= 5, true) -- not past the picture's edge
	T.eq(drawn[4].texture, "pdax_news_mark_in")
	T.eq(drawn[2].color, "255,0,0,0")
	T.eq(drawn[3].color, nil)
	T.eq(drawn[2].pos.x > drawn[3].pos.x and drawn[2].pos.y > drawn[3].pos.y, true)
end)

T.test("dialog messages show the rendered picture; the real actor is back afterwards, also after an error", function()
	local sent, broken
	local actor = {
		is_talking = function() return true end,
		give_talk_message2 = function(self, ...) sent = { self, ... } end,
	}
	local db = { actor = actor }
	local news = { relocate_item = function(_, _, item, amount)
		if broken then error("broken") end
		if db.actor:is_talking() then
			db.actor:give_talk_message2("caption", item .. (amount or ""), "game_picture", "iconed_answer_item")
		end
	end }
	T.load_script("../../00 Core/gamedata/scripts/pdax_news_items", {
		news_manager = news,
		zzz_quest_item_pictures = { texture = function(sec) return sec == "vodka" and "qip_vodka" or nil end },
		db = db,
		ini_sys = { r_string_ex = function() end },
		printf = function() end,
		RegisterScriptCallback = function() end,
	}).on_game_start()
	news.relocate_item(actor, "out", "vodka", 3)
	T.eq(sent[1] == actor, true)
	T.eq(sent[2], "caption")
	T.eq(sent[3], "vodka3")
	T.eq(sent[4], "qip_vodka")
	T.eq(sent[5], "iconed_answer_item")
	T.eq(db.actor == actor, true)
	news.relocate_item(actor, "in", "bread")
	T.eq(sent[4], "game_picture")
	broken = true
	news.relocate_item(actor, "in", "vodka")
	T.eq(db.actor == actor, true)
end)

return T.run()
