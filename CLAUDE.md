# PDA Expanded

Goal: all of Expand's PDA mods in one, with one installer (Expand, 2026-12-16). Continues HD PDA Icons Overhaul 1.0.5
(git history included) since 2.0.0. 2.7.5 tested in game by Expand (2026-12-19). Discord texts: `docs/discord_en.md`, `docs/discord_ru.md` (up to 6000 characters each, Expand's OK).

## Decisions (Expand, 2026-12-16)

- Installer page order, conditions, credits: `docs/notes.md`, "Installer pages". Part 65 is an option again since 3.0.0
  (hidden 2.8.2 to 2.14.4). Always installed, no option: 02, 03, 04, 06, 07, 08, 60, 62, 64 (MCM switches; Expand, 2026-12-26).
- All authors gave permission for the merged parts (Expand, 2026-12-16), Catspaw (65) and DeadEnvoy (map ground, 70-71) included. PDA Screen Shader (61) is by pedrowav: credit them; permission granted (2026-12-23).
- Reward: only tasks turned in from the PDA. **MCM** `pda_map_tasks/compensation_percent` (50); **fixed**: one message,
  round up to 50 (`better_tasklist_reward.script`). No money = no message, no rounding. Money paid later by a timer is separate.
- **MCM** `hpio/<key>` in this file: since 3.1.0 the option can be on another page (`PAGE_OF` in `hpio_mcm`); scripts call `hpio_mcm.get("<key>")`.
- Map zoom: **MCM** `hpio/map_zoom_on` (on), `hpio/map_zoom` 6-30 (15).
- HD Map: **fixed** choice of one set, sharp maps with clouds (`70 HD Map`), and `71 HD Map Redux X Meadow` over it, always selectable; both come from
  `tools/hdmap/import_maps.py`, never edit by hand. Half size since 3.0.2 (155 MB of video memory in place of 595); full-size levels are an option since 3.0.3 (72, 73; about 510 MB) (Expand). Since 3.1.0 four choices: Optimized (70 + 74), Enhanced (70 + six files of 72), HD (70 + 72), keep. The global map has added ground texture since 3.0.4: run `tools/hdmap/ground_detail.py` after `import_maps.py`. Off = we don't touch the maps. Reasons: `docs/notes.md`, "HD Map choices".
- HD Map polish (Expand, 2026-12-19): 30% strength, mixed by `tools/hdmap/mix_hd_sets.py`; steps and checks: `docs/notes.md`, "HD Map polish". Keep both packages in `reports/`.
- A key lowers a raised 3D PDA (Expand, 2026-12-16): **MCM** `hpio/lower_pda_key` (R). Not the aim key (right click is used in the map)
  and not Esc or the PDA key (2.1.2, crash). Why R: `docs/notes.md`, "Lower key".
- MCM: one entry `pdax` (2.1.3). Option paths in this file are written without that prefix. `hpio_mcm` collects the parts' `mcm_page()`,
  keeps the old string ids through `hint` and copies values saved under the old paths once, builds the pages General (with the credits), Map, Messages, Pictures and Relations (3.1.0) and colours every part's `credits` line. Living Devices keeps its own page (its own mod).
- Notes: **MCM** `expand_pda_notes/enabled` (main switch), `opacity` 30-100 (85), backgrounds only, also a slider in the window. No X: the exes always
  draw it in a title bar, so the window has none.
- The RF receiver exists only with MAC (Fatal Error ships it); it never touches the Radio tab. MAC is not bundled, no page for it.
- Always installed, no option: black and white targets (05, with 20), launcher icon fixes (99 always; 90 and 98 with Fatal Error: Yes).
  Scanlines are on by default.
- Script names and save keys are those of the merged mods: saves stay, and a leftover old mod is
  overridden instead of hooking twice. Only visible names changed.
- 03-06, 09 and the tier limits: **fixed** by the installed option, switches in MCM as before.

## Parts (`src/<folder>/gamedata`)

00 Core (always; `hpio_mcm`: MCM entry, General page; `pdax_pda`: lower key, Relations button, `faction_rule`), 01-09 pictures, 10 Better Tasklist, 11 Better Contacts, 12 Task Rules (shared by 10 and 11, installed with either), 13 Active Task Info, 20 Better Taskboard,
30 Expanded PDA Statistic, 35 PDA Relations Redesign, 40 PDA Notes, 50 Expanded Notification Sounds, 60 Map Zoom, 61 PDA Screen Shader, 62 Map Labels, 63 Cursor (36 folders), 64 Map Icons, 65 Waypoint and Map Pins, 70 HD Map, 71 HD Map Redux X Meadow, 72 and 73 their full-size maps, 74 lighter global map, 80-99 Fatal Error,
100 Living Devices patch, 101 taskboard on GETAC, Advantech, Kulon (installer option, on), 102 corrected screen of Fatal Error's Pocket PC (`tools/fatal-error/pocket_pc_screen.py`, with "Fatal Error: Yes"). 103 engine fix for Fatal Error 1.8 (from the mod `fatal-error-quark-fix`, same file name; installer option; Expand, 2026-12-27). Numbers are not the page order.

- Installer: `tools/installer/make_fomod.py` writes `src/fomod/*.xml` (edit its table, never the XML) and must run again
  after a version change; `tools/installer/pictures.py` draws the pictures.
- 10: `ui_pda_map_tasks.script` is ours now (from PDA My Tasks2). Its `pda.set_active_subdialog` hook is added on
  `actor_on_first_update`: Fatal Error's own hook (on_game_load) doesn't call earlier ones for `eptTasks`.
- Givers (`pdax_task_giver`): never write `task_giver_id`; `docs/notes.md`, "Task givers".
- 10 and 11 are separate installer options, both on, each works alone (Expand). 12 holds `pdax_tasks` (rules, map spots, `show_on_map`,
  time texts), `pdax_task_giver`, the reward message and the Better Tasklist MCM page (also the rules for Contacts); 11 has its own page. 10 checks for `pdax_contacts.script` (without it its buttons act at once).
- Contacts (11): `ui_pdax_contacts`, `pdax_contacts`, `pdax_dialog`, `pdax_tasks`; **MCM** `pdax_contacts/nearby_radius` 20-300 m (150), `turn_in_item_tasks`. Phrases: edit `tools/contacts/phrases.txt`, run `make_lines.py`, never the XML. Suite `pdaxct`. `docs/notes.md`, "Contacts".
- Active Task Info (13; Expand, 2026-12-26; "Active Task UI Enhancements" in the installer since 3.4.2): **MCM** `atue/` (ten switches); installer option, works with or without 10 and 11. `pdax_task_state` (00) is the only rule for the state of a task: `docs/notes.md`, "Active Task Info".
- Reward hook (`news_manager.relocate_money`, `xr_effects.pmap_compensate_*`: keep those names): `docs/notes.md`, "Kept from CLAUDE.md".
- 20 (3.3.1): **MCM** `pda_taskboard/taskboard_tab` (on; Expand, 2026-12-27; shown only with part 80): `modxml_pdax_taskboard_tab` makes the hidden button visible, `mac_mcm` (80) drops the icon. A card without details shows the task's `descr`.
- 20: no "Cancel tasks" section (Expand), also without 10 and 11; its backend is gone since 3.0.1. `tcd_cancel_details` only sizes the "i" pop-up; its name overrides a leftover old mod.
- 60: the engine reads `max_zoom` only from game.ltx at start, so the script rewrites our DLTX file
  `mod_game_pdax_map_zoom.ltx`; no runtime change of engine configs.
- 35: replaces `ui_pda_relations_tab.get_ui`, so `pdax_pda`'s caption removal
  only matters without it. **MCM** `relations_tab` (on; off = the tab below ours), `relations_numbers`, `relations_auto` (off), `relations_colours`; layout **fixed**. Marks: `tools/make_relations_marks.py`.
- 61 PDA Screen Shader (merged; Expand, 2026-12-22), 89 its Fatal Error screens (with "Fatal Error: Yes"). **MCM** `pda_screen_shader/`; one pixel shader, `pdax_pda_screen.h`; 89 also replaces Fatal Error's glass `pda_screen.ps` (`sunlight`, `dirt`). Defaults are Expand's own values (3.5.11), `fe_line` off; the preset `resolution` moves `rows` and `grid`, first by screen height. The black frame of Fatal Error's screens is drawn by the shader. `gloss` (3.5.6): painted shine, off / sheen / sheen and edge. Keep the merged names (other mods hook them): `docs/notes.md`, "PDA Screen Shader".
- 63: mouse cursor, textures only, whole game; fixed by the installer (default: unchanged). `docs/notes.md`, "Mouse cursor".
- 62: map spots only while the PDA is open; never game objects. `pdax_level_info`: pop-up of a level (per-frame check, Expand's OK). **MCM** `pdax_map_labels/` (`enabled` = main switch); `docs/notes.md`, "Map Labels".
- Sun glare no longer shines through the raised PDA (00, `effects_flare.s`): **MCM** `hpio/sun_glare_fix` (on); `docs/notes.md`, "Sun glare behind the PDA".
- 64: textures of the "Important objects" markers, also in compass mods with their own list (any `ui\*compass*.xml`; D.O.G.M.A), **MCM** `map_icons_style` (`coloured` = round, default since 3.5.2; `square`), `map_icons_size` (100; ×1.15 without a frame), `compass_icons_style`; `docs/notes.md`, "Map Icons".
- 65: **MCM** `pawsys/` (Catspaw's names; one `icon_<key>` switch per pin icon); pin = optional name + description + one of ten icons; details: `docs/notes.md`, "Waypoint and Map Pins".
- Immersive Tasks (ours, optional; Expand, 2026-12-20; released in 2.8.0, not run in game): its covered tasks can be turned in from the PDA at any time
  (`pdax_tasks.can_turn_in`, `turn_in` ask `imt_core`); details: `docs/notes.md`, "Remote report of Immersive Tasks".
- 80 also wraps `pdax_tasks.can_turn_in` (h1930 only, `can_report`; cancel has no limit; reason `pda_tier`; Expand, 2026-12-24).
- 80: waypoints and pins (65, or Catspaw's original) on every Fatal Error PDA but the h1930: ltx `cartography`, h1945 switched on (Expand, 2026-12-25), **fixed**.
- 80 is installed only with "Fatal Error: Yes": its `mac_mcm.script` is a full copy of Fatal Error 1.7.9.6's launcher, compared with 1.8 hotfix 2
  (its MCM texts are copied in `st_pdax_fe_launcher.xml`; its two options stand on our page General).
- Lower key (`pdax_pda.script`): presses the bound reload action; keys other mods send meanwhile are dropped with
  **MCM** `hpio/lower_pda_key_alone` (on). `docs/notes.md`, "Lower key".
- Contacts map marker: spot type `pdax_contact_location` of our own (`modxml_pdax_contacts_spot`, VIP picture), never the game's VIP type.
- Better Tasklist hides the cancel list of the standalone "Custom iTheon's PDA Taskboard Gamma" (not in GAMMA) only without our part 20.
- No panel behind the tab buttons (Expand): `modxml_pdax_header` (00) moves the game's panels away, our own XMLs have none above y 87. **Fixed**. It also draws the ends of the tab bar (`fit_ends`; part 20 calls it after widening the row) and lays the map's filter row (3.5.5); round button end and scroll arrow: `tools/make_pda_parts.py`.
- Map top, language change while playing, 3t buttons: **fixed**; details in
  `docs/notes.md`, "Layout details".
- Taskboard cards (20; Expand, 2026-12-23): **fixed**, no MCM; distance = walked way, never the global map: `docs/notes.md`, "Distance to a task".
- Text fit (20): options are `pda_taskboard/text_fit_*`; `moved_from` in `taskboard_text_fit_mcm` brings old values over.
- Dialog frames follow `hpio/notify_frames` and `notify_frame_style`.
- Item notifications (00, `pdax_news_items`; Expand) and dialog picture frames (04): **fixed**, no own MCM; `docs/notes.md`, "Kept from CLAUDE.md".
- "No disassembly messages" (00, `pdax_disassembly_messages`; Expand, 2026-12-23): **MCM** `hpio/hide_disassembly_messages` (on); blocked by string id on `actor_menu.set_item_news`, tool warnings stay.
- Autolooter's "remote looting disabled" message is hidden (00, `pdax_autolooter`; Expand, 2026-12-25): wraps `news_manager.send_tip`; **fixed**, no MCM.
- Radio (00, `pdax_radio_keys`; Expand, 2026-12-27): the track keys (kCUSTOM11, 12) also change the station; **fixed**, no MCM.
- UDE stutter fix (00, `pdax_ude_perf`; Expand, 2026-12-25; the archived `ude-perf-patch`, UDE author's permission given): **fixed**; also conversations of the factions the player hears; silent without UDE: `docs/notes.md`, "UDE".
- Faction messages follow the PDA (00, `pdax_networks`, `ui_pdax_networks`; Expand, 2026-12-27): rule table, mute list and hacking tracker in the Messages tab, notices; **MCM** `pdax_messages/messages_follow_pda`, `network_expiry_warning` (both on): `docs/notes.md`, "Faction networks".
- HUD messages (07), **MCM** `hpio/message_font_size`, `message_header_above` (on), `message_header_brightness` 30-100 (85); two-row sender header (`pdax_news_header`, **fixed**): `docs/notes.md`, "HUD messages".
- **MCM** `pda_taskboard/refresh_speed` (normal; values **fixed** in `pda_taskboard_refresh`), `hpio/verbose_log` (off): the one log switch of 10, 12, 20, 30, 50; 65 has its own (Expand, 2026-12-27).
- Tests: `tests/unit` (offline; run by `lua-test.ps1`).
- **Live link** (Expand, 2026-12-24): one MO2 mod `PDA Expanded (Claude live)` -> `live/gamedata` (git-ignored), Expand's installed options merged by
  `tools/live.py`. Run it after every change in `src/` and after a bump, with the game closed. New parts join by themselves; alternatives go in its `LEFT_OUT`.

### Pictures (01-09)

- 09 Scanline style: KVMA-like scanlines and saturation .65 baked into copies of the 01 and 02 sheets (`tools/scanlines.py`,
  run again after either sheet changes).
- Sniper picture `ui_inGame2_Odin_vistrel`: no reticle in the picture; 06 draws it (MCM `crosshair`,
  `crosshair_opacity`). Details: `docs/notes.md`, "Sniper reticle".
- **MCM** `hpio/`: the page lists only installed parts; without `00 Core` the parts stay off. Options and defaults: `docs/notes.md`, "Picture options".
- Painted HD pictures only (Expand, 2026-12-16); item models, frame corners, notification pictures: `docs/notes.md`, "Picture decisions".
- 04 also frames Contacts portraits, Encyclopedia pictures, our statistics tab and the message history (MCM `pda_frames`); details: `docs/notes.md`, "PDA frames".
Generators: `tools/` (01, 09), `quest-items/` (02), `frames/` (04), `scope.py` (06), `npc-map/` (08).

## Dependencies and conflicts

- 03, 05, 06 need 20. 08 does nothing without `29- Dux's Innemurable Characters Kit` (**MCM** `hpio/npc_portraits`). 80-99, 101, 102 need Fatal Error 1.7.9.6 or 1.8 (3.4.1).
- Replaces the mods listed in the readmes. Load below the taskboard mods, Fatal Error, Living Devices and Redux X Meadow.

## Related installed mods

- Immersive Tasks (ours, optional): 10 shows `imt_core.task_info(task_id)` below the task's description.
- 294- Autolooter (base GAMMA): `z_auto_looter` message `st_auto_looter_remote_looting_disabled`, hidden by 00.
- Yellow Stash Chance (ours): wraps `task_manager.task_callback`, `dialogs.relocate_money`.
- AlphaLion's Reworked Stash Quest and Map Markers (base GAMMA): sets the same marker textures as 64, which runs after it.
- active-task-ui-enhancements-v0.3.0: replaced by 13 (same file names).
- D.O.G.M.A, Tactical Compass (explorerbee): 13 adds its marker to `zzzz_dogma_gui_compass_02_defs` and `tc_defs` `.spot_categories`.
- Screen Space Shaders (base GAMMA: 190, update 23): `pda_overlay.ps/.vs` replaced by 61, which needs its includes.
- fatal-error-18-hotfix2 (1.7.9.6 the same): `pda_overlay_0..5.ps/.s` replaced by 89, `mac_mcm.script`, `pda_16.xml`, its `pda.set_active_subdialog` hook.
- 293 iTheon, 478 lizzardman, 463 Tasks QoL Pack: base GAMMA taskboard files replaced or patched by 20.
- UI Rework G.A.M.M.A. Style: message layout that 07 scales. Living Devices v1.6: replaced by 100.

## Open items

- Plain Anomaly: Better Taskboard fixed in 3.3.0 (tab, `blacklist_helper`), not run there; the shader stays GAMMA-only: `docs/reviews/2026-12-26-plain-anomaly-compatibility.md`.
- PDA Screen Shader, Map Labels: not tested in game except `pdaxmap` `basics` and labels; the shader has no installer picture.
- Level info runs on Quark 1.5.5 since 2.14.2 through map spots (seen in game by Claude, not by Expand): `docs/notes.md`, "Level info and circles". To run again: `pdaxmap` `follow`, `saveload`; `pdaxnew`.
- In game: Expand tested 2.7.5 (2026-12-19) and everything up to it. 2.11.0 to 3.0.1: `tests.md`; older: `docs/history.md`, "Open in-game checks".
- Quest pictures: all fetch and corpse quest items are done (2.6.1, accepted by Expand). Other task types (multifetch, delivery, fate, stash, scanner): audit not done.
- `docs/reviews/`: 2026-12-17 (2.5.6) finding 7 partly open (harmless leftovers); 2026-12-19 (2.7.4) fixed except 10 (leftovers); 2026-12-27 (3.4.0) fixed in 3.4.1 except two known limits; the ones between all fixed. Rules: `docs/rules.md`, game facts: `docs/game-facts.md`.
- Merged mods' folders archived in `D:\Claude Mods\_retired-mods`. Two MO2 live mods (`PDA Notification Sounds`,
  `SoC style PDA statistic window (Claude live)`) point at nothing: Expand removes them.
- GitHub: `expand0501/pda-expanded`, public.
- Installer pictures: `src/fomod/images/shot_*.jpg` (game screenshots, one per option) and `tools/installer/pictures.py`; missing real shots: `docs/installer-screenshots.md`.

## More detail

- `docs/notes.md`: art decisions of the 01 pictures, lower key, task givers, Contacts, sniper reticle, layout details. `docs/npc-portraits.md`, `docs/quest-pictures.md`.
- `docs/history.md`: open in-game checks per version, test runs, changelog of HD PDA Notification Icons.
- `docs/parts/<old folder>/`: the merged mods' last `CLAUDE.md` (`overview.md`), changelog, notes, test plans.
- Their generators (paths changed, not run since): `tools/notes/`, `tools/relations/`, `tools/waypoints/`, `tools/hdmap/`
  (HD-Map package: `build_hd_sets.py`), `tools/fatal-error/` (writes to `reports/` in the old layout; copy into 80-99 by hand).
