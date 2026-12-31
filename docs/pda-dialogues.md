# PDA conversations for modders

PDA Expanded (Contacts tab) shows conversations your mod adds. The player opens a contact, presses "Write" and picks replies. It works like the game's
XML dialogues: phrases with ids, each naming the ones that can follow. Working example: [examples/pda_dialogue_example.script](examples/pda_dialogue_example.script).

```lua
function on_game_start()
	if not pdax_chat then return end		-- PDA Expanded isn't installed
	pdax_chat.register("my_mod_package", {
		person = "esc_m_trader",
		title = "st_my_mod_package",
		start = 0,
		phrases = {
			[0] = { text = "st_my_mod_hello", next = { 1 } },
			[1] = { npc = true, text = "st_my_mod_offer", next = { 2, 3 } },
			[2] = { text = "st_my_mod_yes", action = function(ctx) give_info("my_mod_started") end },
			[3] = { text = "st_my_mod_no" },
		},
	})
end
```

`register` returns `true`. A faulty definition is left out: look for `[PDAX Chat]` in the game log.

## Conversation

| Field | |
|---|---|
| `person` | who: a story id (listed even when far away; until the player has met them, is near them or has a task from them, Contacts doesn't show where they are), or `function(ctx)` that returns true for the right people. The function is asked only about people already in the list (nearby, task givers, known contacts) |
| `title` | string id, plain text or `function(ctx)` that returns text |
| `start` | id of the first phrase |
| `phrases` | `[id] = phrase`; ids are numbers or strings |
| `available` | optional `function(ctx)`: offer it now? Without it the conversation can always be started again |
| `always` | `true`: works on any PDA model and without access to the faction's network |

## Phrase

| Field | |
|---|---|
| `text` | string id, plain text or `function(ctx)` that returns text |
| `npc` | `true`: the NPC says it. Without it, it is a reply of the player |
| `next` | ids that can follow. None left = the conversation ends |
| `condition` | optional `function(ctx)`: can it be said now? |
| `action` | optional `function(ctx)`: runs once, right after the phrase is said |

- The first phrase in `next` whose condition holds decides who speaks. An NPC phrase is said at once, so list variants with conditions and the general one last. Player phrases become buttons, 6 at most, one line each (about 60 letters).
- `next` may lead back: loops are fine. NPC phrases that lead only to each other are stopped after 20.
- `ctx` = `{ id, npc, name, community, dialog }`. **`ctx.npc` is nil while the person is far away**, so check it before use. The player is `db.actor`.
- `available` and `person` run every few seconds while the tab is open: keep them cheap, and change nothing in them.
- The place in the conversation is saved with the game. Your own flags are not: use `give_info` / `has_alife_info`.
- Don't change the ids of phrases between versions of your mod: a conversation at a missing phrase starts again.
