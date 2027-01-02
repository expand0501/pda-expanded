# Rules: what must always be true in the code

Rule | kept by, or where it applies | source. Numbers: `docs/reviews/2026-12-27-3.4.0.md`.

## Tasks
- "Ready" is true exactly when the game's own dialog accepts the task (stage equals `stage_complete`); only "Urgent Orders" waits for the scientists (Expand) | 00 `pdax_task_state.is_ready` | review 3.4.0, 2
- The state of a task comes from `pdax_task_state` only | 10, 11 (through `pdax_tasks`), 13 | design
- The placed waypoint is no task outside part 65 | `pdax_task_state.is_real`: `pdax_tasks.collect_tasks`, `can_cancel`, 13 | 6
- A giver id can be a squad: turn it into its commander before reading a name or faction | `pdax_task_state.get_person`: 11, 12, 13, 30 | 5
- Never write `task_giver_id` | `pdax_task_giver` | design
- A text about a new stage uses only a target the game computed after that stage began | 13 `contact` (no dead target), `announce` (1.1 s later) | 4
- Our title, text and marker are taken off before every save | 13 `on_save` | design

## Taskboard
- A task that is in `task_info` is never given or changed by the board | `pda_taskboard.is_taken`: `accept_task`, `select_task_variant`, the window | 1
- One bad task or giver costs only its own card | `pda_taskboard_refresh` | 7
- Details of a captured event go to the board, whatever window is open | `z_taskboard_overrides` | 8
- The refresh keeps ids and sections between frames, never objects | `pda_taskboard_refresh` | review 2.13.0, second pass

## PDA windows and messages
- Whoever changes the PDA page also moves the tab control | `pdax_pda.open_tab`: 11, 20 (key), 40, 80; 10 and `pdax_tasks` call `SetActiveTab` themselves | 10
- A window attached to the PDA is attached again after the engine rebuilt the PDA | 10 `attach_map_bar`, `atue_counter` | 11
- Nothing of ours stays on, or is remembered in, an engine PDA window after the PDA closes (`ui_pda_hide`): newer exes delete it at a layout change | 10 `detach_map_bar`, `pdax_battery`, `atue_counter`, `ui_pdax_networks` | user crash, 4.0.1
- Windows attached to an engine window are detached when the Lua session ends | `ui_pdax_networks`, 10 `detach_map_bar` | design
- A message outside a conversation goes through `give_game_news` | 13 `send_message` | 3
- Only results of taking something apart are hidden | `pdax_disassembly_messages` | 9

- Code that can run while an XML file is read (`modxml_*`) takes MCM values only through `hpio_mcm.get` / `read`: another mod can make the game read it while MCM collects the options, and `ui_mcm.get` then ends the game | `hpio_mcm.read` | crash report, 3.4.3

## Conversations of other mods (`docs/pda-dialogues.md`)
- An error in another mod's function costs that phrase, never the game | `pdax_chat.run` | Expand, 2026-12-31
- A phrase's action runs once, when the phrase is said, never when a conversation goes on after closing the tab or loading | `pdax_chat.go_on` | design
- Only people with something to say are listed and offered; an unfinished conversation is offered even when `available` is off | `pdax_chat.offers` | Expand, 2026-12-31
- Someone listed only for a conversation (never met, not nearby, no task) shows no level, distance, map button, restock time or pin button | `stranger` in `pdax_contacts.build_list` | Expand, 2026-12-31
- PDA model and faction network count, unless the definition says `always` | `pdax_chat.blocked` | Expand, 2026-12-31
- Nothing is said to or done for someone dead, gone or with a reused id | `pdax_chat.same_person` | design

## State

| State | Set by | Cleared by | In the save |
|---|---|---|---|
| muted factions, explained, warned | `pdax_networks` | player (mute); new session | yes (`m_data.pdax_networks`) |
| titles, texts and marker of tasks | 13 `decorate` | `on_save`, `on_task_end` | no, taken off before |
| placed waypoint | 65 | `end_waypoint_task` | yes |
| board: tasks, details | `pda_taskboard_refresh` | next refresh, language change | no |
| unfinished conversations | `pdax_chat.go_on` | its end; on save when the person or the other mod is gone | yes (`m_data.pdax_chat.open`) |
| last conversation per person | `pdax_chat.keep` | next one; contact removed; on save: person gone, or 7 days and no contact | yes (`m_data.pdax_chat.last`) |
