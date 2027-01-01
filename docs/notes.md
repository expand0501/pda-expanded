# Notes: picture generators and art decisions

Moved here from the retired mod `hd-pda-notification-icons` on 2026-12-16 (its tools are in `tools/`, its git history in the
archive folder `D:\Claude Mods\hd-pda-notification-icons\retired-mod-folder-2026-12-16`). Paths below are relative to this mod; `pack.py` writes the Painted sheet
and `zzzz_hdpni_icons.xml` straight into `src/01 HD pictures/gamedata`. After changing a sheet, run `tools/scanlines.py` (09) and `tools/make_small_icons.py` (half size copies for the active task, 3.5.11).

## Art decisions (from HD PDA Notification Icons)
- No scripts, no MCM, no replaced files: one new sheet `textures/ui/ui_hdpni_icons.dds` and one description
  `configs/ui/textures_descr/zzzz_hdpni_icons.xml` that redefines the vanilla texture ids. The engine loads every
  `textures_descr/*.xml` (`MainMenu.cpp`) and the last definition of an id wins (`UITextureMaster.cpp`), hence `zzzz_`.
- Covers the 83x47 ids of `ui_actor_newsmanager_icons` and `ui_icon_news_trx`, 9 achievement ids (121x121, square), 5
  `ui_iconsTotal` ids and 41 task picture ids of `ui_npc_unique_4` / `ui_icons_mlr` (`tools/task_ids.json`, made by `tools/task_ids.py`
  from the task ltx of vanilla and gamma-main; task icons of installed mods were not collected). Left out: `ui_inGame2_upgrade_unavailable` (not a picture), blank ids `ui_icon_news_deth` / `_all`,
  the faction ids `ui_inGame3_ico_*` / `4_ico_*` themselves, Meeker and Griffith (portrait mods).
- **One mip level on purpose**: with mips, `texture_lod` >= 2 halves the loaded size while the rects stay in full-size
  pixels, so every icon would show the wrong area. Because of that the size is 3x (252x143), not 4x: less aliasing at 1080p.
- Achievement and faction pictures are cut from the larger versions the game has (121x121, 127x56). No corner brackets or frames
  on any picture (Expand, 2026-12-13, 1.2.0: our frame mod draws its own); the originals' frames are inpainted or cropped (`lib.py`).

- 25 item ids too blurry to upscale are Blender renders of vanilla Anomaly models on game textures (`tools/render_items.py`,
  scene per picture; `SAME` in `tools/sheet.py` = ids that share one). Same subject as the original where a model exists;
  changed: Radiotechnika (radio, wire, boards), leatherman (the game's model is the closed pouch), PDA (Anomaly's model).
- The renders get a painted look in `tools/style.py` (2D): background moved towards the colours of the original's border (`TINT` in `sheet.py`), item in
  its own hue with strokes and dark contours (Expand's request 2026-12-13: closer to the original pictures).
- Each item scene has its own background surface, a game texture close to what the original shows (Expand's request
  2026-12-13); only money, case and PDA pictures share one between their ids.
- Suit pictures: actor models frozen in the game motion `cut_scene_idle_0` (crossed arms, Expand's pick 2026-12-13).
- 33 pictures Expand marked as bad (2026-12-13) are not upscales any more: `tools/render_people.py` (cut-out renders of characters,
  Mi-24, bloodsucker, hill) + `tools/compose.py` (backgrounds from game pictures, larger versions of the subject, level maps, all per id).
  `sheet.py` takes `render/comp/<id>.png` first. Recognizable faces matter most: use the character's own model, painted look kept light
  (`art()` in `compose.py`: strokes, contours, colours towards the original; a quarter of the unpainted picture stays. Expand's request 2026-12-13).
  Vano and Flint have no model in Anomaly (their `ui_actor_portrets` pictures, half upscaler, half plain). The drone has no model: built in the script.
  Who is who was matched by eye (Uncle Yar in `Zamanchiviy_biznes`, Garik in `Razgovor_s_glazu_na_glaz` are the least sure).
- **One style only** (Painted). The old mod also had a Clean style (unpainted, `--clean`); removed on 2026-12-16 with its code. Its sheet and code are in the archive `D:\Claude Mods\hd-pda-notification-icons\retired-mod-folder-2026-12-16`.
- 23 task pictures Expand crossed out in 1.2.1 were made anew in 1.2.2: game models (`render_people.py`, `render_items.py`) or larger
  game pictures; signs, outlines and arrows are drawn after the painting (`TOP` in `compose.py`). The originals' pseudo-text and
  green status dots are dropped on them.
- `Odin_vistrel` (sniper task): own render, hooded stalker in a half mask, standing, no weapon (Expand, 2026-12-15), painted, with the
  kill-target overlay reticle of HD PDA Icons Overhaul drawn after the painting.
- "ГРЕХ" on the Absolver picture is drawn with a font in `compose.py`.
- Names on the Freedom, Duty, Monolith, Army and Renegades patches are drawn with fonts in `tools/patches.py` (Expand's request
  2026-12-13: readable text); the first two and Renegades take the emblem from `act_faction_badges_tfw*.dds` (textures_act).
  Freedom reads "ВОЛЯ" as on the game's own patch (Expand's pick).

- Touch-ups after Expand's 12 notes on the Overhaul 1.0.0 sheet (2026-12-16; he wants the old pictures kept and only the marked flaw fixed, not rebuilt): `tools/marked2.py` draws over the old picture
  (`base()` = old compose / item render / upscale): two straight steel bars crossing at the vault door's hub, leaflet and trunk-ring lines on the palms, compass cards drawn on the dial plane (homography `dial_H`, in perspective; the papers' compass gets a clean face and needle), seams between the
  tools of the Swiss knife, bushes and grass on the hill, the old housing block behind the target silhouette carried on from its own straight lower floors with a broken edge, the word centred on the Sin patch. Supplied by Expand and used as they are
  (`<work>/given`): Otryad_Skat, Evakuatsiya, PD_WishfulThinking, the 12 patches (light painted look). Sakharov = the model of `yan_stalker_sakharov` (`render_people.py`, `sakharov_task`).
  Not confirmed: the red "12" on his sheet stands on `ui_icons_face_controller4`, not on the patches.

- Task ids without a picture of their own share the rect of a similar HD picture (Expand, 2026-12-22): `ui_pda2_mtask_overlay` (the game's default) = the compass; 13 `ui_iconsTotal_*` ids of
  Additional Storylines and 3 `ui_new_tasks_addon_*` ids. Lines at the end of `zzzz_hdpni_icons.xml`; `pack.py` doesn't know them: put them back after a full rebuild.
- Corpse, campfire, giant, Prometheus, swamp (`ui_icons_corpse_stalker_27`, `ui_new_tasks_addon_*`): `tools/render_quests5.py` (Blender), then `tools/compose_quests5.py`. Put in with
  `tools/put_picture.py 01 <png> <id>` each, then `tools/scanlines.py`. Accepted by Expand 2026-12-22 and in the sheet; the giant has a closed mouth
  (Expand's request; jaw bone turned, every game motion shows teeth).

## Rebuild
Work folder `reports/pda-hd` (generated). Needs `external/unpacked/textures_ui` (textures_ui.db0) and `external/realesrgan`.
1. `python tools/prep.py`  2. in the work folder: `realesrgan-ncnn-vulkan.exe -i in -o out -n realesrgan-x4plus -s 4 -m <models>`
3. Item renders: `external/blender/blender.exe --background --python tools/render_items.py -- <picture name>`, one per run;
   then once with the name `masks` (item silhouettes, light run; names after it = only those). `python tools/stamp.py` first for `bar_darklab_documents`.
   Needs `external/unpacked/anomaly` (meshes (only `meshes/monsters`), meshes_weapons/dynamics/actors, textures, textures_actors/concrete/metal/stone/weapons dbs).
   Keep the denoiser off (Expand says the PC crashes are fixed, 2026-12-13).
4. Marked pictures: `blender.exe --background --python tools/render_people.py -- <names>` (dict `S`, several per run), then `python tools/compose.py [id part]`; faction patches: `python tools/patches.py [id part]`; 2026-12-16 touch-ups: `python tools/marked2.py` (needs `render/masks/swiss_knife.png`).
5. `python tools/pack.py` (`tools/sheet.py` = before/after contact sheets), then `python tools/scanlines.py`.
6. Storyline compass (`ui_iconsTotal_storyline`, our own model rendered in Blender by `tools/story_compass.py`; Expand, 2026-12-18: few details, no glint, not cartoony): `pack.py` doesn't know its ids, so put it in
   again after a full rebuild with `tools/put_picture.py` (one picture into a finished 01 / 02 sheet), then run `scanlines.py`.

## Lower key

- Lower key (`pdax_pda.script`): Lua can't unzoom the PDA, so it presses the bound kWPN_RELOAD (or kWPN_FUNC with `g_simple_pda` off)
  through `level.press_action`, from a time event and after a log `flush`. 2.1.2 did it inside `on_before_key_press`; crash cause not proven
  (no log, no dump). Expand (2026-12-16): F10 only reloads, F11 hides the HUD. With 2.1.5, R puts the PDA away instead of lowering it, although the log
  says `PDA lowered=true` right after our key press. 2.1.6 logs 2 s of PDA state and keys after the press (remove once solved).
  Log of 2.4.0 (2026-12-17): Escape is pressed from inside our F10 press, before any other handler sees F10; sender not found in the profile
  (no press of Escape or kQUIT in the enabled scripts but MCM's `open_to`). 2.5.0 (`press_alone`): `level_input.on_key_press` is swapped for the
  duration of our press, so F10 skips `on_before_key_press` and any other key is dropped and logged with a traceback.
  Log of 2.5.4 (2026-12-17): the Escape comes from MCM Keybind Overview v0.9.18 (`kb_overview_mcm.script:3443`): its shortcut is F10, it
  sees our F10 in `on_key_press` (the PDA is not in `_GUIs`) and calls `ui_mcm.open_to`, which presses kQUIT. 2.5.6 removed the 2 s watch
  and the traceback; one log line per dropped key stays.
- Why R (MCM `hpio/lower_pda_key`): Expand's setup gives R to AmmoCheck One Key, the game's reload is on F10, and
  AmmoCheck's `focuses_pda` didn't lower the PDA.

## Task givers

- Some dialogs call `give_task(id)` without the NPC, so `task_giver_id` is nil (5 of 41 tasks in a log, e.g.
  `lttz_ll_find_doctor`, `devushka_1_give`). `pdax_task_giver.script` wraps `task_manager.CRandomTask.give_task` and
  remembers the NPC in the open dialog (new tasks only, saved in `pdax_task_givers`), for display and the level /
  faction groups (Expand, 2026-12-16). Never write `task_giver_id` itself: `giver_dead` checks and rewards read it.
- Unknown giver: `ui_pdax_giver_unknown`, a painted render like the 01 pictures, not a flat symbol (Expand, 2026-12-16;
  `tools/make_unknown_giver.py`).

## Contacts

- 2.2.0, part 11 since 2.4.0 (Expand, 2026-12-17). `pdax_tasks` holds the task rules shared with the tasklist.
- Every remote finish and cancel goes through a conversation, with the game's texts. Storyline and blocked tasks, and
  item tasks with **MCM** `turn_in_item_tasks` off, get an invitation to come; the NPC answers "where" (then "Check
  location" opens the map) and "coming" (2.5.4).
- The tasklist acts directly only in Warfare or with a PDA model without the tab. No cancel button for tasks that
  can't be cancelled.
- **MCM** `pdax_contacts/nearby_radius` 20-300 m (150; Expand, 2026-12-22). **Fixed**: 7 days, list update 5 s while
  open (its checkbox is kept in `axr_options.ltx`, `pdax_contacts/refresh`).
- Location (**fixed**; Expand, 2026-12-24): distance and "Show on map" of people who are only nearby follow `pdax_pda.faction_rule` (00, shared with
  Map Labels; not tied to its MCM switch). Task givers, debts and service people are always shown; the level name always is.
- Phrases: Expand rewrites them himself in a later version. Mockup: `reports/contacts-mockup` in the workspace.

- `pdax_tasks.show_on_map` uses the tasklist's sub tab when `ui_pda_map_tasks.script` exists, else switches to the game's map tab.

## Sniper reticle

- `ui_inGame2_Odin_vistrel` (Expand, 2026-12-17; 2.4.0): black and white, no reticle in the picture; 06 draws it on
  taskboard cards, the tasklist and notifications. Notifications fade children by replacing their alpha, so they use
  `qip_scope_<20..90>.dds` with the opacity baked in (`tools/scope.py`); found by its texture rect in the 01/09 sheet.
  Not in the message history (XML).

- Look (Expand, 2026-12-25; 3.0.0): the view through a scope: tube ring, soft shadow in the glass, almost black outside, reticle with a small black
  outline. Rejected: a plain ring, a lighter outside, a scope with knobs. The scope lies under the icon frames (04), else it covers their
  cut corner: a child of the picture on cards; in notifications `taskboard_icon_frames` calls `add_to_message` before it adds its frame.

## Layout details

- Notification pictures: the engine crops them to the box in UI units (16:9: 25% of the width); `pdax_news_items` (00)
  shows wide ones whole. The pictures themselves are fine, don't redraw them (scales; Expand, 2026-12-17). The message
  history has the same engine crop, not changed.
- Map top (2.5.4): `modxml_pdax_header` starts the map at y 156 in place of 149 and shortens it, bottom unchanged. The
  vertical scroll bar's length is the engine's (`scroll_bar.xml`), so it ends 7 units lower.
- Language change while playing (2.5.4): our cached windows are dropped on `on_localization_change` and built again.
  The game's own Encyclopedia caches its window too and keeps the old texts until a save is loaded; not ours.
- Active task on the map (10, 3.3.0): laid out as the game's `storyline_task_item`; **MCM** `map_task_title`; position, colours, update once a second **fixed**. The distance
  on another level is `pdax_travel_distance` (20); without 20 only the level's name. None for secret targets (`pdax_task_state.is_secret`) or without a map spot.
- Counter of Active Task Info: right end at 772 with 10, without 10 x 602, both y 70, in units of the PDA window, whose origin is 10, 34 from that of the tabs (3.4.5: it stood on the filter buttons). The title ends before it (`active_width_counter`, earlier when `atue_counter.get_width` says it is longer). Third number UNCONFIRMED (Expand, 2026-12-28): running contracts Immersive Tasks covers, dead target or not; hidden at 0. The engine draws coloured parts of a
  right-aligned line over each other, so the script measures the plain text and sets x.
- Taskboard tab (20, 3.3.0, `modxml_pdax_taskboard_tab`): only when `pda.xml` has no `eptTaskboard` (plain Anomaly); GAMMA and Fatal Error have one, also hidden.
- 3t buttons: a Lua `SetWndSize` doesn't resize their background (engine), so buttons get XML nodes of their own size
  (`btn_<w>x<h>` in 11).

## Active Task Info (13)

From Active Task UI Enhancements 0.4.0 by simonwdev (permission given; credits in FOMOD, MCM, Discord, GitHub), rewritten for 3.2.0. File names stay `atue_*`, so a
leftover standalone mod is overridden.
- State of a task: `pdax_task_state` (00), used by 10, 11 (through `pdax_tasks`) and 13. ready = stage equals `stage_complete`, as in the game's dialog (3.4.1: also spy tasks; "Urgent Orders" only when the scientists are within 30 m of the giver, Expand, 2026-12-27); deliver = delivery task at stage 1; Immersive Tasks'
  covered tasks are always active; the placed waypoint is no task.
- One pass over the taken tasks every 250 ms in place of the original's wrappers of `give_task` / `check_task`; a task is written only when something it shows changed. The inventory
  is walked only with an open fetch task, after an item came or went, and every 10 s (used up items).
- With 10 installed only the title (without colour codes: HUD, Discord status) and the marker of the engine's task change; description and order are drawn in our rows
  (`row_info`, `sort_rank`).
- Marker `atue_return_task_location` is defined in 00, always: a save of the standalone 0.3.0 can hold it and stops with a fatal error without it. Before every save the plain title,
  text and marker are put back (`save_state` comes before the engine writes tasks and markers). Only when the target is the giver, never for main story tasks, not for deliveries.
- A task that ended gets its own title and text back in `actor_on_task_callback`. The messages "completed" and "failed" come before that, so `news_manager.send_task` is wrapped (3.3.0).
- Goodwill by `inc_` / `dec_goodwill_by_tasker_id` is paid by the game only while the giver is online; `pdax_task_state` pays it for a far-away one too (Expand, 2026-12-27). A giver
  stored as a squad gets nothing from the game, near or far; then it isn't announced.
- Known limits: the green marker ignores the map's filter for secondary tasks (fixed names in the engine), WearableDevices' own spot list doesn't have it.
- Money: GAMMA's `reward_random_money` multiplies by the level the player is on; the table is read with `debug.getupvalue` from `xr_effects.reward_random_money`; used for the giver's level.
- **MCM** `atue/`: ten switches, ids of the original. **Fixed**: colours, counter position.

## Waypoint and Map Pins

- Typing (3.3.1): `pdax_pda` wraps `level_input.on_key_press` and `on_key_hold`; while `is_typing()` no `on_before_key_press` is sent. Example of what it stops:
  GAMMA Overhaul for Attachable Tacticoolness, "Attachment view: Close other menus first". `on_key_press` is already silenced by `KEYS_UNLOCK`.
- The name label uses text windows: a static ignores font and alignment of its node.

- 65 (from `paw-lite`, 2.1.0): **MCM** `pawsys/` (up to 3.1.0 `pawsys/pawgen/`); file names, MCM id and save keys are Catspaw's. Removed on purpose:
  HUD markers, hotkeys, cartography, ping, autotag. Related: 329 Fair Fast Travel, 413 Milspec PDA, UI Rework (patches
  both windows by control name: keep the hidden `check_*` controls), 287 Massive Text Overhaul. Reviews: `docs/reviews/`.
- Interaction Dot Marks (452) finds our script by its name and calls `hide_hud_pin`, `marker_dist_shown` and `marker_hint_shown`
  unchecked (player crash, fixed in 3.0.0): keep these empty functions. Its body badges (`bodies_use_paw_patches`, off by default)
  use textures only 330 defines. While 330 is enabled, its copy of `utils_catspaw_hudmarks` loads, not 452's.
- Pins (Expand, 2026-12-19; from 2.7.0): fewest sprites of the original. A pin has an optional **name** (label above it,
  modded exes only), an optional **description** (the game's map hint; none, no pop-up) and an **icon**. Right-click map,
  "add pin" opens the window; the pin exists after OK. Ten icons, one `ui_icons_paw.dds` of 256x256
  (`tools/waypoints/make_pin_sheet.py`; list in `catsy_paw_mcm.pin_icons`): **MCM** one switch per icon (all on); the last
  icon saved is the next default (save key `pawdata.last_icon`, **fixed**). No colours, lock, label switch, icon sets,
  HUD indicator, stash conversion. Textures from the original that are gone: `paw_hud_assets`, `ui_icons_paw_body_marks`,
  `mcm_screenpos_preview`; windows use vanilla textures only. Old saves: a pin with an icon we no longer ship gets
  `paw_pin_redmodern32`; the removed spot names stay defined in `map_spots_paw_pins.xml` as aliases of it (the game loads a
  saved spot by name before any script runs).
- `tools/waypoints*strip.py` made the files from Catspaw's original; since 2.7.0 they are edited by hand and the generators
  are history only (they would bring the removed parts back). `tools/waypoints/paw_sheet_demo.py` draws a labelled sheet.

## PDA frames

- 04 also frames the Contacts portraits (NPC frame) and Encyclopedia pictures (double line; achievement articles: notches at two
  opposite corners) after Expand's choice B/C (2026-12-16); MCM `pda_frames` (on). Pieces by `tools/make_pda_frames.py`. The statistics tab of our `soc-style-pda` (leaderboard: NPC frame, achievements: notched ring) is framed too
  (2026-12-16, wraps `socpda_stats_tab:InitControls/OnOpen`; not tested in game). The engine's own Statistics tab is built from XML: not framed. Message history: `modxml_zzz_hpio_log_frames.script`
  adds the notification frame as `auto_static` children of the picture node (DXML; MCM `pda_frames`, applies after a load).


## HD Map polish

less grain and sharpness at 30% strength; worn roads, concrete and
  overgrowth stay. `tools/hdmap/mix_hd_sets.py 0.3 <new package>` mixes the old maps (HD-Map 0.2.4) with the full polish (HD-Map 0.3.0,
  `build_hd_sets.py`, rejected at 100%), mip levels included. Another strength: example first (`example_strength.py`). Check:
  `check_mix.py`. Keep both packages in `reports/`. `check_hd_sets.py` and `compare_light.py` fit the 0.2.4 builder (git) only.

## Installer pages

- One feature per page (Expand, 2026-12-26, 3.0.6; a compact five-page layout was rejected as too crowded). Order: Language, Better Tasklist,
  Better Contacts, Better Taskboard, Expanded PDA Statistic, PDA Relations Redesign, PDA Notes, Expanded Notification Sounds, Waypoints (65), HD Map
  (one of three), HD PDA pictures, PDA Screen Shader, Mouse cursor (two pages, the second only with a new cursor: no scroll bar in MO2; 3.0.7), Patches for other mods (Redux × Meadow, Living Devices, Fatal Error yes/no), two
  Fatal Error pages, Credits (last).
- Text of an option: mods to disable first, on a line of their own (`t`, `off`). Group name: feature, then "- credits: <authors>" without the names
  of their mods (`credits`). Same authors in MCM (`hpio_mcm`, end of the page General, and the green `credits` line of a part's page), the readmes, README.md
  the lines of the Credits page (`THANKS`) and the picture (`credits` in `pictures.py`): change all of them together. Not credited by Expand's decision: UDE's author, Advanced map scale, Redux X Meadow.
- Always installed, no option: 02, 03, 04, 06, 07, 08, 60, 62, 64 (MCM switches them; since 3.0.5 for 04, 06, 60, 62, 64, since 3.0.6 for 02 and 08).
  Statistic, Relations, Notes and Sounds are options and have an MCM switch too (Expand). Pictures of the former options: `docs/images`.
- Part 65 was hidden from the installer from 2.8.2 to 2.14.4 because of the Interaction Dot Marks crash.
- Pages exist once per language; files install through conditions that check language + option, so a hidden page installs nothing.

## Installer pictures

game screenshots (`src/fomod/images/shot_*.jpg`, 1280x700, shared by EN and RU; one picture per option, a FOMOD plugin cannot show more) for tasklist, contacts, taskboard, sounds (MCM), statistic, relations, notes, zoom, Living Devices and the far-away portraits; the rest are drawn by `tools/installer/pictures.py`. Missing real shots: `docs/installer-screenshots.md`.


## Picture options

Moved from `CLAUDE.md` 2026-12-22, unchanged text.

- **MCM** page `pdax_pictures` (`portrait_scale` and `message_*`: `pdax_messages`; up to 3.0.8 all on `hpio`; `hpio_mcm.get(key)` knows the page): switches `quest_pictures`,
  `offline_portraits`, `frames`, `notify_frames`, `pda_frames`, `crosshair` (all on), `notify_frame_style` "bevel" / "plain" (bevel), `portrait_scale` 0.5-3 (1), `message_font_size` -1-4 (0), `message_header_above` (on), `message_header_brightness` 30-100 (85),
  `brightness` 60-220 (140), `crosshair_opacity` 20-100 (90). `00 Core` (`hpio_mcm`, strings) is always installed;
  the page lists only installed parts; without the core the parts stay off.
- Profile `Claude Test` (2026-12-16): no file of ours replaces a winning file of another mod, apart from the merged ones
  (textures not checked).

## HUD messages

Part 07 (`modxml_zzz_pdamps_portrait.script`), through DXML and `on_news_received`.

- List `sp_log_list` (`messages_window.xml`): the bottom edge stays (y 635), the top goes from 365 to 0. **Fixed**. The engine removes a
  message that isn't completely inside the list. Scroll bar: the game's own `hidden` profile of `scroll_bar.xml`.
- Font: the engine has no text scale, only fixed fonts, so the slider moves the layout's font along arial_14, letterica16,
  graffiti19, letterica25, graffiti32 (1080p heights: 16/22/26/38/43 px in base GAMMA, 15/20/27/30/39 with UI Rework G.A.M.M.A. Style). Base GAMMA's
  layout starts at letterica16, UI Rework's at arial_14 (so -1 changes nothing there). Below 1024 px screen height the first three are equal.
- Header above the text (`message_header_above`): the text moves to the portrait's left edge (right edge kept) and below the header row;
  time and caption are centred on the portrait (**fixed**, gap 3 units).
- Sender lookup (3.1.1; Expand's OK for the scan, 2026-12-26): a caption without faction or location is completed from the living NPC with that name:
  `db.OnlineStalkers`, then all squads (`pdax_ude_perf.each_squad_member`; the same walk took 2.0 ms in the UDE test, this lookup is not measured). Names no squad member has are
  not searched there again until the next load. Two people of one name: no location, with different factions no change. **MCM** `senders_nearby_only` (off).
  AlifePlus and many quest mods send the name alone; UDE's conversations use `st_faction_*`, companions "name, Companion" (kept).
- Second row: patch, name, faction (Expand, 2026-12-26, 3.1.0; before: faction, name).
- Header brightness (`message_header_brightness`): percent of (255, 232, 219); the game's `ui_5` (135, 123, 116) is 53% of it.
- `pdax_news_header.sender_place(caption)` (3.0.0) is read by "UI Patches by Expand" to size its dark panel: keep the name and the result.
- Two-row header (Expand, 2026-12-22; `pdax_news_header.script`, **fixed**): time + location, then patch + faction + name. Only for captions
  "name, faction" whose end is a known `st_dyn_news_comm_<faction>_6` text. The caption holds no sender object, so the location comes from wraps of
  `dynamic_news_helper.GetCommunityDescription` (index 6, called with the sender) and `GetPointDescription`, kept by name: it is the place at writing time
  (news wait in a queue). Unknown, or older than 5 minutes (real time, **fixed**) = time alone. If building the rows fails, the one-row header stays (one log line). The caption widget is hidden, not changed: Wearable Devices reads its text.
  Patches `ui_mm_faction_*`; traders (community `trader`) get the patch of `faction` in their squad's
  section (Expand, 2026-12-22), none when it is unknown; zombied has none.
- Message history (Expand, 2026-12-27, 3.4.3): its entry gets "name, faction - location" through `game.update_pda_news_from_uiwindow`, which finds the entry by its
  time only: not during a conversation or for a second message in one frame. No faction patch there (Expand): the rows are engine windows, and Quark 1.5.5 has no `FindChild`.
  Spacing, line and check boxes: `modxml_pdax_header` (00), **fixed**.
- Disabled mod 449 (Dynamic Aspect Ratio Tweaks) scales the same list; not checked together.

## Picture decisions

- Painted HD pictures only (Expand, 2026-12-16). `hand_watch`, `device_torch_nv_1/2`, `rioc_*`: our own models after
  GRIP's icons; `guitar_a`, `harmonica_a`: the game's models, fixed up (`tools/quest-items/models.py`; `docs/quest-pictures.md`).
- **Fixed**: frame corner colours (`taskboard_icon_frames.script`). Notifications: the bevel (default) shows a dark triangle over the game picture, accepted (Expand, 2026-12-17). Contacts portraits: plain frame, no cut corner.
- Notification pictures: the engine crops wide ones; `pdax_news_items` (00) shows them whole. **Fixed**. Don't redraw
  the pictures for that (Expand, 2026-12-17). The message history keeps the engine crop.
- 04 also frames the task cards of PDA My Tasks (wraps `pda_map_tasks_row:Fill`; MCM `frames`); a squad giver gets
  its first member's portrait (`offline_portraits`).
- 04 and 05 are independent scripts on the same cards: each acts once per picture; 05 keeps the cut texture rect.

- Storyline compass: `tools/story_compass.py`; put it in again after a full rebuild (`docs/notes.md`, "Rebuild").


## Remote report of Immersive Tasks (Expand, 2026-12-20; coded, not run in game)

- Covered tasks (bounty, location) stay at stage 0 until reported, so the stage rule can't apply. `pdax_tasks.can_turn_in` asks
  `imt_core.remote_mode(id)`: "on" (their MCM `imt/remote_report`, default on) = turn-in allowed from the first moment, the stage is not checked;
  "off" = refused with reason `imt_in_person`; nil = not covered, the old rules. Giver dead, `pda_tier` and the other checks still apply.
- `pdax_tasks.turn_in` reports through `imt_core.report_remote` (timer, truth check, lie rules are theirs; no target-PDA bonus) and returns
  `done, answer` (`{ text, name, icon }`, the giver's own words). Too early = `false, answer`, nothing completed.
- Contacts (`pdax_dialog.finish`) says the answer in the conversation, a refusal ends with "close". The tasklist without Contacts shows it with
  `imt_core.announce`. Every giver is reachable from the PDA whatever the real distance (Expand).
- Covered tasks are never "ready" (that would show the target's state); the Contacts button comes from `pdax_tasks.is_remote_report`, the tasklist's from `can_turn_in`.
- The reward compensation (`compensation_percent`) applies as to any PDA turn-in (Expand: acceptable).
- Tests: `tests/unit/remote_report_test.lua`, two cases in `contacts_test.lua`. Rules and API of the other side: Immersive Tasks `docs/notes.md`, section 12.

### Advance payment (Expand, 2026-12-22; Immersive Tasks 1.2.0; not run in game)

- `pdax_tasks.advance_mode(task)` = "ask" / "pay" / nil and `advance_debts()` ask their script `imt_advance`; rules and words are theirs.
- Contacts: button `btn_advance` in the task row (four buttons fill 458 of 476); `pdax_debt_row` for the debt of a cancelled task, whose giver is
  listed while it is open (`e.debts`). Conversations: `pdax_dialog.start(id, "ask" / "pay", giver)`, `start_debt(debt, giver)`.
- `pdax_tasks.pda_allowed()` = true; part 80 replaces it with its PDA model rule.

### More pay (Expand, 2026-12-22; Immersive Tasks 1.4.0; not run in game)

- After a turn-in `pdax_dialog.more_pay` adds the lines of `imt_bargain.options()` (acts "bargain", "threat"); `imt_bargain.try` answers. Rules,
  words and settings are theirs. Only in Contacts, not when the tasklist turns in directly, and not with the unknown contact (its id 0 is the player).
- `pdax_tasks.pay_item_compensation` pays through `imt_bargain.pay_uncounted`: money for items is no base for the extra pay.

## PDA Screen Shader

- Merged from PDA Screen Shader 0.5. Fatal Error's PDA models name their own shaders `pda_overlay_0..5` (one per PDA: 0, 1 and Getac, 2, 3, black,
  milspec and new), so replacing `pda_overlay` alone never reached them.
- 89 ships those six with Fatal Error's thresholds and noise as defines; the code is in `pdax_pda_screen.h` (61). With the effect
  switched off in MCM they look like Fatal Error's, except that rain drops bend the picture (Fatal Error computes that and drops it).
- The `.s` files use the vertex shader `pda_overlay`: the glass needs its world position. `afterupscaling` exists in Quark only, not in
  the baseline engine, so it is checked before the call; otherwise `distort`, as in Screen Space Shaders 23.
- No `ssfx_taa_jitter` in the vertex shader (the separate mod had it): neither Screen Space Shaders 23 nor 24 jitters this screen, and the
  pixel shader masks it out of TAA.
- Scanlines, RGB mask, color fringing, refresh bar and flicker were removed in 2.13.0 (Expand, 2026-12-24: every slider that Expand had at 0). `lines` stays: it scales the glow
  and the matte blur. `pss_hook_crt` keeps its arguments and only draws the vignette. Bus lane: 5 rows since 3.5.0.
- Without Shader Bus the shader uses the defaults in `pss_common.h`; keep them equal to `pda_screen_shader.defaults`.
- Another mod's stub `pss_hook.h` must load above (lower priority than) PDA Expanded.

### Screen look (3.5.0)

- Expand (2026-12-28) wanted pixels and color fringing back, "but better made". The looks Subtle, LCD, Custom and Off are gone since 3.5.11.
- `pix_*` in `pdax_pda_screen.h`: the picture is sampled per display pixel (4 taps), gaps and stripes are the exact covered share of the screen pixel, fringing in 5 spectral steps growing from the middle.
- The grid is locked to the monitor's pixels (`pix_lock`, `SV_Position`; 3.5.5): a cell is a whole number of them. Fixed to the glass (until 3.5.4) a cell of 1.9 pixels beat with the monitor's
  own, and Expand saw ripples when the hands swayed (his clip of 2026-12-28, bands 15-20 pixels apart). Do not tie the grid to `I.tc0` again. Numbers: `reports/pda-355/lock.py`.
- `SCREEN_BOTTOM` 0.9577 (3.5.5): below it the UI picture shows the 2D PDA's case; the 3D screen reaches just past it.
- **MCM** `resolution` (3.5.11, Expand; replaced `look`): a MCM preset 1080 / 1440 / 2160 that moves `rows` and `grid`: 650 / 0.65 (his own values on 1080p), 400 / 0.15, 480 / 0.2 = cells of 2, 3 and 4 screen pixels
  with the same visible strength (`reports/pda-358/lock2.py`, monitors of one size at 60 cm; not seen on real 1440p or 4K screens). The other sliders are shares of the screen. The sliders always count; first values by screen
  height (limits 1260 and 1800 lines), MCM saves them at the first read, so a later change of monitor needs a click. `look` 3 (Custom) hands its values over, 0 (Off) = grid and fringe 0.
- Frame of Fatal Error's screens (3.5.11): the case covers up to 2% of the screen, more on one side than on the other, so the black frame painted in the UI picture came out uneven. `pda_window_get` leaves it out and
  draws one of `FRAME_WIDTH` inside the opening. Numbers per model: `tools/fatal-error/screen_opening.py`; again when Fatal Error changes a model. Shaders 0, 1 and 5 serve two models each, told apart by the corner's x.
- Kulon (3.5.11): the engine fades the display in over 0.75 s (`pda_params.x`, `CPda::UpdateCL`). Behind the half clear screen its case is shiny (gloss 85 of 255 in `item_kpk_bump`; the other models 0 to 12), which showed
  as a white flash. The screen now covers the case at once and gets brighter from black.
- Glossy screen (3.5.6, Expand: A and C of `reports/pda-355/gloss.png`): **MCM** `gloss` (0 off, 1 sheen, 2 sheen + edge; default 2) and `gloss_level` (default 1; both Expand, 3.5.11; 0.5 = the picture he saw), row 4 z and w. Painted, reflects nothing.
  Window bands (B) were dropped. The screen is one rectangle of the UI picture, u 0.1113-0.8885, v 0.0473-0.9632, on all PDA models of Fatal Error 1.8 (the vanilla model was not read) (`reports/pda-356/ogf_uv.py`). Tilt and light limits are not tuned in game.
- Option ids `resolution`, `rows`, `grid`, `fringe`, `screen_flicker`: up to 3.5.10 `look`, `pixel_rows`, `pixel_grid`, `fringing`; `flicker`, `chroma`, `mask`, `scanlines`, `refresh` of 2.10 may still be saved in MCM with other ranges.
- The twitch of 3.5.0 (every 11 s, torn strip) was removed in 3.5.1 (Expand, 2026-12-28).
- **MCM** `fe_line` (off since 3.5.3; row 4 y; 3.5.1, Expand): the moving line of `screen_distort`, also during emissions. Measured in Expand's clip: 0.2 screens per second = `FE_LINE_SPEED`. Like `sunlight` and `dirt` it also counts with the effect switched off.
- Flicker (`screen_flicker`): fixed times in the shader, MCM strength only; works with every look; only the slow breathing since 3.5.5 (Expand wanted the rolling band gone). Emission and psi glitches are the game's and Fatal Error's own.
- **MCM** `reflection_level`, `frost_level` 0-1 (3.5.2) are shares of 3 and 2 (`FULL`), `roughness` starts at 0 and is sent as 0.05 at least; `lines` and `pixel_rows` 0-1000 (500 in the middle; sent as 50 at least).
- 3D PDA only; the hooks for Vektor and Promin still draw only vignette and glass.

### Dirt and sunlight (3.3.1)

- Fatal Error's glass (`pda_screen.ps`, the same file in 1.7.9.6 and 1.8) draws white dust and a lens over the picture, at full strength in bright scenes: that is the haze
  (read from the code, not measured in game). Part 89 has a copy that limits both with `pss_sun_strength()` (Shader Bus row 2 w, **MCM** `pda_screen_shader/sunlight`, 0.4) and
  caps the blot at UV (0.4375, 0.775). Every point of the clean glass texture is white with an alpha of 0.17 to 0.39 (mean 0.29), and Fatal Error draws it twice in the sun:
  about half of the picture turns white, with or without our effect. **MCM** `dirt` (1; row 3 x, 3.3.2) scales the alpha of white texels only. Compare the copy when Fatal Error changes the shader.

## Map Icons

- **MCM** `pdax_map_labels/map_icons_size` 50-200 (100), map and minimap, read once per game start; ×1.15 without a frame is **fixed**.

- Styles since 3.1.0 (Expand, 2026-12-26): **MCM** `pdax_map_labels/map_icons_style` (map and minimap, game restart) and `compass_icons_style` (D.O.G.M.A
  parses its list at every load), each coloured (framed) / plain (same colours, no frame; 3.1.1) / pale / white / game (coloured); the switch `hpio/map_icons` off becomes "game" for both. Plain, pale and white are symbols without a square:
  with a baked shadow on the map, `_compass` with a slight one (Expand, 3.1.1; D.O.G.M.A's own is a copy .5 units off, hardly visible; it applies its own opacity).

- Round frame since 3.5.2 (Expand, 2026-12-28), default on map and compass: the value `coloured` now means round, so saved defaults follow; `square` is the frame of before. Symbol 54 of 100 in the circle, 64 in the square.
- Symbols list (3.5.2): rows of `pda_tasks*.xml` are found by their text id, rows for `quest_npc` and `actor_sleep` are added below the medic; style "game" leaves the list alone.

Part 64 (Expand, 2026-12-25): pictures for the nine spot types `ui_pda2_{trader,barman,mechanic,medic,scout,quest_npc,special,actor_sleep,actor_box}_location`.
- Look chosen by Expand: dark square, frame and symbol in one muted colour per role ("F"). Rejected: teal ring, solid badge, shape by group, bright
  colours, and F with a dimmer frame, larger symbol and tinted ground, also in five group colours. Mockups: `reports/map-icons/`.
- Texture and description: `tools/map-icons/make_map_icons.py`, never by hand. Sprites are 2x the 19 and 14 units of the spots, one mip level.
- `modxml_zzz_pdax_map_icons` sets only the texture names. DXML callbacks run in the order of the script names, so it comes after AlphaLion's
  (`modxml_AL_MapSpots*`, base GAMMA), which sets the same nodes.
- Leaders (`special`): exclamation point since 3.0.3 (Expand), in place of a crown.
- Minimaps (SquareDOV, Modular Compass Minimap) use the game's spots, so they need nothing. D.O.G.M.A's compass names the pictures itself.
- No star as a symbol: it is AlphaLion's squad leader. The engine's filter "Important objects" doesn't hide barmen and `special` (`UITaskWnd.cpp`).
- Not changed: companion, player mine, the contact marker of part 11 (game's VIP picture).

## Map Labels

Part 62 (2.12.0; Expand, 2026-12-23). PDA Map Location Labels and Faction Icons 0.4.3-c was only the idea, none of its code is used: it
creates `script_zone` objects for its extra labels and forgets them after a load, which fills the 65k object limit.

- Never create game objects for a label. A place without a smart terrain gets none.
- Level names: engine labels (`UIMap.cpp`, `label*` keys in the level's section, `mod_game_pdax_map_labels.ltx`), text ids of `st_levels.xml`.
  The switch is the console command `pda_show_map_labels`, sent only when the MCM option changed (the exes' options have it too).
- Place names: `game.translate_string(<smart name>)` (vanilla fast travel names); no translation = no label.
- Spots are non-serialized and exist only between the infos `ui_pda` and `ui_pda_hide`: `CMapManager::Update` updates and sorts every spot
  in every frame, also with the PDA closed. 8 are made per frame. The spot is an invisible 1x1 point; text and patches are its children.
- Patches: squads whose `current_target_id` is the smart and `current_action` is not 0 with another `assigned_target_id` (= walking away; after a load it is 0 with none, those count), faction of the commander, sorted by people; read once per PDA opening.
  Only factions with a weight above 0 in the smart's `props` (`simulation_objects_props.ltx`; `all` or `all_stalker` above 0 = every faction) get a patch (Expand, 2026-12-23: "both combined"). The weights only raise a target's priority, so other factions do visit.
- One base can be several smarts with a single name (Freedom: name on `mil_smart_terrain_7_12`, people at 7_7, 7_8, 7_10). A smart without a name and with `base` above 0 lends its people to the nearest
  named smart of its level within `BASE_RANGE` (**fixed** 130 m; 7_10 is 122 m away), only factions that both attract. Checked with the 1.5.3 `all.spawn` positions.
- Patches end 4 units above the name (`PATCH_BOTTOM` 3; Expand, 2026-12-25; was 15), so they can cover an icon that stands exactly on the place.
- Patches have a soft shadow all around (**fixed**; Expand, 2026-12-25): the patch itself in black behind it, three times, larger and fainter (`SHADOW`), so it has the shape of any icon set. Rejected: outlines, plates, one rounded square for all; the size stays the player's choice (`patch_size`), never a fix for visibility.
- Brain Scorcher (**fixed**; Expand, 2026-12-25): without the info `bar_deactivate_radar_done` only `monolith` and `greh` are shown on `l10_radar` and `l10_red_forest` (`can_live`), in patches and level info.
  The simulation does send others there; only the display changes. The game sets the info at the start when story mode is off or the player's faction is immune.
- A level's name is drawn with its own map, so the map of an overlapping level can cover it (`pripyat` under `l11_pripyat`, seen in game): offset 28 keeps the text clear at the smallest zoom.
- Level names have no shadow in the engine. `label_offset_x/_y` move six of them to dark ground near the centre (chosen on the HD Map pictures); a spot can't replace
  them, because the engine hides spots only below a zoom, not above one.
- Patches follow the PDA (**MCM** `patches_follow_pda`, on; Expand, 2026-12-24), rule in `pdax_pda.faction_rule` (00): `item_milpda.actor_pda_can_see_mapspot`, without Milspec PDA Fatal Error's `show_map_squads`,
  with neither every faction. On all levels, unlike the game's squad markers (Expand's choice). Off = every faction.
- **Fixed**: zoom 3 (the one of the game's small markers) is the border between level names (`label_scale_max`) and places (`scale_min`); colours, offsets, 3 patches at most.
- **MCM** `pdax_map_labels/`: `area_names`, `location_names`, `name_size` (small, normal, large = `arial_14`, `letterica16`, `letterica25`; 3.5.2), `text_opacity` (90), `patches` (on), `patches_follow_pda` (on), `patch_size` (100), `only_visited` (off; hides names and
  patches; the game's record of visited smarts, within 50 m).

### Level info and circles (2.14.0; Expand, 2026-12-24)

- `pdax_level_info.script`: our pop-up of a level, only on the fully zoomed out map (Expand, 2026-12-25). Works out map size and level under the cursor every 50 ms while the PDA is open
  (Expand's OK, this use only): the engine exports neither. Facts are read once per PDA opening, at the first pop-up; people and mutants count on the level the squad is on now.
- Nothing is tied to one map: levels and rectangles come from `game.ltx` as loaded (`level_maps_single`, `global_rect`, the engine's own source), names from the texts, places from the simulation.
  A level that another mod adds or moves works by itself (inference). Only the drawn names (`mod_game_pdax_map_labels.ltx`) are a fixed list with offsets for our pictures.
- **MCM** `level_info` (on). Pop-up: on = ours; off = none while `area_names` is on; both off = the engine's (no spots then).
- **MCM** `mutants_need_upgrade` (on; Expand, 2026-12-25), `pdax_mutant_forecast.script`: mutants only on a PDA with the item `pdax_mutant_database`: population on every model, species still from step 3. Off = by the steps alone.
  First completion of `yan_stalker_sakharov_task_4` gives one, then Sakharov stocks one per `trader_on_restock` (GAMMA's). **Fixed**: price 15000; bound to one PDA by its object id and section (saved in `m_data.pdax_mutant_forecast`; the game sends no unregister event for PDAs, class `D_PDA`, so removed ones are dropped after a load);
  farther than 10 m from Sakharov = turned in from the PDA: no item, only the shop. Earlier completions don't count. With the option or `level_info` off, a completion does nothing.
  The item inherits the game's unused `itm_guide_usb_2`, so it has a picture in the base sheet and in GRIP.
- **Fixed** steps by PDA section (`STEPS`): 1 no amounts, no mutants; 2 both; 3 also up to three dominant species; unknown models and no PDA = 1. `patches_follow_pda` off = step 3
  and every faction. `patches` off = no factions here. Fatal Error's own `tier` key is another scale.
- **Fixed**: rats and tushkanos count for the population but are never named as dominant (Expand, 2026-12-25).
- **Fixed** words: 1-5 low, 6-15 average, 16-30 elevated, 31+ high, for mutants ("population") and for people ("presence"; Russian "численность") (Expand, 2026-12-25). First guess, not yet compared with a real save.
- Stashes: filled entries of `treasure_manager.caches` that have one of the three stash markers; works without `map_get_all_object_spots` (Quark 1.5.5).
- Look: `InitFrame` with `ui_icons_PDA_tooltips`, as the engine's hint (`map_hint.cpp`). A plain static has no texture of that name and came out dark blue.
- Finding the map, the same way on every engine since 3.0.0 (Quark 1.5.5 has no `FindChild`): one invisible spot per level (`pdax_map_anchor`) on a smart terrain. A spot's
  `GetAbsoluteRect` minus `GetWndPos` = the corner of its level's map = the global map's corner + `global_rect` x zoom (x also x .75 on 16:9); two levels give corner and zoom, later one in view
  is enough. A spot out of view has absolute = local position (all measured in game).
- The spots also keep the engine's name box away (`hide_engine_popup`): 6000x6000, `disable_hint`, `location_level` -4, disabled for the mouse. The engine's hint belongs to one window at a time;
  a spot takes it before the level does and shows nothing, the game's own markers stand higher and still take it. The level under the cursor when the spots come had it first, so the cursor
  goes to x = 0 for one frame and back. The spots' place is added to every right-click menu, so `pda.property_box_add_properties` is wrapped and skips it unless the cursor is on it.
- Overlapping rectangles (Cordon / Meadow, the two Pripyats, NPP North / Generators): the level with the smart terrain nearest to the cursor. Such a level gets a second 1x1 spot (`pdax_map_point`):
  two places give the scale of its map, so all its places are known. The engine itself just takes the first by name; 2.14.4 took the smaller rectangle (wrong over Cordon's north).
- `CUIWindow:IsCursorOverWindow` on a spot doesn't tell the level: the engine checks only the spot's own rectangle.
- The window is made by `CScriptXmlInit`, so the engine owns it; the reference is kept only while the PDA is open.
- Circles (`primary_object`): pop-up off (`disable_hint`) when a label within 200 m on the same level has the same name or one contains the other. The engine can't turn it on again: the spot is made anew.
  Between zoom 1 and 3 such a circle has no name. Its right-click menu has the level's name as title. Circles whose names differ from ours keep their pop-up.

## Sun glare behind the PDA

- The engine draws lens flares and the glare last (`RenderFlares` in `phase_combine`), without a depth test, and checks the sun with a ray
  that ignores the hands, so they covered the PDA. `effects_flare.s` + `pdax_sun_flare.ps` (00 Core, always) read the depth at 13 points
  around the sun: nearer than 1 m = covered. **MCM** `hpio/sun_glare_fix` (on), sent by `pdax_sun_flare.script` through the Shader Bus (in the baseline engine too; without it the fix stays on); the distances are **fixed** in the shader. Works only while `pda_params.x` > 0 (display on).
- Every Fatal Error PDA model has solid geometry behind its screen, so the depth is there although the screen itself writes none.
- `effects_flare.s` replaces the copy of Anomaly 1.5.3 Shaders Fix (the game's own, unchanged). The first name in `shader:begin` is the vertex shader.
- Not touched: `ogse_sunshafts_final.ps` (sun shafts of the sky around the PDA; Atmospherics and Lunar Permanence ship it).
- Compiled offline with the game's headers, with and without Screen Space Shaders + Atmospherics, MSAA on and off. Not run in game.

## HD Map choices

- Four choices since 3.1.0 (Expand, 2026-12-26). **Optimized** (133 MB): 70 + `74 HD Map Optimized`, the global map as BC1 (`light_global_map.py`, after `ground_detail.py`). **Enhanced** (243 MB, recommended):
  70 + six full-size levels from 72 as single files (`FULL_SIZE` in `make_fomod.py`): the levels where half size is less than GAMMA's own map. **HD** (509 MB): 70 + 72. **Keep**. GAMMA's own maps: 181 MB. Redux X Meadow: 71 with the first two, 73 with HD.

- HD Map (Expand, 2026-12-19): only the sharp maps with clouds ship (`70 HD Map`; package HD-Map 0.3.1, copied by
  `tools/hdmap/import_maps.py <package>`, never edit by hand). Page "HD Map": checkbox "HD Map"; off = we don't touch the maps.
  Next page "Redux × Meadow HD Map" (only with HD Map on): adds `71 HD Map Redux X Meadow` over 70; always selectable (Expand, 2026-12-20; no file check: it was greyed out for other builds of the mod "Redux X Meadow", which is not base GAMMA and not
  the stock Meadow map). Dropped: other resolutions, no clouds, "None".
- Half size since 3.0.2 (Expand, 2026-12-26): levels up to 2048 px, the global map 4096x8192. The engine loads all level maps and the global map
  together and keeps them (its texture list: 573 MB with the full maps). `import_maps.py` drops the largest mip level (`tools/dds_small.py`, no
  recompression). Seen at 1920x1080: no difference at zoom 2, slightly softer at 6, clearly softer at 15 (`example_half.py`). The full-size
  package is `reports/HD-Map-0.3.1` (also in git, 3.0.1).
- Ground between levels (3.0.4; Expand, 2026-12-26): the global map comes from a 4096x8192 picture, its 8192x16384 version was only enlarged. `ground_detail.py` adds the grain of
  our level maps, piece by piece where the coarse shape fits (brightness only, strength **fixed** .8), not on water and clouds, less on concrete. 70: 4096x8192 BC7 (43 MB); 72: 8192x16384 BC1 (85 MB).
- Detector glow (part 100): the four dimmed textures of Living Devices ship at 1024 px, made by `tools/dds_small.py` (85 MB less to 5 MB).

## Pocket PC screen (102, 3.0.3)

- Fatal Error's `dev_pda_0_hud.ogf` shows the 16:9 PDA picture with an aspect of 1.52, its other PDAs with 1.77 (measured from size and UV of the screen quad). Seen as a
  map circle 17% too tall. The tool lowers the screen and closes the gaps with two flat plates; case, hands and animations unchanged. Ncenka is too busy to change it (Expand, 2026-12-26).
- Built from 1.8 hotfix 2 (same screen in hotfix 1; 1.7.9.6 not compared). Build it again when Fatal Error changes the model.
- 3.3.1: the glass is scaled with the display's factor, not by its own texture (that halved it: a grey rectangle in the middle). The plates use clean metal of the case texture;
  the old bars showed the mirrored logo of the bump map. They reach from the flat front of the case over its chipped edge to the screen.

## Distance to a task (20, `pdax_travel_distance.script`, 2026-12-23)

- The global map's straight line is wrong: from the door of X-18 the lab is 1.1 km away on it, Dead City is 3.2 km from Rookie Village instead of 1.7.
- So: inside a level the straight line times `WALK` (**fixed** 1.5), level to level through the game's level changers (position and destination come with the object; a step
  adds its gap on the map). They arrive through the callback `server_entity_on_register`, so no scan, and levels changed by other mods work too.
  Checked with the 1.5.3 `all.spawn` (`tests/unit/level_changers.lua`): the changers lie within about 50 m of the transitions the player uses.
- Eight changers are left out (`LEFTOVERS`): Call of Pripyat's guide jumps, no transition in Anomaly; they made Jupiter - Zaton 0.6 km instead of 1.3.
- `WALK` (**fixed** 1.5, Expand 2026-12-25). Measured on the game graph in the `all.spawn` of Redux X Meadow 1.6 (paths of NPCs / straight line): median
  1.43 over all levels, 1.33 to 1.37 from Rookie Village to the Army Warehouses.
- `GAPS` (**fixed**, Expand 2026-12-25): a transition adds the distance between its two ends on the global map picture. Both ends placed with the levels'
  `bound_rect` (`level.ltx`) and `global_rect`, scale 3.64 m per unit (most levels), checked by eye on `ui_global_map.dds`. Other changers (mods; Redux X Meadow 1.6
  adds 8 around Meadow) = `NEW_GAP` 150 m. An end on an underground (`weathers` not `atmosfear`) = `LAB_GAP` 30 m.
- Routes the player hasn't unlocked (`txr_routes`) count only when there is no other way. This matters only in games started with the routes option off;
  it is on by default (`opened_routes`), then every route counts. Checked again after 5 s, so a route bought from a guide counts.
- A card without a location line gets one when the level is known: saved task data, a level name or story object in the task's `target` line, or
  `PLACES` (New Tasks offers whose conversation names the place, with the spot of the first stage; "Mystery of the Swamps" starts in the Army Warehouses,
  "Urgent Orders" at Yantar's bunker). None for fetch tasks, "Brain Game", "Gambling with Life" and "Vengence Amplified": any place will do.
- Own level: metres in a straight line without `WALK` (Expand: 1.5x would look like a bug there), in hundreds rounded down ("~300 m" for 373; Expand, 2026-12-25), "near" below 100 m, no number when only the level is known (faction and mutant hunts, "Cold-blooded Betrayal");
  Expand doesn't want a scan of all squads for it.
- Target: `load_var(actor, task_id)` (`target_id`, `smart_id`, `squad_id`); tasks that keep their
  target to themselves (intercept, corpse, mutant data): the level the card names, average way to its transitions.
- Not in it: the Rostok - Bar road point of `lc_custom` (base GAMMA, a script teleport without a changer); the way through Garbage is about as long.

## Kept from CLAUDE.md (moved 2026-12-23)

- 20: the redesign's `pda_16.xml` is left out on purpose: identical to base GAMMA's (293 iTheon) and it would replace Fatal Error's.
- Item notifications (00, `pdax_news_items`; Expand): wraps `news_manager.relocate_item` ("in" and "out"; while
  talking only the rendered picture's name is swapped in, through a stand-in `db.actor`); `on_news_received` shows the item's rendered picture (`texture()` of part 02), else its icon with a hard and a soft oval shadow on a background
  by the item's `kind` (Expand, 2026-12-23; `tools/make_news_background.py`, then `scanlines.py`), plus a +/- mark (`make_news_marks.py`). **Fixed**, no MCM.
- Dialog pictures are framed by DXML (04, `modxml_zzz_hpio_log_frames`, with the history), following `hpio/notify_frames`.
- Taskboard cards (20; Expand, 2026-12-23): reward column in gold, coloured text (`pdax_card_text`), distance in km (`pdax_travel_distance`), sort
  buttons (order kept in the save, `pdax_taskboard_sort`). **Fixed**, no MCM; `show_reward` hides the reward. Distance = walked way through the level
  changers, never the global map: `docs/notes.md`, "Distance to a task".
- Reward hook: `news_manager.relocate_money` is swapped during the task callback, payments stay untouched, because Yellow Stash
  Chance reads them through `dialogs.relocate_money`. It also wraps `xr_effects.pmap_compensate_*`: keep those names.
- Givers: `pdax_task_giver.script` remembers the NPC of the open dialog for tasks given without one (save key
  `pdax_task_givers`). Never write `task_giver_id` itself. **Fixed**, no MCM. Details: `docs/notes.md`, "Task givers".
- Contacts (11): `ui_pdax_contacts` (window, replaces `ui_pda_contacts_tab.get_ui`), `pdax_contacts` (people, save
  key `pdax_contacts`), `pdax_dialog` (conversation), `pdax_tasks`. Every remote finish and cancel goes through a
  conversation there. **MCM** `pdax_contacts/nearby_radius` 20-300 m (150), `turn_in_item_tasks`. Phrases: edit
  `tools/contacts/phrases.txt`, then run `make_lines.py`, never the XML. Suite: `pdaxct`. Rules, fixed values:
  `docs/notes.md`, "Contacts".

## Mouse cursor (part 63)

Moved in from the standalone Kanon Cursor Redrawn 0.3.0 (Expand, 2026-12-24). Not tested in game.

- `tools/cursor/build_cursor.py` writes the 36 `src/63 Cursor <arrow>_<sign>_<size>` folders and the previews (never edit
  by hand); the installer page is `CURSOR_PAGE` in `tools/installer/make_fomod.py`. No MCM.
- Skipped by Expand: rust metal, plain arrows, new designs (vortex, dial, glow), UA Herb.
- The engine samples only the top-left 40x40 texels (`UICursor.cpp`, `InitInternal`): higher resolution would be cropped.
- Frames: 64x64 uncompressed DDS, 36, 19 fps, the sign turns 10 degrees per frame.
- Credits: Kanon Team, Lord-Infernis, Mad55 (ModDB lists the addon as Public Domain, the uploader's label).
- Must win over other cursor mods (`cursor_kanon_team_more_variants arrow`).
- MCM tooltips (00, `pdax_tooltips`, 3.3.1): `utils_ui.UIHint` puts its box at the tip of the arrow (text from 15, 20 on: 26 barely touches it, 32 and 40 cover letters); we move it above (Expand, 2026-12-27). No room above (in the PDA: y under 39): below, by the size in `configs/plugins/pdax_cursor.ltx`
  of the installed cursor, 26 without part 63. **Fixed**, no MCM. Every `UIHint` box is moved, item cards and the engine's own hints are not.

## Faction networks (00, `pdax_networks`, `ui_pdax_networks`, 3.4.0; Expand, 2026-12-27)

- **MCM** `pdax_messages/messages_follow_pda` (on, listed with Milspec PDA or Fatal Error). "Can show" = `pdax_pda.faction_rule()`; without a rule or
  with the switch off the game's own channels stay.

| Sender | Received | Location |
|---|---|---|
| own faction, companions | always | always |
| neutral or friendly | always | if the PDA can show them, else "Position encrypted" |
| hostile; army, monolith, greh, isg unless own | if the PDA can show them | always |

- Always through (**fixed**): tasks, companions, traders, system messages, the channel "general" (forecasts, anonymous chatter). Traders' location: by their squad's faction.
  Texts may still name places; hostile factions can be silent for long (both accepted by Expand).
- How: `DynamicNewsManager.__init` gives `channel_status` a stand-in (metatable) that answers by the rule, cached 1 s; writes go to the game's table (UDE's
  `CheckFactionChange` sets its four private factions). `PushToChannel` drops the announcements of whole factions, which never ask `channel_status`.
- Public chatter (`SpamRandom`, "Communication Center", on "general"; Expand, 2026-12-27): a line signed by a known character of a faction follows that
  faction, mute list included; a refused one is drawn again, up to 20 times. Names: `st_pdax_chatter_<faction>`, by text and not by string id, because the
  numbers differ between English and Russian. Traders of no faction, loners and Prometheus (a Monolith voice in the open chat) always pass.
- Mute list: in the save (`m_data.pdax_networks`), not MCM; muted = not received at all; works with the switch off; the own faction can be muted.
- Buttons: attached to the engine's logs window at every opening of the tab, detached and deleted when the tab or the PDA closes (`ui_pda_hide`) and
  at `actor_on_net_destroy`, so the engine never holds windows of an ended Lua session. A panel is returned from `pda.set_active_subdialog` in place of
  the engine's window. Hidden children still take clicks in this engine: panels not in use get `Enable(false)`.
- PDA hacking: read-only, only with Milspec's `progressive_vis` and its functions `get_faction_data`, `is_blacklisted` (missing in 1.15.0, crash up to 3.5.1; there in 1.18.1); fields `get_faction_data(comm)`: `progress`, `req`, `unlocked`, `reset` (game seconds).
- Notices, every 60 s: explanation once per playthrough (**fixed**); 12 h before an access expires (**fixed**), **MCM** `network_expiry_warning` (on), not for
  muted factions, not when the whole access lasts 12 h or less.
- Decided against: injecting options into Milspec's MCM page, own lists per PDA, a tier ladder (Expand: the simple rule).

## UDE (00, `pdax_ude_perf.script`, 3.0.0)

- UDE (`dynamic_news_manager.script` with NPC radio conversations) looped `alife():object(i)` for 1..65534 in one frame, every 240 s
  at 50%, to find speakers. We replace `TickConversation` and `GossipAboutPlayer`; speakers come from `SIMBOARD.squads`. The rest is UDE's
  code (about 60 lines, permission given by its author, Expand 2026-12-25).
- Set in `on_game_start`: UDE creates its manager about 27 s after the load and keeps `self.TickConversation` in its timer.
- When other factions are available, half of the conversations are theirs (**fixed**; Expand, 2026-12-25), weighted by their number of possible speakers
  (**fixed**). Available = the player hears the faction ("Faction networks"), UDE has texts for it (not Renegades), at least 2 speakers. Switch off or no rule =
  own faction only. The option `ude_overhear` was removed in 3.4.0 (Expand, 2026-12-27).
- Own faction always includes its members in squads of other factions, as in UDE. Gossip about the player: own faction only (**fixed**).
- A Renegade player hears Bandits as their own faction, whatever the PDA and the switch (**fixed**; Expand, 2026-12-25): UDE has no Renegade texts.
  Only while `st_dyn_news_conversation_faction_renegade_1_turn_1` is missing (3.7.0): UDE Revised (ours) has Renegade texts.
- Gossip about the player (3.7.0): the reputation is looked up by its whole name (UDE's `string.match` gave "very good" and "really good" the tier of "good"),
  and it ends for good when `NewsToggle()` is true or the PDA has no charge at the next message. Same rules as `ude-revised`, `docs/rules.md` 6 and 9.
  Its texts: `GossipTexts(comm, kind)` of `ude-revised` when the class has it, else UDE's common ones.
  A line with a "_case" copy (`<id>_case`, UDE Revised 1.0.0-test9) is shown from the copy: its `%player_name:gen%` marks are
  filled by that mod's `urr_names.person` and `join`; without the copy the bare name goes in, as in UDE.
  Gossip picks 2 random members (UDE: always from the
  first 6 ids) and keeps ids, not server objects, between turns.
- Still UDE's: the full scan in `GossipPlayerJoinedFaction` (only on a faction change), and server objects kept between the turns of a
  conversation.
- `__ude_perf_patch` on the class: set by the standalone patch too, so the two never patch twice.
- Sound of news (50): our wrapper passes a sound key the helper doesn't know and plays the sound itself unless the helper returns false.
  Before 3.0.0 it needed `true`, so a mod whose wrapper lost the return value made all Zone news silent. UDE's and vanilla's obituaries,
  death reports and replies are sent with "no_sound": category `news_deaths`, **MCM** `pda_notif_sounds/pdans_news/news_deaths_snd`,
  "off" by default (Expand, 2026-12-25). Third field of `CATEGORIES` = a default other than "default". Other mods that send "no_sound" follow it too.

## Notes icon

- Drawn by `tools/make_notes_icon.py`.

## Task List button and the Axim case (3.6.0)
- Button between map and task list (Expand's pick C, light solid): `ui_pdax_task_button.dds` (10), ids `ui_pdax_task_button_list` / `_map` with states e, h, t, d; twice its 1080p size.
  Own ids, so UI Rework does not restyle it.
- `ui_pdax_case_frame.dds` (00): even frame laid over the opening of `ui_inGame1_pda_texture` by `modxml_pdax_header.even_case` (pda_one files). Drawn by us, no pixels of
  Fatal Error's case. Both: `tools/make_task_button.py`.

## Parts in detail (moved from CLAUDE.md 2026-12-29, unchanged text)

### Decisions (Expand, 2026-12-16)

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

### Parts (`src/<folder>/gamedata`)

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
- 20: "Cancel task" row only without 10 (`pdax_taskboard_cancel`, Expand, 2027-01-01): own one-item list pinned at the bottom; in-person rules plus the Tasklist's `on_fail` penalty (`pdax_tasks.cancel`, part 12, installed with 20; its MCM page hidden without 10/11). The old safe-cancel backend stays gone. The test save's `device_pda_0` shows an error tab instead of the board. `tcd_cancel_details` only sizes the "i" pop-up; its name overrides a leftover old mod.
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

#### Pictures (01-09)

- 09 Scanline style: KVMA-like scanlines and saturation .65 baked into copies of the 01 and 02 sheets (`tools/scanlines.py`,
  run again after either sheet changes).
- Sniper picture `ui_inGame2_Odin_vistrel`: no reticle in the picture; 06 draws it (MCM `crosshair`,
  `crosshair_opacity`). Details: `docs/notes.md`, "Sniper reticle".
- **MCM** `hpio/`: the page lists only installed parts; without `00 Core` the parts stay off. Options and defaults: `docs/notes.md`, "Picture options".
- Painted HD pictures only (Expand, 2026-12-16); item models, frame corners, notification pictures: `docs/notes.md`, "Picture decisions".
- 04 also frames Contacts portraits, Encyclopedia pictures, our statistics tab and the message history (MCM `pda_frames`); details: `docs/notes.md`, "PDA frames".
Generators: `tools/` (01, 09), `quest-items/` (02), `frames/` (04), `scope.py` (06), `npc-map/` (08).

## Living Devices versions

Part 100 is one set of scripts for Living Devices 1.6, 1.7 with "Atmospherics: No" (differs from 1.6 only in the two scripts we replace) and 1.7 with "Atmospherics: Yes".
- The last one is told by its file `shaders\r3\ld_glow_globe.ps` (`atmos_version()`): lights without the HUD stretch, as its author does it, and the globe, screen and Echo flash parts
  (shaders `ld_glow_*`) get their brightness minus 1 through the shader bus lane `ld_glow`, sent only when it changed.
- Ours, not in 1.7: no glow on a broken or switched-off device (Fatal Error), PDA light range, held textures. From 1.7: no PDA flicker up to 0.50 interference with Fatal Error,
  `dar_device_lights` (switches off the lights of `zz_device_light_colors`; not installed here).
- PDA lights: `set_position` is in the frame of the attachment copy's light bone, and that pose is not the PDA's on every model (Reworked Devices: a quarter turn). Always convert;
  on the PDA itself build the world point from the attachment's `get_transform()`, not the PDA's (3.8.0-test2; a direct offset put the lights at the wrong place).
- Tests: `tests/unit/detector_glow_test.lua`, `tests/unit/pda_glow_test.lua` (interference, with and without Fatal Error), suite `ldglow`.
