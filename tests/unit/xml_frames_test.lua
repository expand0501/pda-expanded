-- Frames added by DXML to the message history and the dialog window (part 04)
local T = require("harness")

local function load(settings)
	local callback
	local env = T.load_script("../../04 Icon frames/gamedata/scripts/modxml_zzz_hpio_log_frames", {
		hpio_mcm = { get = function(key) return settings[key] end },
		printf = function() end,
		RegisterScriptCallback = function(_, f) callback = f end,
	})
	env.on_xml_read()
	return callback
end

-- nodes: { width, height } per picture node; returns the inserted strings
local function read(callback, file, nodes)
	local added = {}
	callback(file, {
		query = function() return nodes end,
		getElementAttr = function(_, el) return { width = el[1], height = el[2] } end,
		insertFromXMLString = function(_, s, el) added[#added + 1] = s end,
	})
	return added
end

local function count(s, what)
	local _, n = s:gsub(what, "")
	return n
end

T.test("dialog pictures get the HUD frame in its style; a node without a size is left alone", function()
	local settings = { notify_frames = true, notify_frame_style = "bevel", brightness = 140 }
	local added = read(load(settings), [[ui\talk_16.xml]], { { "42", "29" }, { "0", "0" } })
	T.eq(#added, 1)
	T.eq(count(added[1], "tbif_news_"), 2)
	settings.notify_frame_style = "plain"
	added = read(load(settings), [[ui\talk.xml]], { { "56", "29" } })
	T.eq(count(added[1], "hpio_px"), 4)
end)

T.test("each window follows its own switch", function()
	local talk, logs = [[ui\talk_21.xml]], [[ui\pda_logs_21.xml]]
	local callback = load({ notify_frames = false, pda_frames = true, brightness = 140 })
	T.eq(#read(callback, talk, { { "42", "29" } }), 0)
	T.eq(#read(callback, logs, { { "42", "29" } }), 1)
	callback = load({ notify_frames = true, pda_frames = false, brightness = 140 })
	T.eq(#read(callback, logs, { { "42", "29" } }), 0)
	T.eq(#read(callback, [[ui\inventory.xml]], { { "42", "29" } }), 0)
end)

T.test("the task pop-up on the map gets the bevelled frame, with the PDA switch", function()
	local added = read(load({ pda_frames = true, brightness = 140 }), [[ui\pda_tasks_16.xml]], { { "49", "35" } })
	T.eq(#added, 1)
	T.eq(count(added[1], "tbif_news_"), 2)
	T.eq(#read(load({ pda_frames = false, brightness = 140 }), [[ui\pda_tasks_16.xml]], { { "49", "35" } }), 0)
end)

return T.run()
