local T = require("harness")

-- After 2.12.0: the fifth line of a card was drawn over the reward. The fake label follows the engine: colour codes
-- have no width, empty lines take no space, wrapping at the box width.
local BIG, SMALL = { w = 6, h = 17 }, { w = 5, h = 14 }
local STR = {
	st_location = "Location:", st_pdax_tb_have = "You have:", st_pdax_tb_stashes = "in stashes:", st_pdax_tb_here = "here",
	st_fetch_count_have = "%$clr_txtYou have %$clr_numberx$count %$clr_txtin your inventory.",
	st_fetch_count_in_stashes = "%$clr_txtYou have %$clr_numberx$count %$clr_txtin nearby stashes.",
}
local W = "%c[255,238,238,238]"

local function strip(s) return (s:gsub("%%c%[[^%]]+%]", "")) end

local function label(text_box_h)
	local L = { w = 236, h = text_box_h or 90, font = BIG, text = "" }
	function L:GetText() return self.text end
	function L:SetText(s) self.text = s end
	function L:GetFont() return self.font end
	function L:SetFont(f) self.font = f end
	function L:GetWidth() return self.w end
	function L:GetHeight() return self.h end
	function L:SetWndSize(v) self.w, self.h = v.x, v.y end
	function L:SetTextComplexMode() end
	function L:AdjustWidthToText() self.w = #strip(self.text) * self.font.w end
	function L:AdjustHeightToText()
		local n = 0
		for line in strip(self.text):gsub("\\n", "\n"):gmatch("[^\n]+") do n = n + math.ceil(#line * self.font.w / self.w) end
		self.h = n * self.font.h
	end
	return L
end

local env = T.load_script("../../20 Better Taskboard/gamedata/scripts/pdax_card_text", {
	game = { translate_string = function(s) return STR[s] or s end },
	vector2 = function() return { set = function(self, x, y) self.x, self.y = x, y return self end } end,
	GetFontLetterica16Russian = function() return SMALL end,
	pdax_travel_distance = { text = function(m, place) if place == "level" then return nil end return place and "here" or "~" .. m .. " km" end },
})

local function draw(text, card, row)
	row = row or { text_details = label() }
	env.set(row, card or {}, text)
	local d = row.text_details
	T.eq(d.w, 236) T.eq(d.h, 90)
	d:AdjustHeightToText()
	T.ok(d.h <= 90.5, "too tall: " .. d.h)
	d.h = 90
	return strip(d.text), d, row
end

local BETRAYAL = "\\nCold-blooded Betrayal:\\nNAME: Sanek Dummy\\nFaction: Renegade\\nLocation: Great Swamps\\nIntercept an item: Bracelet"

T.test("five lines fit as they are, with the distance", function()
	local text, d = draw(BETRAYAL, { distance = 1.3 })
	T.eq(text, "Cold-blooded Betrayal\\nNAME: Sanek Dummy\\nFaction: Renegade\\nLocation: Great Swamps (~1.3 km)\\nIntercept an item: Bracelet")
	T.eq(d.font, BIG)
	T.ok(d.text:find("NAME: %c[255,185,188,188]Sanek Dummy", 1, true))
end)
T.test("own level, and no distance", function()
	T.ok(draw("\\nT:\\nLocation: Cordon", { distance = 0, distance_place = "near" }):find("Cordon (here)", 1, true))
	T.eq(draw("\\nT:\\nLocation: Cordon"), "T\\nLocation: Cordon")
	T.eq(draw("\\nT:\\nMore", { distance = 2, target_level = "Meadow" }), "T\\nLocation: Meadow (~2 km)\\nMore")
	T.eq(draw("T", { distance = 0, distance_place = "level", target_level = "Meadow" }), "T\\nLocation: Meadow")
	T.eq(draw("T", { distance = 0, distance_place = "near", target_level = "Meadow" }), "T\\nLocation: Meadow (here)")
end)
local FETCH = "\\nFind it:\\nBattery (x2)\\n" .. W .. "You have %c[255,1,1,1]x1 " .. W .. "in your inventory.\\n" .. W .. "You have %c[255,1,1,1]x1 " .. W .. "in nearby stashes."
T.test("the two count lines become one, green when both together are enough", function()
	local text, d = draw(FETCH, { fetch_count = 2 })
	T.eq(text, "Find it\\nBattery (x2)\\nYou have: 1, in stashes: 1")
	T.ok(d.text:find("%c[255,127,179,90]1", 1, true))
	_, d = draw(FETCH, { fetch_count = 3 })
	T.ok(d.text:find("%c[255,200,50,60]1", 1, true))
end)
T.test("Quest Item Tooltip's count in all stashes replaces the nearby one", function()
	local text, d = draw(FETCH .. " " .. W .. "/ In stashes %c[255,1,1,1]x5", { fetch_count = 6 })
	T.eq(text, "Find it\\nBattery (x2)\\nYou have: 1, in stashes: 5")
	T.ok(d.text:find("%c[255,127,179,90]5", 1, true))
end)
T.test("six lines: the shortest two share a line", function()
	local text, d = draw(BETRAYAL .. "\\nMore: text")
	T.ok(text:find("NAME: Sanek Dummy, Faction: Renegade\\n", 1, true), text)
	T.eq(d.font, BIG)
end)
T.test("text that never fits is cut", function()
	local text = draw("\\nT:\\n" .. string.rep(string.rep("word ", 9) .. "\\n", 12))
	T.eq(text:sub(-3), "...")
	T.ok(not text:find("....", 1, true))
end)
T.test("one endless line does not hang", function()
	local row = { text_details = label() }
	env.set(row, {}, string.rep("word ", 300))
	T.eq(row.text_details.h, 90)
end)
T.test("a variant switch starts from the normal font", function()
	local row = { text_details = label() }
	env.set(row, {}, "\\nT:\\n" .. string.rep(string.rep("word ", 9) .. "\\n", 12))
	T.eq(row.text_details.font, SMALL)
	local _, d = draw(BETRAYAL, nil, row)
	T.eq(d.font, BIG)
end)
T.test("the location a message names", function()
	T.eq(env.location_of("Name: X\\n Location: Great Swamps\\n Item: Y"), "Great Swamps")
	T.eq(env.location_of(nil), nil)
end)

-- After 3.3.0: a task with only its objective (Cities of Ghosts) had an empty card; a long sentence is cut at a word
T.test("a sentence that is too tall loses its last words, not all of them", function()
	local text = draw("\\nThe Final Signal\\n" .. string.rep("word ", 90) .. "end.")
	T.ok(text:find("^The Final Signal\\n"))
	T.ok(text:find("word%.%.%.$"))
	T.ok(#text > 150)
end)

return T.run()
