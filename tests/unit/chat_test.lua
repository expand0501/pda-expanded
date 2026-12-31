local T, world = require("harness"), require("world")

-- Conversations of other mods (pdax_chat) with the real pdax_contacts in the fake game
local SCRIPTS = { "pdax_chat", "pdax_contacts", "pdax_contacts_mcm", "pdax_task_state", "pdax_task_giver", "pdax_tasks", "pdax_networks", "pdax_pda", "hpio_mcm" }

local function setup()
	local w = world.new{ scripts = SCRIPTS }
	local npc = w:npc{ at = { 5, 0, 0 }, name = "Danila" }
	w:squad{ npc }
	return w, npc:id()
end

local function def(extra)
	local d = {
		person = function() return true end, title = "Package", start = "a",
		phrases = {
			a = { text = "Hi", next = { "b" } },
			b = { npc = true, text = "Yes?", next = { "job", "again", "bye" } },
			job = { text = "Any work?", next = { "job2" } },
			job2 = { npc = true, text = "Here.", next = { "bye" } },
			again = { text = "What?", next = { "b" } },
			bye = { text = "Bye" },
		},
	}
	for k, v in pairs(extra or {}) do d[k] = v end
	return d
end

local function entry(w, id)
	for _, e in ipairs(w.G.pdax_contacts.build_list()) do
		if e.id == id then return e end
	end
end

local function lines(talk)
	local t = {}
	for i, l in ipairs(talk.log) do t[i] = (l.me and "me:" or "npc:") .. l.text end
	return table.concat(t, " ")
end

local function begin(w, id)
	local e = entry(w, id)
	return w.G.pdax_chat.start(e.chats[1], e)
end

local function choose(w, talk, text)
	for i, r in ipairs(talk.replies) do
		if r.text == text then return w.G.pdax_chat.choose(talk, i) end
	end
	error("no reply " .. text)
end

T.test("a conversation from the first line to the end, then it can start again", function()
	local w, id = setup()
	local done = 0
	local d = def()
	d.phrases.job.action = function(ctx) done = done + 1 T.eq(ctx.id, id) T.eq(ctx.npc ~= nil, true) end
	T.eq(w.G.pdax_chat.register("m", d), true)
	local talk = begin(w, id)
	T.eq(lines(talk), "me:Hi npc:Yes?")
	T.eq(#talk.replies, 3)
	choose(w, talk, "Any work?")
	T.eq(done, 1)
	T.eq(lines(talk), "me:Hi npc:Yes? me:Any work? npc:Here.")
	T.eq(entry(w, id).chats[1].unfinished, true)
	choose(w, talk, "Bye")
	T.eq(talk.replies[1].act, "close")
	T.eq(entry(w, id).chats[1].unfinished, false)
	w.G.pdax_chat.choose(talk, 1)
	T.eq(talk.closed, true)
end)

T.test("closed and loaded in the middle: goes on at the same place, no action twice, also when `available` is off", function()
	local w, id = setup()
	local count, free = 0, true
	local function add(world_)
		local d = def({ available = function() return free end })
		d.phrases.b.action = function() count = count + 1 free = false end
		world_.G.pdax_chat.register("m", d)
	end
	add(w)
	begin(w, id)
	w = w:reload()
	T.eq(entry(w, id) and #entry(w, id).chats, 0)	-- its mod is gone: nothing, no error
	add(w)
	T.eq(count, 1)
	local talk = begin(w, id)
	T.eq(lines(talk), "me:Hi npc:Yes?")
	T.eq(#talk.replies, 3)
	T.eq(count, 1)
	choose(w, talk, "Bye")
	T.eq(#entry(w, id).chats, 0)
end)

T.test("an endless conversation: the log stays short", function()
	local w, id = setup()
	w.G.pdax_chat.register("m", def())
	local talk = begin(w, id)
	for _ = 1, 100 do choose(w, talk, "What?") end
	T.eq(#talk.log, 40)
	T.eq(#talk.replies, 3)
end)

T.test("errors of the other mod: written to the log once, no crash", function()
	local w, id = setup()
	local d = def()
	d.phrases.job.condition = function() error("boom one") end
	d.phrases.again.action = function() error("boom two") end
	d.phrases.bye.text = function() error("boom three") end
	w.G.pdax_chat.register("m", d)
	local talk = begin(w, id)
	T.eq(#talk.replies, 2)
	choose(w, talk, "What?")
	T.eq(#talk.replies, 2)
	T.eq(w:saw("boom one") and w:saw("boom two") and w:saw("boom three") and true, true)
end)

T.test("NPC lines in a circle end the conversation", function()
	local w, id = setup()
	local d = def()
	d.phrases.b.next = { "b" }
	w.G.pdax_chat.register("m", d)
	local talk = begin(w, id)
	T.eq(talk.replies[1].act, "close")
end)

T.test("faulty definitions are refused", function()
	local w = setup()
	local reg = w.G.pdax_chat.register
	T.eq(reg("m", nil), false)
	T.eq(reg("m", def({ start = "zzz" })), false)
	T.eq(reg("m", def({ person = false })), false)
	local d = def()
	d.phrases.a.next = { "nowhere" }
	T.eq(reg("m", d), false)
	T.eq(reg("m", def()), true)
	T.eq(reg("m", def()), false)	-- the id is taken
end)

T.test("numbers as phrase ids", function()
	local w, id = setup()
	w.G.pdax_chat.register("m", { person = function() return true end, title = "t", start = 0,
		phrases = { [0] = { text = "Hi", next = { 1, 2 } }, { text = "one" }, { text = "two" } } })
	T.eq(#begin(w, id).replies, 2)
end)

T.test("the PDA rule: refused, unless the conversation says always", function()
	local w, id = setup()
	w.G.pdax_chat.register("m", def())
	w.G.pdax_chat.register("n", def({ always = true }))
	w.G.pdax_tasks.pda_allowed = function() return false end
	local chats = entry(w, id).chats
	T.eq(chats[1].blocked, "st_pdax_ct_chat_pda")
	T.eq(chats[2].blocked, nil)
	T.eq(w.G.pdax_chat.start(chats[1], entry(w, id)), nil)
	w.G.pdax_tasks.pda_allowed = function() return true end
	w.G.pdax_networks.is_open = function() return false end
	T.eq(entry(w, id).chats[1].blocked, "st_pdax_ct_chat_network")
end)

T.test("a story character far away is listed only while there is something to say", function()
	local w, id = setup()
	local free = true
	w.G.story_objects.object_id_by_story_id["danila"] = id
	w:offline(w.G.level.object_by_id(id))
	T.eq(entry(w, id), nil)
	local seen
	w.G.pdax_chat.register("m", def({ person = "danila", available = function(ctx) seen = ctx return free end }))
	T.eq(#entry(w, id).chats, 1)
	T.eq(seen.npc, nil)
	free = false
	T.eq(entry(w, id), nil)
end)

T.test("someone listed only for a conversation: the place stays secret until met or nearby", function()
	local w, id = setup()
	local C, npc = w.G.pdax_contacts, w.G.level.object_by_id(id)
	w.G.story_objects.object_id_by_story_id["danila"] = id
	w.G.story_objects.story_id_by_object_id[id] = "danila"
	w.G.pdax_chat.register("m", def({ person = "danila" }))
	T.eq(C.can_locate(entry(w, id)), true)	-- nearby
	w:offline(npc)
	begin(w, id)
	local e = entry(w, id)
	T.eq(e.service, true)
	T.eq(C.can_locate(e), false)	-- also after writing to them
	T.eq(C.is_place_live(e), false)
	C.remember(id)
	T.eq(C.can_locate(entry(w, id)), true)
end)

T.test("the person dies in the middle: no answer, no action", function()
	local w, id = setup()
	local done = false
	local d = def()
	d.phrases.job.action = function() done = true end
	w.G.pdax_chat.register("m", d)
	local talk = begin(w, id)
	w:kill(w.G.level.object_by_id(id), w:actor())
	choose(w, talk, "Any work?")
	T.eq(done, false)
	T.eq(talk.replies[1].act, "close")
	T.eq(entry(w, id), nil)
end)

T.test("the person is dead before the button is pressed: nothing is said or done, also when going on", function()
	local w, id = setup()
	local count = 0
	local d = def()
	d.phrases.a.action = function() count = count + 1 end
	w.G.pdax_chat.register("m", d)
	begin(w, id)
	local e = entry(w, id)
	w:kill(w.G.level.object_by_id(id), w:actor())
	T.eq(w.G.pdax_chat.start(e.chats[1], e), nil)
	T.eq(count, 1)
end)

T.test("the last conversation is kept over a save, and not for somebody else with the same id", function()
	local w, id = setup()
	w.G.pdax_chat.register("m", def())
	w.G.pdax_chat.keep(begin(w, id))
	w = w:reload()
	local h = w.G.pdax_chat.history(entry(w, id))
	T.eq(h.title, "Package")
	T.eq(#h.log, 2)
	local e = entry(w, id)
	local held = w:e(id).section
	w:e(id).section = held == "sim_default_stalker_1" and "sim_default_stalker_2" or "sim_default_stalker_1"	-- the object name comes from it
	local other = w.G.pdax_task_state.get_person(id):name()
	local kept = w.G.pdax_chat.history(e)
	w:e(id).section = held
	T.eq(other ~= w.G.pdax_task_state.get_person(id):name(), true)
	T.eq(kept, nil)
	w.G.pdax_contacts.remove(id)
	T.eq(w.G.pdax_chat.history(entry(w, id)), nil)
end)

return T.run()
