# History of HD PDA Notification Icons (retired, last version 1.2.4)

The overhaul's own changelog is `CHANGELOG.md`.

## 4.0.1-test1: Fatal Error layout switch crash (2027-01-02)

Live link session (profile Claude Test, Quark, save `claude_test`): after closing the PDA with its key, the map bar, battery label and task counter were all detached and forgotten; after reopening all were back; no pdax errors in the log. The crash itself needs newer modded exes than Quark has, so it is covered by offline tests only. The save `claude_test_pda` no longer loads (spawn mismatch).

## 4.0.0-test1: PDA Rebalance, Network limit, Launcher button (2027-01-02)

Runs 20270102-064948 (open game) and 20270102-065308 (suite `pdaxi3d`, profile Claude Test, Quark, live link, save `claude_test`): `rebalance` 67 checks and `launcher` 5 checks passed. Shown: final config values of all eight PDAs, the Juniper can turn in tasks and the Kulon can't, an h1930 refuses Network, the Launcher button opens the launcher, the globe icon, Network opens on the Juniper. Not played: real running times, the h1930 description on screen, repairs and upgrades of the P37B, an install without part 101.
Screenshots taken with `shots.ps1` show Interactive 3D PDA's flat frame over the 3D PDA in about half of the pictures, in every tab; the same in the run before this change (20270102-024953). Cause unknown, perhaps the capture.

## 3.8.0-test8: Interactive 3D PDA Enhanced 2.2 (2027-01-02)

Suite `pdaxi3d`, profile `Claude Test`, Quark, save `claude_test`, live link, Fatal Error 1.8 installed (run 20270102-014316, open-game launch).
`typing` PASS: with the app's keyboard lock the lower-PDA key does nothing, without it the PDA lowers, another tab releases the lock; tab bar with nine tabs fits (screenshot).
Not checked: typing real letters, the window for finding a stalker's PDA.
Found, not ours: Fatal Error's `ui_pda_all_npcs_tab` replaces the app's `setup_tracking_stalker_task` and both tracking task functors (seen at runtime).
No effect expected in play: no script of the app gives `tracking_stalker_task` (searched its scripts and configs), so it looks like an unused leftover.

## 3.7.0-test7: picture in the stash location message (2026-12-31)

Suite `pdaxnew`, scenario `carry_msg`, profile `Claude Test`, Quark, save `claude_test`, live link (run 20261231-051130): three stash quests described in an open talk window,
each message with its item. Delivery quest taken, saved, loaded, failed: the message shows the package, without any change for it (the open point in test6 was a wrong reading of the code).

## 3.7.0-test6: pictures for delivery, stash and laboratory tasks (2026-12-31)

Suite `pdaxnew`, scenario `carry`, profile `Claude Test`, Quark, save `claude_test`, live link: ten real quests, Tasklist rows and message pictures all right, screenshots
looked at (run 20261231-045803). In the test any squad may receive a package: this early save has none far away, so the quest picked no package before (run 20261231-045420).
Not played: the quests taken in a real conversation, handing in, after save and load. `claude_test_pda` no longer loads ("Saved game doesn't correspond to the spawn",
run 20261231-045149): the PDA suites need it made again by Expand.

## 3.7.0-test1: Living Devices 1.7 (2026-12-31)

Suite `ldglow`, profile `Claude Test`, Quark, save `claude_test`: with Living Devices 1.6 all five detectors and the PDA passed (open game, runs 20261231-002405, -002816); with the
1.7 files for Atmospherics laid into the live folder all six passed in a normal launch (20261231-003413), screenshots looked at. Not played: 1.7 installed through MO2, 1.7 with "Atmospherics: No"
(same models as 1.6), the RF receiver, anomaly detector and dosimeter with 1.7.
Living Devices 1.6 again, same profile and save, suite extended: RF receiver, anomaly detector, dosimeter and both artefact scenarios passed in the open game (20261231-020811),
the artefact scenarios fail as they should with MCM `activity` off (-021225); the five artefact detectors and the PDA passed in a normal launch (-021353). Artefact reaction not run with 1.7.
Living Devices 1.7 installed through MO2 (Atmospherics: Yes, its 1.6 disabled), same profile and save: RF receiver, anomaly detector, dosimeter, both artefact scenarios and the
PDA passed (20261231-052844). The five globe detectors were not replayed with the installed copy.

## Open in-game checks (moved from CLAUDE.md, 2026-12-18)

- Pin rework (65, 2026-12-19, not built, not tested): add-pin window (name, description, icon button + chooser grid; the
  chooser buttons carry no 3t state textures: check they are clickable and look right), name label above the pin, hover
  hint only with a description, per-icon MCM switches, last icon = next default, old save with removed icons (alias spots),
  waypoint window on the vanilla background, UI Rework G.A.M.M.A. Style active (it moves our hidden `check_*` controls).
  The description field is single-line (edit box).
- 2.6.3 (search information of Immersive Tasks): not tested in game. Check: the list with one bounty in each difficulty and one
  location task; the text matches the map marker's hint, also after a load; without Immersive Tasks nothing changes.
- 2.11.0 to 3.0.0: `tests.md`.
- 2.6.2 (compass, taskboard): not tested in game. Check: the PDA taskboard shows the worn field compass for "Recover Sidorovich's
  Shipment" before it is taken, the case after; storyline tasks in Better Tasklist show the same compass.
- 2.6.1 (quest item pictures): not tested in game. Check: take "Recover Sidorovich's shipment", Petrenko's and Sakharov's
  corpse quests; the item's picture (`rioc_*`) shows on the taskboard and in the quest messages, with and without the
  scanline option (09). Fetch quests for guitar, harmonica, hand watch and NV headlamps show the new pictures.
- 2.6.0 (Expanded PDA Statistic): not tested in game. Check: loot a PDA from a corpse, "PDAs picked up" goes up once;
  drop and re-pick it, no second count; hand it to a trader, nothing changes; old by-faction data still shows in its own
  section. Money "Other bonuses": goes up for payments from other mods (a mod that buys items, a quest reward outside
  the task board); does not move on a normal trade, a task reward, a late fetch reward or PDA hacking. Both languages.
- 2.5.11: quest item models `guitar_a`, `harmonica_a`, `hand_watch`, `device_torch_nv_1/2` (`tools/quest-items/models.py`).
  All 8 fetch items that had no picture have one now.
- 2.5.9 (2.5.8 hook): not tested in game. Corpse quests (`tasks_recover_item_on_corpse`) take the picture of the spawned
  item (`zzz_quest_item_pictures`, `corpse_item`).
- 2.5.7: not tested in game. Check: taskboard cards match their tasks (picture, title, text), MCM `lower_pda_key_alone`
  on and off, delivery card labels in both languages, receiver +1 from Off.
- 2.5.6: not tested in game. Check: Contacts "Show on map" marker, lower key still works.
- 2.5.4: all 15 `pdaxct` scenarios passed (2026-12-17), the new Contacts answers included. Not tested in game: map gap,
  language switch, Back to Launcher, plain frame, taskboard without the cancel section; looks by eye.
- 2.5.0 to 2.5.3: lower key works in Expand's game (2026-12-17). Not tested: tabs without the panel, counter place, MCM
  values after the move.
- 2.4.0: all 15 `pdaxct` scenarios passed (2026-12-17, over two runs). Looks (icons, reticle, buttons) not checked by eye.
  Since then the MO2 live link `PDA Expanded - 10 Better Tasklist (Claude live)` no longer holds Contacts and the task rules.
- 2.2.0 (Contacts): all 9 scenarios of suite `pdaxct` passed on 2026-12-17. Open: checks by hand. 2.2.1 (restock time
  for service people only, stronger row highlight; Expand, 2026-12-17) is not tested in game.
- 2.1.6 (compass, chimera, key log) and 2.1.5 (remembered givers, unknown-giver picture): not tested in game.
- 2.0.0 to 2.1.0: nothing tested in game, the MO2 installer included. The lower key was checked in the engine source only.
- Merged mods' folders were archived in `D:\Claude Mods\_retired-mods` on 2026-12-17 (Expand, with git).
- The Clean picture style was dropped (Expand, 2026-12-16), its code removed from `tools/`.

## Test runs of PDA Expanded

### 3.4.1, 2026-12-27, suite `pdax341`, runs 20261227-210237, -210522, -211154, -211346, -211800

Live link before the version bump, profile `Claude Test` (Expand's build, Fatal Error 1.8 hotfix 2), save `claude_test`, Quark. No script error from this mod.
- PASS: `basics`, `message`, `key`, `launcher`, `closed` (11 of 12 cards with details, 13 of 14 with the PDA open), `taken`, `counter` (after two layout changes).
  Earlier FAIL or UNCLEAR results of `launcher`, `closed` and `counter` were test bugs (verified): no app with a tab, a local function called from outside, the counter off in MCM.
- `load_open`: the game ends without a log right after the save is loaded with the 2D PDA open, also after `closed` had left it open. Inference: the engine crash of 2.14.1 and 2.14.2
  (`CUIPdaWnd::MouseMovement`); no crash report this time. So the fix that detaches the map bar on another tab is not proven in the game.
- Run 20261227-210008, save `claude_test_pda`: crash while loading in GAMMA's ZCP (`sim_squad_scripted.script:139`, `obj` is nil; GAMMA's own copy says `se_target`), not from this mod.

### 2026-12-25, 3.0.0 in work (files still say 2.14.4): UDE and message sounds (`pdaxnew`)

Live link, profile `Claude Test`, save `claude_test_pda`, Quark 1.5.5.
- `20261225-091243` (standalone UDE Perf Patch still enabled): `ude_absent` PASS, `disassembly` PASS, `ude` FAIL with two test bugs (**verified**
  by the rerun): one speaker of a squad of another faction counted as missing, and gossip started within the 1 s pause of the PDA sound.
- `20261225-091717` (standalone patch gone, sound fix in): `ude` PASS, 14 checks. Same speakers as UDE's scan apart from the known difference;
  first run: 105 in 24.6 ms by UDE, 104 in 0.7 ms by ours. Every conversation and gossip message played its sound on default settings.
- `20261225-092845` (both new MCM options): `news_deaths` PASS, `ude_absent` PASS, `ude` 15 checks passed, one gossip message silent.
  `20261225-093227`, after the runner waits for the end of the conversation: `ude` PASS, 17 checks. The game plays one PDA sound at a time with a pause of 1 s
  (`sound_theme.actor_sound`), so a message right after another one has none (**inference** for the silent one).
  Speakers with `ude_all_squads` on: 105 as UDE, 2.0 ms against 25.0 ms; off: 104 in 0.8 ms.
- Not reproduced: the user's silent UDE messages. The lost return value is proven offline only (`tests/unit/news_sounds_test.lua`).
- Not run: a game without UDE installed (`ude_absent` uses a stand-in class), base GAMMA.

### 2.14.4, 2026-12-25, by hand through the live link (no suite)
Live link, profile `Claude Test`, save `claude_test_pda`, Quark 1.5.5, one launch; judged from screenshots.
- The engine's name box never showed in the screenshots, ours did, with title and new words: Cordon, Meadow, Great Swamps, Darkscape, NPP South, Generators; after zooming in and out, after another page, after reopening
  with the cursor on a level; 2D and 3D PDA. Both MCM options off (overridden in memory): the engine's box is back, no spot left.
- Markers keep their pop-ups: two tasks, a level changer, an anomaly circle. Right click on them: menu as it should be, the entry of our spot is filtered out (seen in the calls). Empty map: no menu.
- FPS with the map open, on / off: 98.6, 97.5 / 98.6, 96.0. The cursor is back after its one-frame move.
- No line of this mod's errors in the log, no crash.
- No spot left after closing the 2D PDA. In 3D the count was taken with the PDA still in the hands (the engine reopens the window then, `PDA.cpp`), so it proves nothing; same close path as 2D (inference).
- At the left edge a tall task pop-up can cover ours (Great Swamps).
- Not tested: dragging and the mouse wheel (need a real mouse), a load with the 3D PDA in the hands, plain modded exes.

### 2.14.2, 2026-12-24, by hand through the live link (no suite)

Live link, profile `Claude Test`, save `claude_test_pda`, Quark 1.5.5; judged from screenshots.
- Level info shows on Cordon, Meadow, Great Swamps, Darkscape, NPP North, the centre of Pripyat; 2D and 3D PDA; at the smallest zoom beside the engine's name box, zoomed in with a
  title of its own; gone on another page and back again. After closing the PDA no `pdax_map_anchor` spot is left; no script error in the log.
- Found and fixed: under the engine's "Cordon" stood the info of Meadow (overlapping levels). The engine took the first by name at three pairs.
- `load` with the test's 2D PDA open crashes Quark (`CUIPdaWnd::MouseMovement`, CRASH-LOG-55 and 56, no script); with the PDA closed first two loads went well. A normal quickload with the PDA in the hands: unknown.

### 2.14.1, 2026-12-24, suites `pdaxmap` (run 20261224-182909) and `pdaxnew` (run 20261224-183738)

Live link, profile `Claude Test`, save `claude_test_pda`, Quark 1.5.5.
- `pdaxmap`: 10 PASS (`basics`, `labels`, `reopen`, `only_visited`, `names_off`, `patches_off`, `all_off`, `mcm`, `pda3d`, `level_info`), `popup` and `circles`
  UNCLEAR (skipped: Quark lacks the functions). No crash when the PDA closes: the fix of 2.14.1 works (verified).
- `follow` FAIL: test bug (verified; the watcher was installed twice), no hidden faction was shown. Fixed in the runner, not run again.
- `saveload`: engine crash after the load, `CUIPdaWnd::MouseMovement` (Quark CRASH-LOG-55), no script in the stack. The runner loaded with its 2D PDA
  still open; the runner closes it now (trigger: inference). Unknown: a normal quickload with the PDA in the hands. Not run again.
- `pdaxnew`: `basics` PASS (25), then a clean exit without a crash in `board` (MCM was opened by hand in the run; the game was probably closed by hand,
  inference). Two spawns had failed there ("no AI node", test setup). 11 scenarios without a result.
- Expand, same day: on Quark the zoomed out map shows only the level's name, not our level info.

### 2.14.0, 2026-12-24, suite `pdaxmap`, run 20261224-181645

Installed zip, profile `Claude Test`, save `claude_test_pda`, Quark 1.5.5 (`AnomalyDX11AVX.exe`). `basics` PASS (89 checks), then the game crashed
at the end of `labels`; 12 scenarios without a result, `pdaxnew` not started.
- Mod bug (verified, fixed in 2.14.1): the engine has no `FindChild`; `pdax_level_info` `remove_window` called it outside a `pcall` when the PDA closed.
- Mod bug (verified, fixed in 2.14.1): no `level.map_get_all_object_spots` either; error line, the circles kept their pop-up over our label.
- `AnomalyDX11.exe` (2026-11-27) has both. The mod uses no other engine function that this Quark lacks (names in the exe against the baseline's exports).
- `labels` up to the crash: 109 of 109 labels, patches at 53 places, 14 frames, 3.11 ms in the opening frame.

### 2.5.4, 2026-12-17, suite `pdaxct`, run 20261217-135800

All 15 scenarios PASS (138 checks, no FAIL or SKIP). Installed 2.5.4 (parts 10, 11, 12 match `src`), profile
`Claude Test`, save `claude_test`, Anomaly QUARK. No Lua error from this mod; the two distinct "File not found" errors
come from `footstep_script` (Audio Expansion). `log-triage.ps1` lists 16 "FATAL blocks": inference, false matches on
mod lines saying "Fatal Error". Not covered: language switch, Tasklist decoration, map gap, Back to Launcher, frame
shape option, Taskboard section removal, the lower key; nothing checked by eye.

### 2.4.0, 2026-12-17, suite `pdaxct`, run 20261217-104411

Rerun of the two FAILs below, after fixing the runner. Installed 2.4.0, profile `Claude Test`, save `claude_test`,
Anomaly QUARK. `no_contacts` PASS (5 checks), `no_tasklist` PASS (4 checks). Both earlier FAILs were test bugs. The log's
FATAL blocks and two footstep "File not found" errors repeat on every load, as in run 094509 (not from this mod).

### 2.4.0, 2026-12-17, suite `pdaxct`, run 20261217-094509

Installed `PDA_Expanded_by_Expand_2.4.0`, profile `Claude Test`, save `claude_test`, Anomaly QUARK. 13 PASS, 2 FAIL, 0 UNCLEAR.
- `no_contacts`: test bug (verified). The Fatal Error part (`expand_fe_task_turn_in`) wraps `OnTurnIn`, so the runner does not find
  `contacts_available`. The case without Better Contacts stays untested.
- `no_tasklist`: map tab not reached from Contacts. Likely test bug (inference): the runner opens Contacts with `SetActiveSubdialog`,
  so the tab control stays on Tasks and `SetActiveTab("eptTasks")` does nothing.

### 2.2.0, 2026-12-17, suite `pdaxct`, run 20261217-062603

Profile `Claude Test`, save `claude_test`, Quark (`AnomalyDX11AVX.exe`), installed ZIP (`PDA_Expanded_by_Expand_2.2.0`, Better Tasklist files
equal to the source). 7 PASS, 2 FAIL, 0 UNCLEAR, no crash.

- PASS: `basics`, `list`, `finish`, `story`, `items`, `items_on`, `cancel`.
- `no_giver`: the unknown giver part passed. FAIL `dead_replies`, `dropped`: test bug (inference). The runner called `open_task` with Contacts
  already shown, so the old conversation stayed; in play the buttons are on Tasks. The runner now goes back to Tasks first.
- `saveload`: test bug (verified). No save was written (`claude_autotest` still dated 2026-12-13): Hardcore Saves caches its switch, and the runner
  did not send `on_option_change`. An old save was loaded. The runner now sends it and refuses to load a stale save.
- Run 20261217-063842 (same build, profile and save; runner fixed): `list`, `finish`, `story`, `cancel`, `no_giver`, `saveload` all PASS, no Lua error of ours.
  The fixed `no_giver` and `saveload` pass, which confirms both test bugs.
- Screenshots (`reports/pda-expanded-shots`, 3D PDA not raised): layout as in the mockup, Russian lines fit, map marker on the NPC's spot (by eye).
  Differences: "restock in 48 h" also on ordinary stalkers; the fill of the selected row (`CLR.select`, alpha 20) is hardly visible.
- Untested: real clicks, Russian text fit, statistics tooltip, Warfare, a PDA without the tab,
  other factions, 4:3.

## 1.2.4

- The scope on the sniper picture is drawn again with straight, even lines, a little stronger than in 1.2.3.

## 1.2.3

- The scope marks over the sniper picture of kill quests are much fainter, in both styles.

## 1.2.2

- 23 blurry or unclear task pictures made anew, in both styles: artefacts, documents, the Monolith, the power plant, the
  Brain Scorcher, the brain lab, the flash drive, the controller, the chimera, the mutant, the bridge and others. The
  small signs on them (crosshair, shield, "no power", "i") are sharp; the unreadable text and the green dots are gone.

## 1.2.1

- Four weak task pictures redone: the stash bag, the blue case, the bridge and the evening view.

## 1.2.0

- 41 more task pictures in high resolution (portraits, mutants, task schemes, the "100 Rentgen" sign), in both styles.
- The corner lines and the frames of the original task pictures are removed from all pictures.

## 1.1.0

- The installer offers two picture styles: Painted (as before) and Clean, the same pictures without the painted effect
  (no brush strokes or contours, softer colours). Everything else is the same in both.

## 1.0.1

- Readable names on five faction patches: Freedom ("ВОЛЯ", as on the game's own patch), Duty, Monolith, Army and
  Renegades. Freedom, Duty and Renegades also use the larger patch pictures the game has, so the emblems are sharper.

## 1.0.0

- First stable release. Same pictures as 0.7.4.

## 0.7.4

- Bloodsucker hunt picture: back to the one from 0.7.1 (spread tentacles), with a dark shadow where the mouth is.

## 0.7.3

- Bloodsucker hunt picture redone: long fangs over a dark bloody mouth, red tentacles hanging from it, pale skin, dark
  eyes, darker background.

## 0.7.2

- Bloodsucker hunt picture: the bloodsucker has an open mouth with teeth, and is shown closer.

## 0.7.1

- Research group picture: three hooded stalkers with blacked-out eyes, like the original, instead of three bare heads.
- Bloodsucker hunt picture: a bloodsucker with spread tentacles instead of a cut-off jaw.

## 0.7.0

- The 33 pictures replaced in 0.6.0 have a painted look and colours closer to the originals, like the item pictures.
- Every picture has corner lines: added to the 5 trader / stalker portraits and the 9 square achievement pictures.

## 0.6.0

- 33 pictures that looked wrong after upscaling are replaced: recognizable faces (Beard, Sultan, Vano, Cardan, Flint,
  Sidorovich, Barkeep...), crashed Mi-24 helicopters, drone, hostage, sentry, mutants, maps, emission, Compass artefact.
- The ribbon on the Sin emblem reads "ГРЕХ" again.

## 0.5.0

- The four Duty and Freedom suit pictures ("completed tasks for...") show a stalker standing with crossed arms, head
  included, instead of a headless T-pose.

## 0.4.0

- Item pictures have varied backgrounds inspired by the originals (diamond-pattern orange, peeling plaster, tiles, tread
  plate, brick, corrugated metal, sand, rubble, wire mesh...) instead of the same few surfaces.

## 0.3.0

- The 25 item pictures have a painted look (brush strokes, dark contours, stronger colours) and backgrounds in the
  colours of the original pictures.

## 0.2.0

- 25 blurry item pictures are now renders of the game's own 3D models: ammo, medkits, food, suits, money, cases,
  gauss rifle, grenades, PDA, laptop, tools, backpack, electronics and knives.

## 0.1.0

- First version: 145 notification pictures at about 3x resolution.

## Open items (moved from CLAUDE.md 2026-12-29, unchanged text)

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
