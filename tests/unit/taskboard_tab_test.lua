-- The Taskboard button added to a PDA that has none (part 20)
local T = require("harness")

local function bar(ids, step, width)
	local tab = { kids = {} }
	for i, id in ipairs(ids) do
		tab.kids[#tab.kids + 1] = { comment = true }
		tab.kids[#tab.kids + 1] = { id = id, x = tostring((i - 1) * step), y = "0", width = tostring(width), height = "27" }
	end
	return tab
end

local function read(tab, file, wanted, script)
	local callback, logs, added = nil, {}, nil
	local shared = T.load_script("modxml_pdax_header", { printf = function(fmt, ...) logs[#logs + 1] = string.format(fmt, ...) end })
	shared.fit_ends = function() end
	local env = T.load_script(script or "../../20 Better Taskboard/gamedata/scripts/modxml_pdax_taskboard_tab", {
		modxml_pdax_header = shared,
		hpio_mcm = { read = function(_, default) return default end }, pda_taskboard_mcm = { has_our_launcher = function() return true end, config = { taskboard_tab = wanted or false } },
		printf = function(fmt, ...) logs[#logs + 1] = string.format(fmt, ...) end,
		RegisterScriptCallback = function(_, f) callback = f end,
	})
	env.on_xml_read()
	callback(file or [[ui\pda_16.xml]], {
		query = function(_, q, where)
			if q == "texture" then return { where.texture and { text = where.texture } } end
			if q == "tab" then return { tab } end
			local out = {}
			for _, k in ipairs(tab.kids) do if k.id then out[#out + 1] = k end end
			return out
		end,
		getText = function(_, el) return el.text end,
		getElementAttr = function(_, el) return el end,
		setElementAttr = function(_, el, attr) for k, v in pairs(attr) do el[k] = v end end,
		removeElement = function(_, el) for i, k in ipairs(tab.kids) do if k == el then table.remove(tab.kids, i) end end end,
		insertFromXMLString = function(_, s, _, at) added = { xml = s, at = at } end,
	})
	return added, logs
end

local GAME = { "eptTasks", "eptRanking", "eptRelations", "eptContacts", "eptEncyclopedia", "eptRadio", "eptLogs" }

T.test("the game's bar gets the button after the map tab, laid out as in GAMMA", function()
	local tab = bar(GAME, 78, 89)
	local added, logs = read(tab)
	T.eq(#logs, 0)
	T.eq(added.at, 3)
	T.ok(added.xml:find('x="68" y="0" width="79" height="27" id="eptTaskboard"', 1, true))
	T.eq(tab.kids[2].x, 0)
	T.eq(tab.kids[4].x, 136)
	T.eq(tab.kids[14].x, 476)
	T.eq(tab.kids[14].width, 79)
end)

T.test("a bar that has the button, also a hidden one, stays as it is", function()
	local tab = bar(GAME, 68, 79)
	tab.kids[#tab.kids + 1] = { id = "eptTaskboard", x = "1000", y = "0", width = "0", height = "0" }
	T.eq((read(tab)), nil)
	T.eq(tab.kids[4].x, "68")
end)

T.test("another layout is left alone, hidden buttons don't count", function()
	local tab = bar(GAME, 78, 89)
	tab.kids[6].x = "170"
	local added, logs = read(tab)
	T.eq(added, nil)
	T.eq(#logs, 1)
	tab = bar(GAME, 78, 89)
	tab.kids[#tab.kids + 1] = { id = "eptRfTuner", x = "1000", y = "0", width = "0", height = "0" }
	T.ok(read(tab))
	T.eq((read(bar(GAME, 78, 89), [[ui\pda_tasks.xml]])), nil)
end)

T.test("MCM taskboard_tab: the launcher's hidden button becomes a visible one that ends before the battery", function()
	for _, file in ipairs({ [[ui\pda_16.xml]], [[ui\pda_zero_16.xml]], [[ui\pda_two.xml]] }) do
		local tab = bar({ "eptTasks", "eptLauncher", "eptRanking", "eptRelations", "eptContacts", "eptEncyclopedia", "eptRadio", "eptLogs" }, 68, 79)
		tab.width = "550"
		tab.kids[#tab.kids + 1] = { id = "eptTaskboard", x = "1000", y = "0", width = "0", height = "0" }
		local added = read(tab, file)
		T.eq(added, nil)
		added = read(tab, file, true)
		T.eq(#tab.kids, 16)
		T.ok(added.xml:find('x="62" y="0" width="73" height="27" id="eptTaskboard"', 1, true))
		T.eq(tab.kids[4].x, 124)
		T.eq(tab.kids[16].x, 496)
		T.eq(tab.width, 569)
	end
end)

T.test("the button has the texture of the map tab, GAMMA's when that has none", function()
	local tab = bar(GAME, 78, 89)
	T.ok(read(tab).xml:find("<texture>ui_inGame2_pda_button</texture>", 1, true))
	tab = bar(GAME, 78, 89)
	tab.kids[2].texture = "ui_inGame3_pda_button"
	T.ok(read(tab).xml:find("<texture>ui_inGame3_pda_button</texture>", 1, true))
end)

T.test("Interactive 3D PDA's bar gets Fatal Error's Launcher button after the map tab, in place of Network", function()
	local LAUNCHER = "../../80 FE PDA App Access/gamedata/scripts/modxml_pdax_launcher_tab"
	local tab = bar({ "eptTasks", "eptTaskboard", "eptRanking", "eptRelations", "eptContacts", "eptEncyclopedia", "eptRadio", "eptLogs", "eptInteractive" }, 58, 69)
	tab.width = "550"
	local added, logs = read(tab, [[ui\pda_zero_16.xml]], false, LAUNCHER)
	T.eq(#logs, 0)
	T.eq(added.at, 3)
	T.ok(added.xml:find('x="58" y="0" width="69" height="27" id="eptLauncher"', 1, true))
	T.ok(added.xml:find(">pda_btn_launcher</text>", 1, true))
	T.eq(tab.kids[4].x, 116)
	T.eq(tab.kids[16].x, 464)
	T.eq(tab.kids[18].width, 0)
	-- Fatal Error's own bar has the button, GAMMA's has no Network button
	T.eq((read(bar({ "eptTasks", "eptLauncher", "eptInteractive" }, 68, 79), nil, false, LAUNCHER)), nil)
	T.eq((read(bar(GAME, 78, 89), nil, false, LAUNCHER)), nil)
end)

return T.run()
