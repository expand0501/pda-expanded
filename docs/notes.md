# Notes: picture generators and art decisions

Moved here from the retired mod `hd-pda-notification-icons` on 2026-12-16 (its tools are in `tools/`, its git history in the
archive folder `D:\Claude Mods\hd-pda-notification-icons\retired-mod-folder-2026-12-16`). Paths below are relative to this mod; `pack.py` writes the Painted sheet
and `zzzz_hdpni_icons.xml` straight into `src/01 HD pictures/gamedata`. After changing a sheet, run `tools/scanlines.py` (09).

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

## Layout details

- Notification pictures: the engine crops them to the box in UI units (16:9: 25% of the width); `pdax_news_items` (00)
  shows wide ones whole. The pictures themselves are fine, don't redraw them (scales; Expand, 2026-12-17). The message
  history has the same engine crop, not changed.
- Map top (2.5.4): `modxml_pdax_header` starts the map at y 156 in place of 149 and shortens it, bottom unchanged. The
  vertical scroll bar's length is the engine's (`scroll_bar.xml`), so it ends 7 units lower.
- Language change while playing (2.5.4): our cached windows are dropped on `on_localization_change` and built again.
  The game's own Encyclopedia caches its window too and keeps the old texts until a save is loaded; not ours.
- Active Task UI Enhancements: `ui_pda_map_tasks` moves its counter to 43, 101 while it is at that mod's default place
  (its MCM values).
- 3t buttons: a Lua `SetWndSize` doesn't resize their background (engine), so buttons get XML nodes of their own size
  (`btn_<w>x<h>` in 11).

## Waypoint and Map Pins

- 65 (from `paw-lite`, 2.1.0): **MCM** `pawsys/pawgen/`; file names, MCM id and save keys are Catspaw's. Removed on purpose:
  HUD markers, hotkeys, cartography, ping, autotag. Related: 329 Fair Fast Travel, 413 Milspec PDA, UI Rework (patches
  both windows by control name: keep the hidden `check_*` controls), 287 Massive Text Overhaul. Reviews: `docs/reviews/`.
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

- Page order: Language, Better Tasklist, Better Taskboard, Expanded PDA Statistic, PDA Relations Redesign, PDA Notes,
  Expanded Notification Sounds, Map Zoom, Map Labels, HD Map, Redux × Meadow HD Map, HD pictures, PDA Screen Shader, Mouse cursor, then the Fatal Error pages and Living Devices. Every option has text and one picture. Part 65 (Simplified Personal Adjustable Waypoints) is hidden from the installer since 2.8.2 (Expand, 2026-12-20): sources stay in `src/65`, no option installs them. Always installed, no option: 03 Offline portraits fix and 07 Larger message portraits (MCM sets them). Credits in the FOMOD text, README and MCM: ONLYTILT (Better Tasklist), 1xaxa (Better Taskboard), qqq (Statistic co-author), Invertlook (HD Map), CatsPaw (65).
- Pages exist once per language; files install through conditions that check language + option, so a hidden page installs nothing.

## Installer pictures

game screenshots (`src/fomod/images/shot_*.jpg`, 1280x700, shared by EN and RU; one picture per option, a FOMOD plugin cannot show more) for tasklist, contacts, taskboard, sounds (MCM), statistic, relations, notes, zoom, Living Devices and the far-away portraits; the rest are drawn by `tools/installer/pictures.py`. Missing real shots: `docs/installer-screenshots.md`.


## Picture options

Moved from `CLAUDE.md` 2026-12-22, unchanged text.

- **MCM** `hpio/` (every option except the HD pictures): switches `quest_pictures`,
  `offline_portraits`, `frames`, `notify_frames`, `pda_frames`, `crosshair` (all on), `notify_frame_style` "bevel" / "plain" (bevel), `portrait_scale` 0.5-3 (1), `message_font_size` -1-4 (0), `message_header_above` (off), `message_header_brightness` 30-100 (85),
  `brightness` 60-220 (140), `crosshair_opacity` 20-100 (60). `00 Core` (`hpio_mcm`, strings) is always installed;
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
- Header brightness (`message_header_brightness`): percent of (255, 232, 219); the game's `ui_5` (135, 123, 116) is 53% of it.
- `pdax_news_header.sender_place(caption)` (2.14.5) is read by "UI Patches by Expand" to size its dark panel: keep the name and the result.
- Two-row header (Expand, 2026-12-22; `pdax_news_header.script`, **fixed**): time + location, then patch + faction + name. Only for captions
  "name, faction" whose end is a known `st_dyn_news_comm_<faction>_6` text. The caption holds no sender object, so the location comes from wraps of
  `dynamic_news_helper.GetCommunityDescription` (index 6, called with the sender) and `GetPointDescription`, kept by name: it is the place at writing time
  (news wait in a queue). Unknown, or older than 5 minutes (real time, **fixed**) = time alone. If building the rows fails, the one-row header stays (one log line). The caption widget is hidden, not changed: Wearable Devices and the message history read its text.
  Patches `ui_mm_faction_*`; traders (community `trader`) get the patch of `faction` in their squad's
  section (Expand, 2026-12-22), none when it is unknown; zombied has none.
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
  and the matte blur. `pss_hook_crt` keeps its arguments and only draws the vignette. Bus lane: 3 rows.
- Without Shader Bus the shader uses the defaults in `pss_common.h`; keep them equal to `pda_screen_shader.defaults`.
- Another mod's stub `pss_hook.h` must load above (lower priority than) PDA Expanded.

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
- Level names have no shadow in the engine. `label_offset_x/_y` move six of them to dark ground near the centre (chosen on the HD Map pictures); a spot can't replace
  them, because the engine hides spots only below a zoom, not above one.
- Patches follow the PDA (**MCM** `patches_follow_pda`, on; Expand, 2026-12-24), rule in `pdax_pda.faction_rule` (00): `item_milpda.actor_pda_can_see_mapspot`, without Milspec PDA Fatal Error's `show_map_squads`,
  with neither every faction. On all levels, unlike the game's squad markers (Expand's choice). Off = every faction.
- **Fixed**: zoom 3 (the one of the game's small markers) is the border between level names (`label_scale_max`) and places (`scale_min`); colours, offsets, 3 patches at most.
- **MCM** `pdax_map_labels/`: `area_names`, `location_names`, `text_opacity` (90), `patches` (on), `patches_follow_pda` (on), `patch_size` (100), `only_visited` (off; hides names and
  patches; the game's record of visited smarts, within 50 m).

### Level info and circles (2.14.0; Expand, 2026-12-24)

- `pdax_level_info.script`: our pop-up of a level. Reads map size and level under the cursor in every frame while the PDA is open (Expand's OK, this use only):
  the engine exports neither. Facts are read once per PDA opening, at the first pop-up; people and mutants count on the level the squad is on now.
- **MCM** `level_info` (on). Pop-up: on = ours; off = none while `area_names` is on; both off = the engine's.
- **Fixed** steps by PDA section (`STEPS`): 1 no amounts, no mutants; 2 both; 3 also the two most common mutants; unknown models and no PDA = 1. `patches_follow_pda` off = step 3
  and every faction. `patches` off = no factions here. Fatal Error's own `tier` key is another scale.
- **Fixed** words: 1-5 low, 6-15 average, 16-30 elevated, 31+ high, for mutants ("population") and for people ("presence"; Russian "численность") (Expand, 2026-12-25). First guess, not yet compared with a real save.
- The engine's pop-up (`UIMap.cpp`, `CUILevelMap::Update`) shows only at exactly the smallest zoom, so the map is kept 0.3 % larger. The zoom action sets the exact size after
  the scripts ran: the engine's pop-up may flash for one frame at the end of zooming out (inference, check in game).
- The window is made by `CScriptXmlInit`, so the engine owns it. It is found by name each time, never kept in Lua (except without `FindChild`, below).
- **Engine without `FindChild`** (Quark 1.5.5; since 2.14.2; Expand, 2026-12-24): the map window can't be reached. While the PDA is open, one invisible spot per
  level (`pdax_map_anchor`) sits on a smart terrain. A spot's `GetAbsoluteRect` minus `GetWndPos` = the corner of its level's map = the global map's corner + `global_rect` x zoom
  (x also x .75 on 16:9); two levels give corner and zoom, later one in view is enough. A spot out of view has absolute = local position (all measured in game).
  The map can't be made 0.3 % larger there, so since 2.14.4 the spots keep the engine's name box away (`hide_engine_popup`): 6000x6000, `disable_hint`, `location_level` -4,
  disabled for the mouse. The engine's hint belongs to one window at a time; a spot takes it before the level does and shows nothing, the game's own markers stand higher and still take it.
  The level under the cursor when the spots come had it first, so the cursor goes to x = 0 for one frame and back. The spots' place is added to every right-click menu, so
  `pda.property_box_add_properties` is wrapped and skips it unless the cursor is on it. Checked in game 2026-12-25 (`docs/history.md`, "Test runs").
  Where levels overlap (Cordon / Meadow, the two Pripyats, NPP North / Generators) ours takes the first by name, as the engine does. Both options off = no spots, the engine's box is back.
  The window's reference is kept only while the PDA is open. Limits: ours can stay while the map's right-click menu is open; no stash counts (no `map_get_all_object_spots`).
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

- HD Map (Expand, 2026-12-19): only the sharp maps with clouds ship (`70 HD Map`; package HD-Map 0.3.1, copied by
  `tools/hdmap/import_maps.py <package>`, never edit by hand). Page "HD Map": checkbox "HD Map"; off = we don't touch the maps.
  Next page "Redux × Meadow HD Map" (only with HD Map on): adds `71 HD Map Redux X Meadow` over 70; always selectable (Expand, 2026-12-20; no file check: it was greyed out for other builds of the mod "Redux X Meadow", which is not base GAMMA and not
  the stock Meadow map). Dropped: other resolutions, no clouds, "None".

## Distance to a task (20, `pdax_travel_distance.script`, 2026-12-23)

- The global map's straight line is wrong: from the door of X-18 the lab is 1.1 km away on it, Dead City is 3.2 km from Rookie Village instead of 1.7.
- So: straight lines inside a level, level to level through the game's level changers (position and destination come with the object; a step
  costs nothing). They arrive through the callback `server_entity_on_register`, so no scan, and levels changed by other mods work too.
  Checked with the 1.5.3 `all.spawn` (`tests/unit/level_changers.lua`): the changers lie within about 50 m of the transitions the player uses.
- Eight changers are left out (`LEFTOVERS`): Call of Pripyat's guide jumps, no transition in Anomaly; they made Jupiter - Zaton 0.6 km instead of 1.3.
- Routes the player hasn't unlocked count too. Target: `load_var(actor, task_id)` (`target_id`, `smart_id`, `squad_id`); tasks that keep their
  target to themselves (intercept, corpse, mutant data): the level the card names, average way to its transitions; on the own level "this level".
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

## Notes icon

- Drawn by `tools/make_notes_icon.py`.
