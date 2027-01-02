# PDA Expanded

Goal: all of Expand's PDA mods in one, with one installer (2026-12-16). Continues HD PDA Icons Overhaul 1.0.5 since 2.0.0.
GitHub `expand0501/pda-expanded`, public; 3.7.0 released 2026-12-31. Discord texts: `docs/discord_en.md`, `docs/discord_ru.md` (up to 6000 characters each, Expand's OK).

Before changing scripts read `docs/rules.md` and `docs/game-facts.md`. Before changing a part, read its row here, then its section in `docs/notes.md`
(named in quotes) and its lines in `docs/notes.md`, "Parts in detail".

## Decisions (Expand)

- **Always installed, no option:** 00, 02, 03, 04, 06, 07, 08, 60, 62, 64 (MCM switches), 05 with 20, launcher icon fixes (99; 90 and 98 with Fatal Error: Yes). 65 is an option.
- 10 and 11 are separate options, both on, each works alone. Installer page order, conditions, credits: "Installer pages".
- All authors gave permission for the merged parts, Catspaw (65), pedrowav (61, credit them) included.
- Merged mods keep their script names and save keys: saves stay, and a leftover old mod is overridden instead of hooking twice. Only visible names changed.
- **MCM:** one entry `pdax`; paths in this file leave that prefix out. Scripts call `hpio_mcm.get("<key>")`, because an `hpio/` option can stand on another page
  (`PAGE_OF`). A page lists only installed parts. Living Devices keeps its own page. One log switch: `hpio/verbose_log` (off) for 10, 12, 20, 30, 50; 65 has its own.
- Painted HD pictures only. No panel behind the tab buttons: our own XMLs have none above y 87.
- MAC (RF receiver) is not bundled and has no page.

## Parts (`src/<folder>/gamedata`)

Numbers are not the page order. Everything without an **MCM** entry is **fixed**.

| Part | What must be known | MCM |
|---|---|---|
| 00 Core | `hpio_mcm` (MCM entry, page General), `pdax_pda` (lower key, `faction_rule`), `pdax_task_state` = the only rule for the state of a task, `modxml_pdax_header` (tab bar, filter row). "Layout details" | below |
| 00 lower key | a key lowers a raised 3D PDA; not the aim key (used in the map), not Esc or the PDA key (crash). "Lower key" | `hpio/lower_pda_key` (R), `lower_pda_key_alone` (on) |
| 00 battery icon | `modxml_pdax_header`: grey outline, green-yellow-red bar, 5 units right, on every PDA model (Expand, 2026-12-31). Picture: `tools/make_battery.py` | |
| 00 battery | `pdax_battery`: usable charge (0 % = `power_critical`) on hovering the icon, checked every 100 ms while the PDA is open; one alarm per fall to the threshold, flat included (175- Battery Warning only watches the detector slot, never the PDA) (Expand, 2026-12-31) | `hpio/low_battery_percent` (15, 0 = off) |
| 00 statistic time | `pdax_stat_time` wraps `pda.get_time_elapsed`: "Unknown" (`st_pdax_time_unknown`) when negative (a save dated before the `alife.ltx` start date; the start date is not saved, so the playtime is lost). Its caption `pda_stat_1` is "Время в Зоне" / "Time in the Zone" (Expand), `zzzz_pdax_stat_caption.xml` | |
| 00 messages | item notifications (`pdax_news_items`), Autolooter's "remote looting disabled" hidden; results of taking apart hidden, tool warnings stay | `hpio/hide_disassembly_messages` (on) |
| 00 faction networks | faction messages follow the PDA. "Faction networks" | `pdax_messages/messages_follow_pda`, `network_expiry_warning` (on) |
| 00 others | track keys change the radio station; UDE stutter fix ("UDE"); no sun glare through the PDA ("Sun glare behind the PDA") | `hpio/sun_glare_fix` (on) |
| 01-09 pictures | 01 HD, 02 quest items, 03 portraits, 04 frames, 05 targets, 06 reticle, 07 HUD messages, 08 NPC portraits, 09 scanlines (default on). "Picture options", "Picture decisions", "PDA frames", "Sniper reticle", "HUD messages" | `hpio/` |
| 10 Better Tasklist | `ui_pda_map_tasks` is ours; its `pda.set_active_subdialog` hook is added on `actor_on_first_update` because Fatal Error's doesn't call earlier ones | page in 12 |
| 11 Better Contacts | phrases: edit `tools/contacts/phrases.txt`, run `make_lines.py`, never the XML; own map spot type, never the game's VIP type; suite `pdaxct`. "Contacts" | `pdax_contacts/nearby_radius` (150 m, 20-300), `turn_in_item_tasks` |
| 11 conversations of other mods | `pdax_chat.register`: library for modders (guide `docs/pda-dialogues.md`, example `docs/examples/`). Only people who have a conversation, PDA rules unless `always`, last conversation per person kept (Expand, 2026-12-31). Left out: NPCs writing first, unread marks, timed replies. The game's own dialogues are not used: their actions need the NPC next to the player | |
| 12 Task Rules | shared by 10 and 11, installed with either. Reward only for tasks turned in from the PDA: one message, rounded up to 50, no money = no message. Keep the names `news_manager.relocate_money`, `xr_effects.pmap_compensate_*`. "Task givers", "Kept from CLAUDE.md" | `pda_map_tasks/compensation_percent` (50) |
| 13 Active Task Info | works with or without 10 and 11; "Active Task UI Enhancements" in the installer. "Active Task Info" | `atue/` (ten switches) |
| 20 Better Taskboard | "Cancel task" row at the bottom only without 10 (needs 12; as Better Tasklist; Expand, 2027-01-01); `tcd_cancel_details` only sizes the "i" pop-up, its name overrides a leftover old mod; distance = walked way ("Distance to a task") | `pda_taskboard/taskboard_tab` (on, shown only with 80), `refresh_speed`, `text_fit_*` |
| 30 Expanded PDA Statistic | `docs/parts/` | own page |
| 35 Relations Redesign | replaces `ui_pda_relations_tab.get_ui`; marks: `tools/make_relations_marks.py` | `relations_tab` (on), `relations_numbers`, `relations_auto` (off), `relations_colours` |
| 40 PDA Notes | the window has no X: the exes always draw it in a title bar. "Notes icon" | `expand_pda_notes/enabled`, `opacity` (85, 30-100; backgrounds only) |
| 50 Notification Sounds | "UDE", last items | `pda_notif_sounds/` |
| 60 Map Zoom | the engine reads `max_zoom` only at start: the script rewrites our `mod_game_pdax_map_zoom.ltx`, no runtime change | `hpio/map_zoom_on` (on), `map_zoom` (15, 6-30) |
| 61 PDA Screen Shader, 89 for Fatal Error | one pixel shader, `pdax_pda_screen.h`; defaults are Expand's own values; keep the merged names, other mods hook them. "PDA Screen Shader" | `pda_screen_shader/` |
| 62 Map Labels | map spots only while the PDA is open, never game objects; level pop-up checks per frame (OK'd). "Map Labels" | `pdax_map_labels/` |
| 63 Cursor (36 folders) | textures only, whole game, chosen in the installer (default: unchanged). "Mouse cursor" | |
| 64 Map Icons | "Important objects" markers, compass mods too. "Map Icons" | `map_icons_style` (`coloured`), `map_icons_size` (100), `compass_icons_style` |
| 65 Waypoint and Map Pins | Catspaw's names kept. No `utils_catspaw_*` files since 2027-01-01 (names: `pdax_paw_names`). "Waypoint and Map Pins" | `pawsys/` |
| 80 Fatal Error access | `mac_mcm.script` = full copy of Fatal Error 1.7.9.6's launcher, compared with 1.8 hotfix 2 (texts: `st_pdax_fe_launcher.xml`); no turning in tasks on the h1930 (with 101 also the Kulon); pins on every PDA but the h1930; Network (Interactive 3D PDA) only where Fatal Error's own `tab_interactive` allows it: Axim, Juniper, MilDEF (Expand, 2027-01-02) | two options on General |
| 81-99 Fatal Error | tiers, model names, icons, non-HD versions | |
| 100, 101, 102, 103 | Living Devices patch; 101 "PDA Rebalance" (option, on; the table: `docs/notes.md`, "PDA Rebalance"); Pocket PC screen ("Pocket PC screen"); engine fix for Fatal Error 1.8 (option; same file name as mod `fatal-error-quark-fix`) | |

Immersive Tasks (ours, optional): its tasks can be turned in from the PDA at any time; `pdax_tasks.can_turn_in`, `turn_in` ask `imt_core`. "Remote report of Immersive Tasks".

## Tools and tests

- Installer: edit the table in `tools/installer/make_fomod.py`, never the XML; run it again after a version change. Pictures: `tools/installer/pictures.py`, screenshots `src/fomod/images/shot_*.jpg`.
- After a change to the 01 or 02 sheet run `tools/scanlines.py` (09) and `tools/make_small_icons.py`. Generators: `tools/` (01, 09), `quest-items/` (02), `frames/` (04), `scope.py` (06), `npc-map/` (08).
- **Live link:** one MO2 mod `PDA Expanded (Claude live)` -> `live/gamedata` (git-ignored), Expand's installed options merged by `tools/live.py`. Run it after
  every change in `src/` and after a bump, with the game closed. New parts join by themselves; alternatives go in its `LEFT_OUT`.
- Offline tests: `tests/unit` (`lua-test.ps1`). Manual checks: `tests.md`.
- Generators of the merged mods (`tools/notes/`, `relations/`, `waypoints/`, `fatal-error/`): not run since the merge; `fatal-error/` writes to `reports/` in the old layout, copy into 80-99 by hand.

## Dependencies and conflicts

- 03, 05, 06 need 20. 08 does nothing without `29- Dux's Innemurable Characters Kit` (**MCM** `hpio/npc_portraits`). 80-99, 101, 102 need Fatal Error 1.7.9.6 or 1.8.
- Replaces the mods listed in the readmes. Load below the taskboard mods, Fatal Error, Living Devices and Redux X Meadow.
- HD maps (parts 70-74 up to 3.7.0) are our separate mod `hd-zone-maps` (Expand, 2027-01-02): never add maps here.

## Related installed mods

- Immersive Tasks (ours, optional): 10 shows `imt_core.task_info(task_id)` below the task's description.
- 294- Autolooter (base GAMMA): `z_auto_looter` message `st_auto_looter_remote_looting_disabled`, hidden by 00.
- UDE Revised (ours, optional): 00 replaces two functions of its news manager; its `docs/rules.md` no. 9 must hold in `pdax_ude_perf`.
- Yellow Stash Chance (ours): wraps `task_manager.task_callback`, `dialogs.relocate_money`.
- AlphaLion's Reworked Stash Quest and Map Markers (base GAMMA): sets the same marker textures as 64, which runs after it.
- active-task-ui-enhancements-v0.3.0: replaced by 13 (same file names).
- D.O.G.M.A, Tactical Compass (explorerbee): 13 adds its marker to `zzzz_dogma_gui_compass_02_defs` and `tc_defs` `.spot_categories`.
- Interactive 3D PDA Enhanced 2.2 (optional): our keys wait while its app takes the keyboard (`pdax_pda.is_typing`); its typing runs on `on_before_key_press`, never wrap that away. Its `pda*_16.xml` drop Fatal Error's Launcher button; 80 adds it back in place of the Network button, which the launcher has as an app (Expand, 2027-01-02) (`modxml_pdax_launcher_tab`, buttons laid by 00 `add_tab_button`, shared with 20).
- Screen Space Shaders (base GAMMA: 190, update 23): `pda_overlay.ps/.vs` replaced by 61, which needs its includes.
- fatal-error-18-hotfix2 (1.7.9.6 the same): `pda_overlay_0..5.ps/.s` replaced by 89, `mac_mcm.script`, `pda_16.xml`, its `pda.set_active_subdialog` hook.
- 293 iTheon, 478 lizzardman, 463 Tasks QoL Pack: base GAMMA taskboard files replaced or patched by 20.
- UI Rework G.A.M.M.A. Style: message layout that 07 scales. Living Devices v1.6 or v1.7 (both installer choices): its scripts replaced by 100; "Living Devices versions".

## Open items

- Not run in game: plain Anomaly (`docs/reviews/2026-12-26-plain-anomaly-compatibility.md`; the shader stays GAMMA-only), remote report of Immersive Tasks.
- PDA Screen Shader, Map Labels: tested by suite only in `pdaxmap` `basics` and labels.
- To run again: suites `pdaxmap` (`follow`, `saveload`), `pdaxnew`. Level info seen in game by Claude, not by Expand: "Level info and circles".
- Expand tested everything up to 2.7.5 (2026-12-19). Later versions: `tests.md`; older checks: `docs/history.md`, "Open in-game checks".
- Quest pictures: every task type checked, no item without a picture (`docs/quest-pictures-missing.md`; `tools/quest-items/list_fetch.py`, `list_carry.py`).
- Missing: installer picture of the shader, some real shots (`docs/installer-screenshots.md`).
- Reviews (`docs/reviews/`): left open are only harmless leftovers (2026-12-17 no. 7, 2026-12-19 no. 10) and two known limits (2026-12-27).

## More detail

`docs/notes.md`: a section per topic. `docs/npc-portraits.md`, `docs/quest-pictures.md`, `docs/zoneos.md`. `docs/history.md`: test runs, old checks.
`docs/parts/<old folder>/`: the merged mods' last `CLAUDE.md` (`overview.md`), changelog, notes, test plans; the mods themselves: `D:\Claude Mods\_retired-mods`.
