# PDA Expanded

Goal: all of Expand's PDA mods in one, with one installer (Expand, 2026-12-16). Continues HD PDA Icons Overhaul 1.0.5
(git history included) since 2.0.0. 2.7.5 tested in game by Expand (2026-12-19). Discord texts: `docs/discord_en.md`, `docs/discord_ru.md` (up to 6000 characters each, Expand's OK).

## Decisions (Expand, 2026-12-16)

- Page order: Language, Better Tasklist, Better Taskboard, Expanded PDA Statistic, PDA Relations Redesign, PDA Notes,
  Expanded Notification Sounds, Map Zoom, HD Map, Redux × Meadow HD Map, HD pictures, PDA Screen Shader, then the Fatal Error pages and Living Devices. Every option has text and one picture. Part 65 (Simplified Personal Adjustable Waypoints) is hidden from the installer since 2.8.2 (Expand, 2026-12-20): sources stay in `src/65`, no option installs them. Always installed, no option: 03 Offline portraits fix and 07 Larger message portraits (MCM sets them). Credits in the FOMOD text, README and MCM: ONLYTILT (Better Tasklist), 1xaxa (Better Taskboard), qqq (Statistic co-author), Invertlook (HD Map), CatsPaw (65).
- All authors gave permission for the merged parts (Expand, 2026-12-16), Catspaw (65) and DeadEnvoy (map ground, 70-71) included.
- Reward: only tasks turned in from the PDA. **MCM** `pda_map_tasks/compensation_percent` (40); **fixed**: one message,
  round up to 50 (`better_tasklist_reward.script`). No money = no message, no rounding. Money paid later by a timer is separate.
- Map zoom: **MCM** `hpio/map_zoom` 6-30 (27).
- HD Map: **fixed** choice of one set, sharp maps with clouds (`70 HD Map`), and `71 HD Map Redux X Meadow` over it, always selectable; both come from
  `tools/hdmap/import_maps.py`, never edit by hand. Off = we don't touch the maps. Reasons: `docs/notes.md`, "HD Map choices".
- HD Map polish (Expand, 2026-12-19): 30% strength, mixed by `tools/hdmap/mix_hd_sets.py`; steps and checks: `docs/notes.md`, "HD Map polish". Keep both packages in `reports/`.
- A key lowers a raised 3D PDA (Expand, 2026-12-16): **MCM** `hpio/lower_pda_key` (R). Not the aim key (right click is used in the map)
  and not Esc or the PDA key (2.1.2, crash). Why R: `docs/notes.md`, "Lower key".
- MCM: one entry `pdax` (2.1.3). Option paths in this file are written without that prefix. `hpio_mcm` collects the parts' `mcm_page()`,
  keeps the old string ids through `hint` and copies values saved under the old paths once. Living Devices keeps its own page (its own mod).
- Notes: **MCM** `expand_pda_notes/opacity` 30-100 (100), backgrounds only, also a slider in the window. No X: the exes always
  draw it in a title bar, so the window has none.
- The RF receiver exists only with MAC (Fatal Error ships it); it never touches the Radio tab. MAC is not bundled, no page for it.
- Always installed, no option: black and white targets (05, with 20), launcher icon fixes (99 always; 90 and 98 with Fatal Error: Yes).
  Scanlines are on by default.
- Script names and save keys are those of the merged mods: saves stay, and a leftover old mod is
  overridden instead of hooking twice. Only visible names changed.
- 03-06, 09 and the tier limits: **fixed** by the installed option, switches in MCM as before.

## Parts (`src/<folder>/gamedata`)

00 Core (always; `hpio_mcm`: the MCM entry and its General page; `pdax_pda`: lower key and the Relations button), 01-09 pictures, 10 Better Tasklist, 11 Better Contacts, 12 Task Rules (shared by 10 and 11, installed with either), 20 Better Taskboard,
30 Expanded PDA Statistic, 35 PDA Relations Redesign, 40 PDA Notes, 50 Expanded Notification Sounds, 60 Map Zoom, 61 PDA Screen Shader, 65 Waypoint and Map Pins, 70 HD Map, 71 HD Map Redux X Meadow, 80-99 Fatal Error,
100 Living Devices patch. Folder numbers are not the page order.

- Installer: `tools/installer/make_fomod.py` writes `src/fomod/*.xml` (edit its table, never the XML) and must run again
  after a version change; `tools/installer/pictures.py` draws the pictures. Pages exist once per language; files install
  through conditions that check language + option, so a hidden page installs nothing.
- 10: `ui_pda_map_tasks.script` is ours now (from PDA My Tasks2). Its `pda.set_active_subdialog` hook is added on
  `actor_on_first_update`: Fatal Error's own hook (on_game_load) doesn't call earlier ones for `eptTasks`.
- Givers: `pdax_task_giver.script` remembers the NPC of the open dialog for tasks given without one (save key
  `pdax_task_givers`). Never write `task_giver_id` itself. **Fixed**, no MCM. Details: `docs/notes.md`, "Task givers".
- 10 and 11 are separate installer options, both on, each works alone (Expand). 12 holds `pdax_tasks` (rules, map spots, `show_on_map`,
  time texts), `pdax_task_giver`, the reward message and the Better Tasklist MCM page (also the rules for Contacts); 11 has its own page. 10 checks for `pdax_contacts.script` (without it its buttons act at once);
  `pdax_tasks.show_on_map` uses the tasklist's sub tab when `ui_pda_map_tasks.script` exists, else switches to the game's map tab.
- Contacts (11): `ui_pdax_contacts` (window, replaces `ui_pda_contacts_tab.get_ui`), `pdax_contacts` (people, save
  key `pdax_contacts`), `pdax_dialog` (conversation), `pdax_tasks`. Every remote finish and cancel goes through a
  conversation there. **MCM** `pdax_contacts/nearby_radius` 20-300 m (68), `turn_in_item_tasks`. Phrases: edit
  `tools/contacts/phrases.txt`, then run `make_lines.py`, never the XML. Suite: `pdaxct`. Rules, fixed values:
  `docs/notes.md`, "Contacts".
- Reward hook: `news_manager.relocate_money` is swapped during the task callback, payments stay untouched, because Yellow Stash
  Chance reads them through `dialogs.relocate_money`. It also wraps `xr_effects.pmap_compensate_*`: keep those names.
- 20: no "Cancel tasks" section (Expand), also without 10 and 11. Its backend (`pda_taskboard_cancel`, `tcd_cancel_details`) still ships, unused.
- 20: the redesign's `pda_16.xml` is left out on purpose: identical to base GAMMA's (293 iTheon) and it would replace Fatal Error's.
- 60: the engine reads `max_zoom` only from game.ltx at start, so the script rewrites our DLTX file
  `mod_game_pdax_map_zoom.ltx`; no runtime change of engine configs.
- 35: replaces `ui_pda_relations_tab.get_ui`, so `pdax_pda`'s caption removal
  only matters without it. Layout and colours **fixed**; no MCM. Marks: `tools/make_relations_marks.py`.
- 61 PDA Screen Shader (merged; Expand, 2026-12-22), 89 its Fatal Error screens (with "Fatal Error: Yes"). **MCM** `pda_screen_shader/`; one pixel shader, `pdax_pda_screen.h`. Keep the merged names (other mods hook them): `docs/notes.md`, "PDA Screen Shader".
- Sun glare no longer shines through the raised PDA (00, `effects_flare.s`): **MCM** `hpio/sun_glare_fix` (on); `docs/notes.md`, "Sun glare behind the PDA".
- 65: **MCM** `pawsys/pawgen/` (Catspaw's names; one `icon_<key>` switch per pin icon); pin = optional name + description + one of ten icons; details: `docs/notes.md`, "Waypoint and Map Pins".
- Immersive Tasks (ours, optional; Expand, 2026-12-20; released in 2.8.0, not run in game): its covered tasks can be turned in from the PDA at any time
  (`pdax_tasks.can_turn_in`, `turn_in` ask `imt_core`); details: `docs/notes.md`, "Remote report of Immersive Tasks".
- 80 also wraps `pdax_tasks.can_turn_in` (low tier PDA: reason `pda_tier`; Contacts shows `st_pdax_ct_pda_tier`; Expand, 2026-12-19).
- 80 is installed only with "Fatal Error: Yes": its `mac_mcm.script` is a full copy of Fatal Error 1.7.9.6's launcher
  (its MCM texts are copied in `st_pdax_fe_launcher.xml`).
- Lower key (`pdax_pda.script`): presses the bound reload action; keys other mods send meanwhile are dropped with
  **MCM** `hpio/lower_pda_key_alone` (on). `docs/notes.md`, "Lower key".
- Contacts map marker: spot type `pdax_contact_location` of our own (`modxml_pdax_contacts_spot`, VIP picture), never the game's VIP type.
- Better Tasklist hides the cancel list of the standalone "Custom iTheon's PDA Taskboard Gamma" (not in GAMMA) only without our part 20.
- No panel behind the tab buttons (Expand): `modxml_pdax_header` (00) moves the game's panels away, our own XMLs have none above y 87. **Fixed**.
- Map top, language change while playing, Active Task UI Enhancements' counter, 3t buttons: **fixed**; details in
  `docs/notes.md`, "Layout details".
- Text fit (20): options are `pda_taskboard/text_fit_*`; `moved_from` in `taskboard_text_fit_mcm` brings old values over.
- Notes icon: `tools/make_notes_icon.py`.
- Item notifications (00, `pdax_news_items`; Expand): wraps `news_manager.relocate_item` ("in" and "out"; not while
  talking) and draws the item's icon over the dimmed game picture in `on_news_received`. **Fixed**, no MCM.
- HUD messages (07; not tested in game), **MCM** `hpio/message_font_size`, `message_header_above` (off): `docs/notes.md`, "HUD messages".
- Tests: `tests/unit` (offline; run by `lua-test.ps1`).

### Pictures (01-09)

- 09 Scanline style: KVMA-like scanlines and saturation .65 baked into copies of the 01 and 02 sheets (`tools/scanlines.py`,
  run again after either sheet changes).
- Sniper picture `ui_inGame2_Odin_vistrel`: no reticle in the picture; 06 draws it (MCM `crosshair`,
  `crosshair_opacity`). Details: `docs/notes.md`, "Sniper reticle".
- **MCM** `hpio/`: the page lists only installed parts; without `00 Core` the parts stay off. Options and defaults: `docs/notes.md`, "Picture options".
- Painted HD pictures only (Expand, 2026-12-16); item models, frame corners, notification pictures: `docs/notes.md`, "Picture decisions".
- 04 also frames Contacts portraits, Encyclopedia pictures, our statistics tab and the message history (MCM `pda_frames`); details: `docs/notes.md`, "PDA frames".
Generators: `tools/` (01, 09), `tools/quest-items/` (02), `tools/frames/` (04), `tools/scope.py` (06), `tools/npc-map/` (08).

## Dependencies and conflicts

- 03, 05, 06 need 20. 08 needs `29- Dux's Innemurable Characters Kit`. 80-99 need Fatal Error 1.7.9.6.
- Replaces the mods listed in the readmes. Load below the taskboard mods, Fatal Error, Living Devices and Redux X Meadow.

## Related installed mods

- Immersive Tasks (ours, optional): 10 shows `imt_core.task_info(task_id)` below the task's description.
- Yellow Stash Chance (ours): wraps `task_manager.task_callback`, `dialogs.relocate_money`.
- active-task-ui-enhancements-v0.3.0: `atue_counter.set_pos`, `atue_journal.DEFAULTS`.
- Screen Space Shaders (base GAMMA: 190, update 23): `pda_overlay.ps/.vs` replaced by 61, which needs its includes.
- fatal-error-1796test: `pda_overlay_0..5.ps/.s` replaced by 89, `mac_mcm.script`, `pda_16.xml`, its `pda.set_active_subdialog` hook.
- 293 iTheon, 478 lizzardman, 463 Tasks QoL Pack: base GAMMA taskboard files replaced or patched by 20.
- UI Rework G.A.M.M.A. Style: message layout that 07 scales. Living Devices v1.6: replaced by 100.

## Open items

- PDA Screen Shader (2.10.0): not tested in game; no installer picture (needs a screenshot); author's name missing in the credits; confirm the permission before publishing.
- In game: Expand tested 2.7.5 (2026-12-19) and everything up to it. Older checks: `docs/history.md`, "Open in-game checks".
- Quest pictures: all fetch and corpse quest items are done (2.6.1, accepted by Expand). Other task types (multifetch, delivery, fate, stash, scanner): audit not done.
- `docs/reviews/`: 2026-12-17 (2.5.6) findings 4 and 7 open; 2026-12-19 (2.7.4) fixed except 10 (leftovers).
- MO2 live link `PDA Expanded - 10 Better Tasklist (Claude live)` needs links for 11 and 12 too.
- Merged mods' folders archived in `D:\Claude Mods\_retired-mods`. Their MO2 live mods `PDA Notification Sounds` and
  `SoC style PDA statistic window (Claude live)` point at nothing: Expand removes them. GitHub repos unchanged.
- GitHub: `expand0501/pda-expanded`, public (Expand, 2026-12-16); 2.1.6 is a prerelease.
- Installer pictures: `src/fomod/images/shot_*.jpg` (game screenshots, one per option) and `tools/installer/pictures.py`; missing real shots: `docs/installer-screenshots.md`.

## More detail

- `docs/notes.md`: art decisions of the 01 pictures, lower key, task givers, Contacts, sniper reticle, layout details. `docs/npc-portraits.md`, `docs/quest-pictures.md`.
- `docs/history.md`: open in-game checks per version, test runs, changelog of HD PDA Notification Icons.
- `docs/parts/<old folder>/`: the merged mods' last `CLAUDE.md` (`overview.md`), changelog, notes, test plans.
- Their generators (paths changed, not run since): `tools/notes/`, `tools/relations/`, `tools/waypoints/`, `tools/hdmap/`
  (HD-Map package: `build_hd_sets.py`), `tools/fatal-error/` (writes to `reports/` in the old layout; copy into 80-99 by hand).
