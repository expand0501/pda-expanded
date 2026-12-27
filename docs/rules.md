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
- A window attached to the PDA is attached again after the engine rebuilt the PDA | 10 `attach_map_bar`, `atue_counter` (compares `GetPdaXml`) | 11
- Windows attached to an engine window are detached when the Lua session ends | `ui_pdax_networks`, 10 `detach_map_bar` | design
- A message outside a conversation goes through `give_game_news` | 13 `send_message` | 3
- Only results of taking something apart are hidden | `pdax_disassembly_messages` | 9

- Code that can run while an XML file is read (`modxml_*`) takes MCM values only through `hpio_mcm.get` / `read`: another mod can make the game read it while MCM collects the options, and `ui_mcm.get` then ends the game | `hpio_mcm.read` | crash report, 3.4.3

## State

| State | Set by | Cleared by | In the save |
|---|---|---|---|
| muted factions, explained, warned | `pdax_networks` | player (mute); new session | yes (`m_data.pdax_networks`) |
| titles, texts and marker of tasks | 13 `decorate` | `on_save`, `on_task_end` | no, taken off before |
| placed waypoint | 65 | `end_waypoint_task` | yes |
| board: tasks, details | `pda_taskboard_refresh` | next refresh, language change | no |
