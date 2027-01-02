# Changelog

## 4.0.1

- Fixed a crash with Fatal Error on newer modded exes (newer than the ones GAMMA 0.9.5.1 ships): switching to a PDA model with another layout and opening the PDA ended the game.

## 4.0.0

- Interactive 3D PDA with Fatal Error: the Launcher tab button is back, next to the map tab. Before, only the launcher key opened it. It takes the place of the Network button: Network opens from the launcher, where it has a globe as its icon.
- Interactive 3D PDA with Fatal Error: Network works only on the PDAs Fatal Error meant it for: Dell Axim X51v, Juniper Archer and MilDEF DB6M. Before, it opened on all eight.
- New installer option "PDA Rebalance" for Fatal Error, in place of "Task board on GETAC, Advantech and Kulon". HP iPAQ h1930: runs twice as long, its description no longer promises your position on the map. GETAC: less screen glitching. MilDEF: F battery. Advantech P37B: task board, automatic task completion, protective upgrades, costs 250,000. Kulon: no Contacts, no beep for stalkers nearby, no turning in tasks from the PDA. The GETAC and Kulon no longer have the task board.
- The HD maps moved to a separate mod, HD Zone Maps. Install it to keep them: updating PDA Expanded removes them.
- Interactive 3D PDA: while you type in its text fields, or have its window for finding a stalker's PDA open, the lower-PDA key and the task board key do nothing.
- Taskboard: without Better Tasklist the board has a "Cancel task" section at the bottom of the categories. Click a task and confirm; it is cancelled as in Better Tasklist.
- Contacts: other mods can add their own conversations with NPCs, with replies to choose, conditions and actions, also for people far away. An unfinished conversation goes on where it stopped, after loading a save too. Guide for modders: `docs/pda-dialogues.md`.
- Contacts: the last conversation with a person can be read again.
- PDA battery: point at the icon to see the usable charge in percent. One alarm when it falls to 15 % (MCM, General; 0 = off).
- Living Devices patch: at low battery the light of the PDA screen dims to half of your brightness setting, together with the screen.
- Living Devices patch: the PDA lights are where they belong also on PDA models whose light bone is turned, such as Fatal Error's and Reworked Devices' (they were a quarter turn off).
- Battery icon: on every PDA model the bar now goes from green over yellow to red as the battery runs down, inside a grey outline (before, its colour depended on the PDA). The icon stands a little further right.
- Taskboard: the key bound to the task board works with Fatal Error again. Fatal Error switched it off at every game start.
- Statistics screen: "Time elapsed" is now called "Time in the Zone" (Russian "Время в Зоне").
- Statistics screen: a save dated before the game's start date shows "Unknown" as the time passed, not a negative number of seconds.
- Waypoint on empty ground: it is named "Pinned Map Location", or after your pin there, instead of an internal name.
- Waypoint and Map Pins: less code (two helper libraries and unused parts removed); nothing else changes in play.

## 3.7.0

- Living Devices patch: made for Living Devices 1.7, still works with 1.6. Both choices of its installer are supported: with "Atmospherics: Yes" the glowing globes and screens of the detectors breathe, flicker and flare, and stay dark on a broken or switched-off detector.
- Living Devices patch: with Fatal Error weak interference no longer makes the light of the PDA flicker.
- UDE: when stalkers talk about you on the radio, a very good or really good reputation now gets the lines meant for it, not those for a merely good one.
- UDE: Monolith, Sin and ISG talk about you in their own words when UDE Revised is installed.
- Taskboard: a stash without a place on the map can no longer crash the game when a stash task is offered.
- Quest pictures: delivery tasks show the package, stash and laboratory tasks the documents, case or PDA you have to bring, also in the message with the stash location. A task that asks for several items shows the first of them that has a picture; electronic parts have one now.
- UDE: with UDE Revised your name is declined in this talk.
- UDE: this talk stops when an emission starts or the PDA runs out of power.
- UDE: a Renegade player hears Renegades when the texts for them are installed (UDE Revised), otherwise Bandits as before.

## 3.6.1

- Tactical Compass (explorerbee): the marker of a finished task shows on the compass again. The green "hand it in" marker was unknown to that compass.

## 3.6.0

- Map: the button "Task List" (on the list: "Map") is light and solid with its own icon, so it no longer looks like one of the filter switches beside it.
- Fatal Error, 2D PDA of the Dell Axim: the black frame around the screen is even, with clean edges and corners.

## 3.5.11

- PDA Screen Shader: "Screen look" is now "Adapt shader for your monitor resolution" with 1080p, 1440p and 2160p. A choice moves the sliders for rows of pixels and pixel grid, which now always count. New defaults. Values of the look Custom are kept, Off stays off; players of the other looks get the new defaults.
- Fatal Error PDAs: the black frame around the screen has the same width on all sides.
- Kulon: no white flash while the screen lights up.
- Launcher: the Database app has its icon again (a blue square before), always the neutral one. The option without BIOS frame no longer replaces Fatal Error's whole icon list.
- Map: the picture of the active task is smooth at its small size.

## 3.5.10

- Task counter: with Immersive Tasks its contracts have their own amber number, UNCONFIRMED, and no longer count as ACTIVE: the game never says whether they are done, you decide when to report. Hidden without such contracts.
- Map: the title of the active task ends before the counter also when the counter is long.

## 3.5.9

- PDA: with UI Rework G.A.M.M.A. Style the last button of the rows on Map, Messages and Taskboard has the same dot as the others.

## 3.5.8

- Map: with UI Rework G.A.M.M.A. Style the filter button "Important Objects" no longer lies on "Secondary Tasks"; the row is even up to the right margin.

## 3.5.7

- PDA: the frame of the tab bar is one clean line: no step in the lower line beside "Messages", a square corner at the clock like the one on the left.
- PDA: the slanted lines between the tab buttons are clear lines of one strength; they fell apart into dots, and some were doubled.
- Map: the panel has a square corner at the lower right, where a cut corner ran into the scroll bar; the scroll arrow there stands level with the one beside it.

## 3.5.6

- PDA Screen Shader: new option "Glossy screen", a shine on the glass of the 3D PDA (Fatal Error PDAs included): Soft sheen (default), Soft sheen and glass edge, or Off, with a strength slider. It slides when the PDA tilts and is weaker in the dark.

## 3.5.5

- PDA Screen Shader: no more faint bands that rippled over the screen while the hands moved. The pixel grid now sits on whole pixels of the monitor. The soft band that rolled down now and then ("Screen flicker") is gone too.
- PDA Screen Shader: the looks "1440p" and "4K" were matched again to the new grid.
- PDA Screen Shader: the thin bright strip at the lower edge of the screen (part of the 2D PDA's case) no longer shows.
- PDA: no doubled slanted line beside the first and the last tab button.
- Map: the filter buttons fill the whole row evenly; the ornament behind the last one is gone, that button is round on both sides.
- Taskboard: the three "Sort by" buttons look like the filter buttons of the map, the active one has a filled dot.
- Messages: "PDA hacking" is round on both sides; the two buttons are joined and no longer touch "Show Dialogues".
- Map and lists: the scroll bar's arrow down is a plain box; its tail stuck out of the frame.

## 3.5.4

- PDA Screen Shader: "Vignette" is 0.5 by default (was 1). A saved value stays.

## 3.5.3

- PDA Screen Shader: "Screen look" has three new entries, "1080p", "1440p" and "4K": the same look on each screen. The one for your resolution is chosen the first time and by MCM's Default button.
- PDA Screen Shader: new default values, nearly all sliders in the middle; Fatal Error's running line is off. Values that are already saved stay: press Default on the page to get the new ones.
- PDA Screen Shader: "Fine detail" and "Custom: rows of pixels" go from 0 to 1000, so that 500 is in the middle.

## 3.5.2

- Fixed: crash "pdax_networks.script:123: attempt to call field 'get_faction_data'" about a minute after loading, with an older Milspec PDA (1.15, in the modpack Zona 1.38). The PDA hacking window and its warnings need a newer Milspec PDA and stay away there; everything else works.
- Map icons: new style "Coloured, round", the default for map, minimap and compass. It fits the round marker that is put on an icon. The square icons stay as "Coloured, square"; whoever had the coloured framed icons gets the round ones. The style on the map changes after a game restart.
- Map: the symbols list shows our icons in the chosen style, with new rows for quest characters and beds.
- Map: new option "Place name size": Small, Normal, Large.
- PDA Screen Shader: "Fine detail" goes up to 1000, default 500 (was 720 and 450).
- PDA Screen Shader: "Sun and sky reflection" and "Matte haze" show 0 to 1 like the other sliders. The effect at both ends is the same as before, saved values are converted.

## 3.5.1

- PDA Screen Shader: new option "Fatal Error: running line" (shown with Fatal Error, on by default). Off removes the thin line that runs down the screen of Fatal Error's PDAs every 5 seconds and bends the picture.
- PDA Screen Shader: the short twitch of the picture is gone from "Screen flicker". The breathing backlight and the soft band stay.
- PDA Screen Shader: "Screen glow" goes up to 1 (was 0.5) and "Custom: rows of pixels" up to 1000 (was 500). The hints of "rows of pixels" and "pixel grid" say how the two differ.
- Installer: the HD Map options no longer name map mods to disable.

## 3.5.0

- PDA Screen Shader: the 3D PDA looks like a real display again. The picture is made of visible pixels with thin gaps and color stripes, and red and blue edges show towards the corners of the screen, none in the middle. Text and icons stay sharper than the map, and the pattern fades out when the PDA is far from the eyes. MCM, PDA Screen Shader, "Screen look": Off, Subtle, LCD (default), Custom with three sliders.
- PDA Screen Shader: a light flicker in everyday use: the backlight breathes, a soft band rolls down now and then, and about every 10 seconds the picture twitches for a moment. MCM: "Screen flicker" (0 = off). Interference from emissions is unchanged.

## 3.4.5

Tested in game by Expand (2026-12-28).

- Fixed: the task counter on the map ("3 ACTIVE / 1 COMPLETE") was drawn over the "Important Objects" filter button. It is back in the line above the filters, at the right end, next to the title of the active task.

## 3.4.4

Tested offline and in game automatically (Quark, English, run 20261228-000537): the chatter rule, and the layouts read while MCM collects its options. Not tested in game: Russian texts, the mod list of the crash report.

- Fixed: crash while the game loads, "ui_mcm.get() cannot be called during script load or on_mcm_load()". It happened when another mod made the game read the map icons while MCM was still collecting the options.
- With "Faction messages follow the PDA", the random messages of the "Communication Center" that are signed by a known character of a faction (Sultan, Voronin, Lukash and others) follow the same rule as other faction messages; a blocked one is replaced by another. Muting a faction also silences them, with the switch on or off. Anonymous messages always arrive.

## 3.4.3

Tested in game automatically (Quark, English, run 20261227-224300): sender lines, spacing and button row of the Messages tab, both icon frames. Not tested in game: the Russian labels.

- PDA, Messages tab: more room and a thin line between the messages.
- PDA, Messages tab: a message from a person shows the sender's faction and location, with the same rules as the message on the screen. Only for messages received from now on; one that arrives during a conversation or together with another message keeps its old line.
- PDA, Messages tab: "Show News" and "Show Dialogues" no longer overlap the "Factions" button. Their Russian labels are shorter.
- Map: the picture of the active task and the one in the task pop-up have the icon frame with the cut corner.

## 3.4.2

Installer only, the mod itself is unchanged.

- "Active Task Info" is now called "Active Task UI Enhancements" in the installer and has a picture.
- "Fatal Error 1.8: engine fix" is now called "Fatal Error 1.8 for older Modded Exes and Quark 1.5.5"; its text no longer asks to disable the separate mod.
- "Simplified Personal Adjustable Waypoints" has a picture.

## 3.4.1

Tested in game automatically (Fatal Error 1.8, Quark): a task taken elsewhere, the PDA closed during "Updating...", the "task finished" message, the taskboard key, the launcher and the counter. The other changes are tested offline only.

Known limit: on Quark the game can crash when a save is loaded while the 2D PDA (3D PDA off) is open. The likely cause is the engine; close the PDA first.

- Taskboard: a task you took in a conversation while its card was still on the board could be taken again, which started the running task anew. The card now goes, the task stays as it is.
- Taskboard: one faulty task, or a giver who walked out of range, no longer stops the whole refresh. Closing the PDA during "Updating..." no longer leaves cards without details. Of several givers of a task the nearest one is shown. The numbers of the categories are right, and a task that can't be taken any more says so.
- Active Task Info: the message "task finished, return to ..." is shown (until now only while a conversation was open). The name and level of the giver also appear when they belong to a squad, and the text never names a target who is already dead.
- Spy tasks count as finished when the spy has been brought to the giver, not when the spy joins you. "Urgent Orders" (New Tasks) stays active until the scientists have arrived.
- Tasks handed in from the PDA also pay the goodwill that the game gives only while the giver is nearby.
- The waypoint is no longer a row in the task list and in Contacts, where abandoning it left it half removed. Removing it no longer says "Task completed".
- Opening a random supply package shows what was in it again; "No disassembly messages" had hidden it.
- PDA: the old tab reacts to the first click after the taskboard key or an app of Fatal Error's launcher. The task list keeps its place after a click on a row.
- Fatal Error 1.8 is supported besides 1.7.9.6: the counter on the map comes back on every PDA model and stays off the "no signal" screen, the taskboard key respects a crashed or blocked PDA, and the taskboard is no longer a tab and an icon at once after a quick load.
- Fatal Error 1.8, installer: new option "engine fix" (the mod Fatal Error 1.8 Engine Fix, disable it). It stops the crash on engines without the new PDA functions, such as Quark 1.5.5.
- Messages: a sender known only by name shows no location when two people have that name. Muting a faction also removes its waiting messages, and Military and Sin now include the characters of Lost to the Zone.
- Without Better Tasklist, the titles in the game's own task list have no colour any more: the colour code was visible in the Discord status.

## 3.4.0

Not tested in game.

- With Milspec PDA or Fatal Error, faction messages follow the PDA. Your own faction and neutral ones always reach you; the header of a neutral sender says "Position encrypted" when your PDA can't show that faction on the map. Hostile factions, the Military, Monolith, Sin and UNISG are received only if your PDA can show them, then with their location. Tasks, companions, traders and emission warnings always arrive. MCM, Messages: "Faction messages follow the PDA" (on); off = as before.
- PDA, Messages tab: new button "Factions" with a list of the 12 factions, where you can mute each one. The choice is saved with the playthrough and also works with the MCM switch off.
- PDA, Messages tab, with Milspec PDA's progressive access: new button "PDA hacking" shows the collected data, the remaining time and the state of each faction's network.
- With Milspec PDA: a message about 12 in-game hours before the access to a network expires. MCM, Messages: "Warn before network access expires" (on).
- A message explains the new rule once in every playthrough.
- UDE: the MCM option "overhear other factions" is gone; its conversations follow the new switch. If you had turned only that option off, you will hear other factions again: mute them in the PDA, or turn the new switch off.

## 3.3.3

Not tested in game.

- Fixed: crash when a map pin with a name was placed or shown on the map (since 3.3.1).
- Fatal Error: the Taskboard tab has the colour of the other tabs on every PDA model.

## 3.3.2

Not tested in game.

- Fatal Error, MCM, PDA Screen Shader: new slider "Dirt on the screen" (1 = as in Fatal Error, 0 = clean glass). The dust is a pale film over the whole picture, in the sun and in the shade.
- The keys "Next track" and "Previous track" also change the radio station while the radio is on.
- Fatal Error: "Taskboard as a tab of its own" is on by default.

## 3.3.1

Not tested in game.

- MCM and PDA: tooltips stand above the mouse cursor, which covered their first letters (most with the 32 and 40 cursors). Without room above they stand below it.
- Fatal Error, HP iPAQ h1930: the metal above and below the screen is even and clean, and the grey rectangle in the middle of the screen is gone. Both were faults of this mod since 3.0.3.
- Fatal Error: the stain on the screen between the Contacts and Encyclopedia tabs is gone, and direct sunlight washes the picture out less. MCM, PDA Screen Shader: new slider for the sunlight.
- Relations: the cell of a faction with itself has a thin diagonal line instead of being empty.
- Map: the picture of the active task has a frame. MCM, Map: a slider for the size of the map icons (game restart); icons without a frame are 15% bigger than before.
- Map pins: the name above a pin is larger and centred on it. Typing in the pin or waypoint window no longer triggers hotkeys of other mods.
- Taskboard: tasks that give no details beforehand, such as "The Final Signal" of Cities of Ghosts, show their objective on the card. A text that is too long is cut at a word.
- MCM, Better Taskboard: "Taskboard as a tab of its own" (off, only with "Fatal Error: Yes" in the installer) moves the taskboard from the launcher to the top bar of the PDA.
- Fatal Error 1.8: the RF tuner's tab is also added on the PDA models that have a screen layout of their own.

## 3.3.0

Not tested in game.

- Map: picture and title of the active task are back at the left, where the game has them, and a click centres the map on the target. The counter of Active Task Info moves to the right end.
- MCM, Map: "Active task on the map" shows the title (default), the title with the distance to the target, or nothing. On another level it names the level and the approximate way there.
- The messages "Task completed" and "Task failed" no longer show [COMPLETE], [DELIVER] or a count in the title.
- Fixed: since 3.0.0 the taskboard loaded all at once, which could freeze the game when it was opened, and ignored its background settings. It loads in small steps again.
- MCM, Better Taskboard: one setting "Taskboard loading" (Smooth, Normal, Fast) replaces the five technical ones. Their old values are not taken over.
- MCM, General: one switch "Verbose log" (off) replaces the log switches of Better Tasklist, Better Taskboard, Statistic and Notification Sounds. Their old values are not taken over.
- Plain Anomaly: the PDA gets a Taskboard tab, and bounty and stash tasks no longer depend on a script of GAMMA.

## 3.2.0

Not tested in game.

- New part "Active Task Info", an option in the installer (recommended): Active Task UI Enhancements by simonwdev, merged with the author's permission. Disable the standalone mod; its settings are kept, except the colours and the place of the counter, which are fixed now.
- Better Tasklist: finished tasks are marked [COMPLETE], deliveries with the package in hand [DELIVER], fetch tasks show their count. Below the description: whom to return to, collected items, the target and the expected reward. The tracked task stays first, then finished tasks and deliveries. Without Better Tasklist the same texts are in the game's task list.
- Finished tasks have a green marker on the map and minimap (not the main story), and a message comes when a task is finished. A counter on the task tab shows active and finished tasks.
- Better Contacts: a delivery with the package in hand says "Package in hand".
- MCM: page "Active Task Info" with ten switches.
- Fixed compared with the standalone mod: the inventory is counted only after it changed, not several times a second for every fetch task; items with several uses count like in the game; the faction reward is there from the start; the money estimate includes GAMMA's factor for the level; the green marker shows on the compass of D.O.G.M.A; targets of Immersive Tasks stay secret.

## 3.1.1

Not tested in game.

- Map icons: a new style "Coloured, no frame", the symbols alone in the colours of the framed icons, for the map with the minimap and for the compass. "Coloured" is now called "Coloured, framed".
- Compass icons without a frame (coloured, pale, white) have a slight shadow, so they stand out on a bright sky.
- PDA messages on the HUD: faction, patch and location of the sender also for messages that give only a name (AlifePlus, many quest mods), for UDE's radio conversations and for companions. They come from the living NPC with that name, first among the NPCs around you, then in all squads. MCM, Messages: "Message senders: nearby NPCs only" (off) skips the squads, for weak CPUs or stutters.
- MCM: Waypoints has its options on the page itself, without the sub-page "General Settings". Your settings are kept.

## 3.1.0

Not tested in game.

- MCM: the page General is sorted into pages by topic: Map (zoom, icons, labels), Messages, Pictures (with frames) and Relations. Credits stand at the end of General, and so do the two options of the Fatal Error launcher. Tab names are shorter. Your settings are kept.
- Map icons have styles: coloured (as before), pale, white or the game's own, separately for the PDA map with the minimap (after a game restart) and for the compass. They replace the switch "Map Icons"; if it was off, both are set to the game's own.
- Relations: options to open the tab with numbers, to update companions automatically, and three sets of colours: muted (as before), bright and colour-blind friendly.
- PDA messages on the HUD: the header shows the sender's name first, then the faction. The faction patch stays in front.
- Installer: HD Map is a choice of three qualities: Optimized (135 MB of video memory, less than GAMMA's maps), Enhanced (245 MB, recommended) and HD (510 MB, the former Ultra HD Map).
- Installer: each size of the mouse cursor has a picture in true size.
- Living Devices patch: if the lights can't be placed on a PDA, the glow stays off until the PDA is taken out again and the log says so, instead of trying again every frame.
- An error in the game's item message no longer leaves its picture to the next message.

## 3.0.8

Not tested in game.

- Installer: the name of "Ultra HD Map" gives its video memory: 510 MB instead of 155 MB.

## 3.0.7

Not tested in game.

- Installer: "HD Map with sharp level maps" is now called "Ultra HD Map".
- Installer: the mouse cursor is chosen on two short pages without a scroll bar: arrow and size, then the colour of the sign (skipped when you keep your cursor).
- Installer: the Credits page lists the authors of every part as lines of their own.
- Installer: "Fix Advantech zoom" says that it is only for those who have the zoom bug.

## 3.0.6

Not tested in game.

- Installer: one feature per page. Mods you need to disable stand first in the text of each part, the authors in its header. HD Map is one choice of three (normal, sharp level maps, keep my maps); the Redux × Meadow map, Living Devices and the Fatal Error question share the page "Patches for other mods"; Fatal Error has two pages instead of three.
- Credits page in the installer (the last page) and in MCM (after General); the MCM page of each part starts with its authors.
- Exact quest item pictures and NPC portraits fix are no longer installer options: always installed, on by default. If you left one out in the installer before, switch it off in MCM, page General.
- MCM: new switches for PDA Relations Redesign and NPC portraits fix (page General) and a main switch for PDA Notes (its own page).
- NPC portraits fix does nothing without Dux's Innemurable Characters Kit, where most of its portraits come from. PDA Relations Redesign leaves the tab alone when another mod has replaced the code its companion list needs.

## 3.0.5

Not tested in game.

- Installer: Icon frames, Kill target crosshair, Map Zoom, Map Labels and Map Icons are no longer options. They are always installed and on by default; MCM switches them off. If you left one out in the installer before, switch it off there now.
- MCM: new switches for Map Zoom and Map Icons (page General, both work after a game restart) and a main switch for Map Labels (its own page). Frames and crosshair already had theirs.
- Installer: the name of "Sharp level maps" says that it uses more video memory.

## 3.0.4

Not tested in game.

- HD Map: the map of the whole Zone has finer ground (grass, trees, soil) between the levels. The original picture has little detail there, so it is texture taken from our level maps; roads, fields and clouds stay as they were. Same video memory as before.
- Sharp level maps: also a full-size map of the whole Zone (8192x16384) with even finer ground. Now about 510 MB of video memory in total instead of 470 MB.

## 3.0.3

Not tested in game.

- HD Map: the full-size level maps are back as an option in the installer, "Sharp level maps": clearly sharper when zoomed in a lot, about 470 MB of video memory in total instead of 155 MB. Off by default. 3.0.2 said the smaller maps look almost the same; that is not true at a close zoom.
- Fatal Error, "Pocket PC" PDA (the first one): everything on its screen looked 17% too tall. The screen now has the right proportions, like on the other PDAs; its frame is wider above and below it.
- Map Icons: leaders have an exclamation point instead of a crown.
- Map Icons: the compass of D.O.G.M.A shows the new icons too.

## 3.0.2

Not tested in game.

- HD Map: the maps need about 155 MB of video memory instead of 595 MB. Level maps are now up to 2048 px, the global map 4096x8192. They look almost the same, only softer when zoomed in very far. The full-size maps are gone.
- Living Devices patch: the dimmed glow textures of detectors need about 5 MB instead of 85 MB.
- The download is much smaller.

## 3.0.1

Not tested in game (offline unit tests only).

- Simplified Personal Adjustable Waypoints: fixed a crash when you add a pin or open its settings (`attempt to call method 'SetText'`).
- Waypoints: "Waypoint settings" no longer crashes when the waypoint has just ended, and the window closes by itself when the waypoint is reached.
- Waypoints: when the target of a waypoint is removed from the game, the waypoint ends. Before, it could jump to another object.
- Pins: a pin made or changed while pins are hidden stays hidden.
- Typing a pin's name or description no longer closes or lowers the PDA when the task board key or the "lower PDA" key is a letter.
- Better Taskboard: changes its language together with the game, without loading a save.
- Better Taskboard: less work per frame while the board is open. Code of the old cancel list is removed.
- PDA Statistic: an error in another mod's achievement no longer breaks the tab.
- Living Devices patch: the fading glow of detectors swapped a 22 MB texture almost every frame and may have read it from disk each time. Now about ten swaps per fade in and out, and the textures stay loaded. The fading is a little less smooth.

## 3.0.0

Not tested in game as a whole (offline unit tests only).

- Autolooter: its "Remote looting disabled" message no longer shows. No setting.
- Map Labels, level info: looks like the game's own pop-ups and shows only on the fully zoomed out map.
- Level info: where two levels overlap on the map (north of Cordon and Meadow), the level with the nearest place under the cursor is shown. Before, Meadow's pop-up came over Cordon.
- Level info: always right at the cursor. Near the left edge it stood far above it.
- Level info: marked stashes are now counted on the Quark engine 1.5.5 too.
- Level info: up to three dominant species instead of two. Rats and tushkanos still count for the mutant population, but are never named as dominant.
- New: mutant tracking database, an upgrade for your PDA. The level info tells about mutants only on a PDA that has it. Sakharov gives you the first one for his task "Recover the Tracking Device" (hand it in to him in person), then he sells it. One database upgrades one PDA. It shows the mutant population on every PDA model, and the dominant species on the best ones.
- MCM, Map Labels: "Mutants need a PDA upgrade" (on). Off: the PDA model alone decides, as before. In running games mutants disappear from the level info until you get the upgrade; earlier completions of the task don't count.
- Level info: a right click closes the pop-up until the cursor leaves the level, so it doesn't cover the map's menu.
- Level info: looks at the map 20 times a second instead of in every frame.
- Better Taskboard: distances were too short, for example 1.7 km from Cordon to the Army Warehouses, now about 5 km. The way inside a level is counted 1.5 times the straight line, because paths bend, and the ground between two levels on the global map counts too (150 m for transitions added by other mods, 30 m for labs and undergrounds). If you play with locked level transitions, only those you have unlocked count.
- Better Taskboard: more cards show a location and distance, for example "Clear the Meadow of mutants", "Dead Night" and "Mystery of the Swamps". Fetch tasks have none, because the item can come from anywhere.
- Better Taskboard: a target on your own level shows metres in a straight line, in hundreds and rounded down (373 m = "~300 m"), and "near" below 100 m.
- Map Labels: faction patches were missing at large bases that the game splits into several places with only one name, for example the Freedom base. People within 130 m now count at the named place.
- Map Labels: faction patches have a soft shadow, so they stand out from the map.
- Map Labels: the faction patches stand closer to the place name.
- Kill target crosshair: looks like the view through a scope, with a dark surround and a black outline on the reticle.
- MCM: every option of Better Taskboard has a hint. General, Better Taskboard, Map Labels and Waypoints are sorted into titled sections; saved values stay.
- Installer: a picture for Map Labels.
- Map Labels: until the Brain Scorcher is off, patches and level info show only Monolith and Sin on Radar and in the Red Forest.
- Map Labels: the name "Outskirts of Pripyat" was cut off by the map of the city's centre.
- Installer: the option "Simplified Personal Adjustable Waypoints" is back: a waypoint and map pins by right-clicking the PDA map. Disable "330- Personal Adjustable Waypoint - Catspaw" if you pick it. Waypoint and pins in your save are kept.
- Simplified Personal Adjustable Waypoints: fixed a crash with Interaction Dot Marks (`attempt to call field 'hide_hud_pin'`) when one of its marks disappeared.
- Fatal Error: waypoints and map pins now also work on the HP iPAQ h1945. Only the h1930 stays without them: its map menu no longer offers entries that do nothing, and Ctrl or Alt + right-click no longer gets around the limit.
- UDE (NPC radio conversations): a short freeze every few minutes is gone. The UDE Perf Patch is now part of PDA Expanded, always on; without UDE it does nothing. Remove the standalone patch.
- New: with UDE installed, half of its radio conversations come from other factions, neutral or hostile: those your PDA can show on the map (its model and, with Milspec PDA, the faction data you have collected). Without Milspec PDA and Fatal Error only your own faction talks, as in UDE. MCM, General: "UDE: overhear other factions" (on, shown only with UDE).
- UDE: Renegade players now hear Bandit conversations. UDE has none for Renegades, so their radio was silent.
- Expanded Notification Sounds: Zone news, UDE messages included, could stay silent with all sounds on default when another mod changed the way news is sent.
- Expanded Notification Sounds: new type "Deaths and replies" (Zone news page) for obituaries, death reports and the replies to them. Off by default, because the game sends them without a sound.
- New defaults, for new installs and for options you never changed: task board scan radius 150 m (was 100), task board key not bound (was J), message picture and title above the text on, crosshair opacity 90 % (was 60), notes window opacity 85 % (was 100), "No disassembly messages" on (was off), big launcher icons on (Fatal Error).
- New installer option Map Icons: new markers for "Important Objects" (traders, barmen, technicians, medics, guides, quest characters, leaders, beds, storage boxes) on the PDA map and the minimap. A dark square with one colour per role; before, all were teal, faded on bright ground, and guides looked like quest characters.

## 2.14.4

Checked in game on Quark 1.5.5 (2D and 3D PDA). Not tried there: dragging the map and the mouse wheel. Not run on the plain modded exes.

- Map Labels, level info on the Quark engine 1.5.5: the game's own box with the level's name no longer shows on the fully zoomed out map. Only our pop-up is left, always with the level's name as title. Tasks, level changers and circles keep their pop-ups.
- Level info: new words for the amounts. Mutant population is low, average, elevated or high; factions have a low, average, elevated or high presence. English and Russian.

## 2.14.3

Not tested in game (offline unit tests only).

- Map Labels, level info pop-up: "Mutants: some" is now "Mutant population: average" (low, average, high, very high), and "Mostly" is now "Dominant species". English and Russian.

## 2.14.2

The pop-up was tried in game on Quark 1.5.5 (2D and 3D PDA); the rest is as in 2.14.1.

- Map Labels: the level info pop-up now also works on the Quark engine 1.5.5, where 2.14.1 had to turn it off. On the fully zoomed out map the game's box with the level's name stays there, and ours with the info sits right next to it. Stashes are not listed on that engine, because it can't tell which places are marked.

## 2.14.1

Not tested in game (offline unit tests only).

- Map Labels: closing the PDA crashed the game on the Quark engine 1.5.5, which lacks an engine function that the level info pop-up needs (since 2.14.0). On such an engine the pop-up is now off, the game's own pop-up with the level's name stays, and the log has one line about it.
- Map Labels: on the same engine the log had an error at every start of the labels, because the list of map markers is missing too. The labels work as before; the game's circles keep their pop-up there.

To see the fixed crash: Quark 1.5.5, Map Labels installed, load a save, open the PDA and close it.

## 2.14.0

Not tested in game (offline unit tests only).

- Map Labels: new pop-up for a level on the zoomed out map, in place of the game's pop-up that only named the level: your tasks and marked stashes there, the factions with their patches, and in words how many people and mutants there are. A simple PDA tells no amounts and no mutants, a better one both, the best also the two most common mutants. Factions follow the rule of the patches ("Patches follow the PDA"); with that option off every PDA tells everything. New MCM option "Level info" (on).
- Map Labels: the game's circles on places no longer show a pop-up with the name that our label already shows. Circles without a label (for example anomaly fields) keep theirs, and with "Place names" off all of them do.

## 2.13.1

Not tested in game (offline unit tests only).

- Expanded PDA Statistic: the money of a task turned in from the PDA was counted almost twice as task money (since 2.13.0). The player's money was always right. Saves played with 2.13.0 keep the extra amount.
- Better Tasklist: a task given by a squad shows the squad leader's portrait, name and faction, also with picture frames off or not installed.
- Fatal Error: "Big icons" of the app launcher applies without loading a save.
- Living Devices patch: "PDA Glow Reach" works again (the default looks as before; higher values can let light through the PDA).
- Better Taskboard: the unused task cancelling code no longer hooks the game, unless a save still holds an unfinished cancellation.

## 2.13.0

Not tested in game (offline unit tests only).

- New installer page "Mouse cursor": the Kanon Team radiation cursor redrawn (credits: Kanon Team, Lord-Infernis, Mad55), white or bronze arrow, six sign colors, 26 / 32 / 40 px. Default: the cursor is not changed. It applies to the whole game.
- Quest pictures: the Cities of Ghosts quests "Family Heirloom" and "Disco in the Zone" show the photo album and the radio. The second album quest is now called "The Old Photo Album", so the two can be told apart.
- MCM: new option "No disassembly messages" (General page, off by default): hides the result messages of taking weapons, outfits, items and ammo apart. Tool warnings stay.
- MCM: the Map zoom hint now says that the map also reopens at this zoom after you walk more than 3 m (the game engine does this).
- Map Labels: faction patches show only factions that the place attracts in the game's simulation, so passing visitors (for example Sin at the Radar checkpoint) are left out. Places open to every faction show whoever is there. A squad that has already left is no longer counted.
- Better Taskboard: new look of the task cards. The reward has its own place on the right, in gold ("unknown" when the board can't tell it), titles are bright, labels dim, and "You have" is one line, green when inventory and nearby stashes together hold enough.
- Better Taskboard: the cards show how far the target is, for example "Location: Great Swamps (~1.3 km)". It is the way you walk, through the level transitions, so a lab under your feet is near and not a kilometre away as on the game's internal map.
- Better Taskboard: the cards can be sorted by reward (highest first) or distance (nearest first), with buttons above the list. The choice is kept in the save.
- Better Taskboard: long card text (for example "Cold-blooded Betrayal": name, faction, location, item) no longer runs into the reward line.
- Icon frames: pictures in dialogs have the frame of the HUD notifications (same MCM switch and shape; applies after loading a save).
- PDA notifications "Item received" and "Item lost": items with a quest item picture (about 340) show that picture; a weapon with a fitted scope shows its base weapon. Needs the installer option for quest item pictures. Other items show their inventory icon with a sharp and a soft shadow (armor and helmets drawn larger), on a background for their type in place of black: boards (weapons), tiles (medicine), rusty metal (tools, parts), canvas (outfits, helmets), concrete (the rest). A green plus or red minus at the bottom left tells received from lost.
- Item messages inside a dialog show the quest item picture too, for items that have one; others keep the game's box with arrows.
- Expanded PDA Statistic: with Artefact Identification installed, artefacts a trader hasn't identified yet are counted as "Unknown artefact" in the artefact statistics.
- Better Taskboard: a crash is prevented when a character leaves the area while the board is still loading.
- Better Taskboard: the taskboard key no longer opens the PDA over the inventory, a trade or a dialog, or after death.
- Expanded PDA Statistic: for a task turned in from the PDA, the compensation and the rounding up to 50 are now counted as task money.
- PDA Screen Shader: the effects scanlines, RGB pixel mask, color fringing, refresh bar and flicker are removed, with their MCM options. "Scanline density" is now "Fine detail" (how fine the glow and the blur of the matte haze are). New MCM defaults: fine detail 450 (was 340), glow 0.5 (0.12), vignette 1 (0.25), glass roughness 0.2 (0.35), reflection 2 (3), matte haze 1 (0.5), shade detection "Engine + model light". Values already saved in MCM stay.
- Map Labels: new MCM option "Patches follow the PDA" (on): a faction patch shows only if your PDA model could show that faction's squads, by the rules of Milspec PDA (faction data from hacked PDAs included) or Fatal Error. It works on every level. Off, or without these mods: all factions, as before.
- Better Contacts: people who are only nearby stay in the list, but their distance and "Show on map" are hidden if your PDA model can't show their faction on the map (rules of Milspec PDA or Fatal Error, as for the patches). Task givers, traders, mechanics and other unique characters keep both. Without these mods nothing changes.
- Fatal Error: tasks can be turned in from every PDA except the HP iPAQ h1930, now also from the GETAC. Cancelling works on every PDA, as before.
- Fatal Error: new installer option (selected by default): the task board also works on the GETAC, Advantech and Kulon PDAs, where Fatal Error blocks it.
- Map Labels: easier to read. Level names are brighter and no longer transparent, and six of them (Darkscape, Rostok, Wild Territory, Yantar, Pripyat, Generators) moved off bright ground; place names have a black outline.

## 2.12.0

Not tested in game (offline unit tests only).

- New part, Map Labels: names on the PDA map. Zoomed out it shows the levels (Cordon, Garbage); zoom in for about 100 known places (Rookie Village, 100 Rads Bar) with the patches of the factions that are there now, up to three per place. Own page in the installer and in MCM: level names, place names and patches can be switched off separately; opacity, patch size, "Only visited places" (off). It creates no game objects and adds nothing to the save. Replaces PDA Map Location Labels and Faction Icons; disable that mod.

## 2.11.0

Not tested in game (offline unit tests only).

- PDA notifications on the HUD: messages from a person have a header of two rows: time and the sender's location, then the faction patch, faction and name. Titles without a sender ("New task") keep their one row.
- PDA notifications on the HUD: the header is brighter. MCM: new slider "Message header brightness" (General page, 30-100%, default 85; about 55 is the original game).
- PDA notifications "Item received" and "Item lost": the game's picture (box with arrows) no longer shows behind the item's icon; the background is plain black.
- Better Contacts, with Immersive Tasks 1.4.0: after a job is turned in you can bargain with the client or threaten him for more pay. The rules and MCM settings are in Immersive Tasks.
- Better Taskboard: finding targets for bounty offers is much less work (it goes through the squads instead of every object id), for less stutter when the board refreshes. The rules for targets are the same.
- New MCM defaults: map zoom 15 (was 27), reward compensation 50% (was 40%), Better Contacts "Nearby" radius 150 m (was 68 m), Better Taskboard "Work limit per step" 3 ms (was 6 ms: smoother, the list fills more slowly). Values already saved in MCM stay.

## 2.10.1

Not tested in game (pictures only; no script changed since 2.10.0).

- HD pictures: 16 more task icons that still showed the game's small pictures now use a matching HD picture: 13 of the storylines and 3 of New Tasks (bandit, crosshair, zombie).
- HD pictures: new pictures for the corpse task icon and for the campfire, giant, Prometheus and swamp icons of New Tasks.

## 2.10.0

Not tested in game (shaders compiled offline against a stand-in for the game's `common.h`, unit tests).

- New part, PDA Screen Shader (by pedrowav): CRT lines, phosphor glow and glass with sun and sky reflections on the screen of the 3D PDA. Own page in the installer and in MCM; settings of the separate mod PDA Screen Shader are kept. Disable that mod.
- PDA Screen Shader works on the Fatal Error PDAs, which have their own screen shaders, and keeps the glitches of each PDA. The separate mod had no effect there.
- Fixed: the sun glare and lens flares shone through a raised 3D PDA that covers the sun. They now fade by the part of the sun that the PDA covers. MCM, General: "No sun glare through the PDA" (on).
- Compared with the separate mod: the screen no longer takes part in the TAA jitter (it is masked out of TAA and could shake), every setting has a hint, Russian texts.
- Better Contacts, with Immersive Tasks 1.2.0: ask a client for an advance (button "Advance" on the task) and pay it back ("Pay back"), also after the job was cancelled. Immersive Tasks' switch "Reports and advances from the PDA" and the PDA model rule of the Fatal Error part apply.
- HD pictures: the game's tiny default task icon (`ui_pda2_mtask_overlay`) is our HD compass now, also in dialogs: the "Location" line of "Recover <trader>'s Shipment" showed the old one.

## 2.9.0

Not tested in game (offline unit tests only).

- PDA notifications on the HUD: the message list can fill the screen up to its top edge; it stopped after about a third of the screen before.
- PDA notifications on the HUD: no scroll bar when the list is full.
- MCM: new slider "Message font size" (General page, -1 to 4, default 0 = original size).
- MCM: new switch "Message icon and header above text" (General page, off by default): picture, time and header on top, the message text below them at full width.

## 2.8.2

- MCM: "Message portrait size" is now 1 (original size) by default; it was 2. A value you saved yourself is kept.
- Installer: the option "Simplified Personal Adjustable Waypoints" is removed for now.

## 2.8.1

- Installer: the "Redux × Meadow HD Map" option can always be chosen (with "HD Map" on). It no longer checks whether the mod Redux X Meadow is installed, so it is no longer greyed out for other builds of that mod.

## 2.8.0

Not tested in game (offline unit tests only).

- Immersive Tasks: its bounties and "clear the location" tasks can be turned in from the PDA at any time (its MCM switch "Report jobs from the PDA", on by default). With Better Contacts the giver answers in the conversation, also when he refuses (too early); with Better Tasklist alone the answer comes as a message. Such tasks are never shown as "Ready", so the target's state stays secret. Without Immersive Tasks nothing changes.

## 2.7.5

Tested in game (Expand, 2026-12-19).

- Installer: the "Icon frames" picture is a current game screenshot with the HD portraits and task pictures.
- PDA Notes: the edit box of a new note no longer disappears after the first typed letter; a "%" in a note no longer breaks the reading view.
- Waypoint and Map Pins: a pin's name label is dropped with its object (it could be used after the engine freed it); "wipe all" removes only our own map spots and does nothing before the saved pins are loaded; pins whose object id now belongs to another object are removed; the pin menu works again after a language change.
- Quest item pictures: a repeated corpse quest no longer shows the previous item's picture.
- Contacts and Fatal Error: a PDA that cannot turn in tasks (tier limit) cannot turn them in from Contacts either, and says so.
- Statistic: a later PDA that reuses an object id is counted again.

## 2.7.4

Not tested in game.

- HD Map source folders merged: `70 HD Map` (all maps, Meadow of GAMMA included) and `71 HD Map Redux X Meadow` (the Meadow map laid over it). The installer offers the same choices as in 2.7.3.
- HD Map: all maps, the global map and the Redux × Meadow map included, are slightly less grainy and sharp; worn roads, concrete, cracks and overgrowth stay. The zoomed-out map is calmer, because the files now have mip levels. The maps use about a third more video memory for that.
- Installer: new pictures for HD Map and Redux × Meadow HD Map, made from the new maps.

## 2.7.3

Not tested in game.

- Installer, HD Map: only two choices are left. "HD Map" (the sharp maps with clouds; with it off the mod does not touch the maps) and, on the next page, the checkbox "Redux × Meadow HD Map". The checkbox is shown only after HD Map is picked and can be ticked only while the mod "Redux X Meadow" is installed and enabled in MO2 (checked by its file `gamedata\scripts\zzzzz_for_level_add_redux.script`). It replaces the Meadow map of GAMMA.
- Removed: default resolution maps, "without clouds", the "None" choice and the Meadow group (folders 70, 72, 73, 75, 76, 77) and their installer pictures. New picture for HD Map.

## 2.7.2

Not tested in game.

- Installer: new pictures for Better Contacts, Better Tasklist, Better Taskboard, Expanded Notification Sounds and Map Zoom; Icon frames show their frames picture again.
- Installer: credits in the option text and in MCM: ONLYTILT (PDA My Tasks2), 1xaxa (PDA Taskboard Redesign), qqq (co-author of the statistic window), Invertlook (HD Map), CatsPaw (Personal Adjustable Waypoint).
- Waypoint and Map Pins is now called "Simplified Personal Adjustable Waypoints" (installer, MCM page, readme); its text says it is a lighter version of CatsPaw's mod. It has no installer picture.
- Portraits of far away quest givers and Larger message portraits are always installed, the installer options are gone (both are set in MCM: "offline portraits" switch and the portrait size).
- Installer: the Redux X Meadow choice is renamed to GAMMA + mod "Redux X Meadow" (enable ONLY with "RxM" mod).

## 2.7.1

Not tested in game.

- Installer: every option has one game screenshot; the extra "more pictures" entries of 2.7.0 are removed (a FOMOD option can show one picture only).

## 2.7.0

Not tested in game.

- Waypoint and Map Pins reworked: a pin has an optional name (shown above the pin on the map), an optional description (shown as the hover hint only when you wrote one) and one of ten icons. Setting, moving and cancelling the waypoint work as before. The coloured pin sets, locks, body marks, NPC and patch icons, sidebar and stash conversion are gone, so three large textures (`paw_hud_assets.dds`, `ui_icons_paw_body_marks.dds`, `mcm_screenpos_preview.dds`) are no longer shipped.
- Waypoint and Map Pins, MCM: every icon has its own on/off switch. The icon used last is the default of the next pin. Old pins whose icon is gone show the red pin.
- PDA Notes: the text of a note is shown as wrapped text; the "Edit text" button switches to the edit box, "Read view" switches back. An empty note opens in the edit box.
- Installer: the pictures of the options are real game screenshots (several per option where useful).

## 2.6.3

Not tested in game.

- Better Tasklist: with Immersive Tasks (0.1.1 or newer) installed, a task's card also shows what you know about the target or the place: name, faction, map and, in Hardcore, when it was last seen.

## 2.6.2

Not tested in game.

- HD pictures: the compass of storyline tasks is redone as a worn field compass, darker and closer to the game's own picture.
- Better Taskboard: an offer without a picture of its own, such as "Recover Sidorovich's Shipment" before you take it, shows this compass instead of the game's tiny blurry one. The shipment's own picture comes once the task is taken, because only then the quest picks the item.

## 2.6.1

Not tested in game.

- Quest item pictures: the items of the four corpse quests (two shipments of Sidorovich, Petrenko's and Sakharov's) have a picture. Before, these quests kept the quest's own picture.
- Quest item pictures: the guitar, harmonica, hand watch and both night-vision headlamps (1PN93-1, PN21KL) are redone.

## 2.6.0

Not tested in game.

- Expanded PDA Statistic: PDAs are counted when you pick them up (once per item), not when you hand them to a trader, so PDAs you take apart count too. The list shows them by type (common, uncommon, rare); the old by-faction delivery counts stay in a separate section of saves that have them.
- Expanded PDA Statistic, Money: new line "Other bonuses" for money other mods or the game pay to you outside trading, task rewards, finds and PDA hacking (for example mods that buy items for money).

## 2.5.11

Not tested in game.

- Quest item pictures: new pictures of models we built ourselves, for fetch quests that asked for a guitar, a harmonica, a hand watch and the two night-vision headlamps (1PN93-1, PN21KL). The game's own models of these did not render well.

## 2.5.10

Not tested in game.

- Quest item pictures: the guitar and harmonica pictures of 2.5.9 are removed (the renders were wrong). Those quests show the quest's own picture again. The PDA and Leatherman pictures stay.

## 2.5.9

Not tested in game.

- Quest item pictures: five more items asked for by fetch quests have a picture: PDA (common and uncommon, the PDA picture of the rare one), Leatherman, guitar and harmonica. They are the game's own models, so the harmonica is as dark as in the game.

## 2.5.8

Not tested in game.

- Quest item pictures: the corpse quests ("Recover <trader>'s Shipment") show the picture of the item the quest put on the corpse, in the taskboard and the quest messages. Before, they kept the quest's own picture (the compass). An item without a picture of ours keeps the quest's own picture.

## 2.5.7

Not tested in game.

- Better Taskboard: a task card could show the picture, title and text of another task. Each card took the details of the n-th message sent while the board was prepared, so one task that sent no message (for example a mutant hunt whose squad was already gone) moved every later card by one.
- Lower PDA key: new MCM option "block other mods' keys while lowering" (on). Off: keys other mods send in answer to our reload press are no longer dropped.
- Lower PDA key: if releasing the key fails, the game's key handler is still put back.
- Better Taskboard: the labels of delivery tasks (name, faction, location, item) were Russian in every language and garbled; now English and Russian texts.
- Better Taskboard: a failed refresh with async refresh off no longer leaves the board's NPC as the "talking" person, which could make real dialogs and trade act on the wrong NPC.
- PDA receiver: +1 and +10 turn it on from Off (at least at the lowest frequency); before, they did nothing. With a radio mod other than New Extensible RF Sources the PDA-only mode no longer replaces its sounds.

## 2.5.6

Not tested in game.

- Contacts: the "Show on map" marker has a map spot of its own. Before, it used the game's VIP spot and could remove a story character's VIP marker or be removed by it.
- Lower PDA key: the diagnostic log lines are gone. The cause of the Escape is known: MCM Keybind Overview's shortcut was on the same key as the game's reload (F10). PDA Expanded keeps blocking it; move that shortcut to a free key if F10 is your reload.
- Better Tasklist: no false error line and no extra work in the taskboard when our Better Taskboard is installed next to the standalone Custom iTheon's PDA Taskboard Gamma.
- Errors raised inside a task's reward effects now show the line that failed in the log.

## 2.5.5

Not tested in game.

- "Item lost" notifications show the icon of the item you gave away, like "Item received".

## 2.5.4

Automated run of the Contacts and Tasklist scenarios passed (15 of 15); the other changes below are not tested in game.

- Changing the game language while playing no longer leaves the old language in the Better Tasklist window, its map button, Contacts, Statistics, Relations and the RF receiver. No restart needed.
- Better Tasklist: the leftover decoration above the scroll bar is gone.
- Map tab: the map begins a little lower and no longer touches the filter buttons above it. Its bottom edge stays.
- RF receiver: "Back to Launcher" is at the top right, where the Artefact Almanac has its "Back" button.
- MCM, General: "Notification frame shape", cut corner (default, as before) or rectangle.
- Better Taskboard: the "Cancel tasks" section is gone. Tasks are cancelled in Better Tasklist, Better Contacts or in person.
- Contacts: the NPC now answers "Where do I find you?" (sends the location, then "Check location" opens the map centred on them) and "I'm coming". Three phrases each for every faction and traders, in both languages.

## 2.5.3

Not tested in game.

- Notification icons have their bevelled bottom-right corner back, as before 2.5.0. Contacts portraits keep the plain frame.

## 2.5.2

Not tested in game.

- Contacts: phrases rewritten by Expand (Russian), the English ones follow them.

## 2.5.1

Not tested in game.

- PDA notifications show their pictures whole. The engine cut a quarter of the width off at the sides on a 16:9 screen (the scales' pans, for example).
- The scales picture is the one of 2.4.0 again; the redrawn one of 2.5.0 is gone.

## 2.5.0

Not tested in game.

- Key that lowers the 3D PDA: the log of 2.4.0 showed that some mod answers the PDA key with an Escape press, which put the PDA away. That Escape is now dropped; the log (`[PDAX]`) names its sender. To reproduce: bind a key in MCM (F6), raise the 3D PDA, press it.
- Contacts: when you cancel a task, the NPC asks "You mean ...?" instead of saying only the task's name.
- Contacts: the radius in which people nearby are found is an MCM option, 20-300 m (default 68, as before).
- Contacts: a long name no longer runs over the task count in the list, or into the text of a conversation.
- No dark panel behind the tab buttons any more (map, tasks, statistics, relations, encyclopedia, messages, radio, warfare).
- Notification icons and Contacts portraits have a plain rectangular frame. Its cut corner was painted in the colour of the PDA's panels and showed as a dark triangle.
- New "supporter of balance" picture (reputation messages): the whole pair of scales; the old one showed only the lower half.
- MCM: Better Tasklist and Better Contacts have pages of their own; "text fit" is a section of the Better Taskboard page. Saved settings are kept.
- Active Task UI Enhancements: its task counter is placed left of our info line on the map tab instead of over the tab buttons, unless you moved it yourself. Switch it on in that mod's MCM.
- All phrases of the Contacts conversations are in one text file, `tools/contacts/phrases.txt`.

## 2.4.0

Not tested in game.

- Installer: Better Tasklist and Better Contacts are two options now, both on by default, and each works without the other. Without Better Contacts the tasklist's "Turn in" and "Cancel" act at once; without Better Tasklist "Show on map" of the Contacts tab opens the game's own map. Their shared task rules, reward message and MCM page (now "Better Tasklist and Contacts") come with either.
- PDA notification "Item received": shows the icon of that item over the dimmed game picture. Not for messages inside a dialog.
- The sniper task picture is black and white and has no reticle painted in. With the "Kill target crosshair" option the reticle is drawn over it, as over kill targets, on taskboard cards, in PDA notifications and in the Better Tasklist, and follows the MCM switch and opacity. Not in the PDA message history.
- Contacts: button captions were off centre and backgrounds had the wrong width ("Show on map", "Pin", "Remove", "Close", task buttons).

## 2.3.0

Not tested in game.

- HD Map: new maps (HD-Map 0.2.4). The installer offers: no map, default or upscaled resolution, Meadow of GAMMA or of Redux X Meadow, with or without clouds. They replace the maps of 2.2.x and the Sharp / Light choice of the global map.

## 2.2.1

Not tested in game.

- Contacts: the restock time shows only for traders, mechanics, medics, leaders and other unique characters, not for ordinary stalkers.
- Contacts: the selected person is highlighted more clearly in the list.

## 2.2.0

Run automatically (2026-12-17, suite `pdaxct`, runs 20261217-062603 and 20261217-063842): all 9 scenarios pass. Not tested by hand.

- New Contacts tab (part of Better Tasklist): givers of your tasks, people you talked to and people nearby, with role, place, reputation, restock time, "Show on map", pin and remove. Ordinary stalkers are forgotten after 7 days unless pinned.
- Tasks are turned in and cancelled in a conversation on that tab, with the lines of the talk in person. The tasklist buttons open it. Warfare keeps the direct buttons, because its own tab replaces Contacts.
- Storyline tasks, and item tasks while "turn in item tasks" is off in MCM: the NPC asks you to come in person. The lines depend on the NPC's and the player's faction.
- Every ready task has a "Turn in" button in the tasklist now.

## 2.1.6

Not tested in game.

- HD pictures: the compass of storyline tasks (`ui_iconsTotal_storyline`) is our own picture now; it was the game's 83x47 one. Better Tasklist also uses it for tasks without a picture, in place of the Compass artefact.
- Quest pictures: the hunted chimera stands upright with both heads in view.
- Test build for the key that lowers the 3D PDA: with some setups it puts the PDA away instead. After the key press the log gets the PDA's state and all key events for 2 seconds (`[PDAX]`). To reproduce: raise the 3D PDA, press R, then close the game and send the log.

## 2.1.5

Not tested in game.

- Better Tasklist: some tasks have no giver in the game's data. For such tasks taken from now on, the NPC you are talking to when you get the task is shown as the giver. Display only: turn-in and rewards are unchanged.
- Better Tasklist: a portrait of a hooded stalker with a question mark in place of the face, in the style of the other portraits, replaces the gray noise when the giver is unknown.

## 2.1.4

Not tested in game.

- A key of our own lowers the raised 3D PDA (MCM, R by default), on every tab. It replaces the aim key of 2.1.3, which right clicks got in the way of. For setups where a mod owns R and the game's reload action is on another key.
- HD Map: level maps are the clean upscale of 2.0.1 again, without the abandoned look of 2.0.2 and 2.0.3.

## 2.1.3

Not tested in game.

- Crash without a log when Esc or the PDA key was pressed with the 3D PDA raised: those keys are no longer changed and put the PDA away at once, as in the unmodded game. Cause not proven:
  2.1.2 pressed the reload key from inside the key event. To test again: raise the 3D PDA, press Esc; raise it, press the PDA key.
- The aim key now lowers a raised 3D PDA, and raises it again as before. Not on the map tab, where the right click opens the map menu. The reload key must be bound. New MCM switch instead of the Esc one.
- MCM: one entry, PDA Expanded, with a page for every installed part. Saved settings are taken over.
- Relations: the legend is next to the header, "Show numbers" is at the right edge with its checkbox after the text.

## 2.1.2

Not tested in game.

- Icon frames (part 4) also on the pictures of the PDA message history (Messages tab), with the option "Frames on contacts, articles and messages".
- Better Tasklist shows the quest item and mutant pictures (part 2) instead of the task's stock picture. A task without a picture shows the full-size compass instead of the game's tiny
  default one.
- The PDA key lowers a 3D PDA first, like Esc. Each such press with the PDA up logs its state (`[PDAX]`).
- Relations: the view button is now a "Show numbers" checkbox; the auto-update label of the companions is no longer cut off.

## 2.1.1

Not tested in game.

- Installer and readmes now say what the Waypoint and Map Pins part leaves out, including fast travel to new pins, and list its MCM page. No game files changed apart from version numbers.

## 2.1.0

Not tested in game.

- New part: PDA Relations Redesign (from 0.1.0), a clearer Relations tab.
- New part: Waypoint and Map Pins (from 0.1.2), a cut-down Personal Adjustable Waypoint by Catspaw. Disable mod 330 with it.

## 2.0.3

Not tested in game.

- HD Map: the abandoned look of roads and concrete is half as strong.

## 2.0.2

Not tested in game.

- HD Map: roads and concrete on the level maps look abandoned: dirt, cracks, ragged edges and plants growing through. The global map is unchanged.

## 2.0.1

Not tested in game.

- HD Map: all level maps and the global map are rebuilt from GAMMA's maps (real ground texture), AI upscaled, in the colours and with the clouds of IL BetterMaps Grey. Limansk and Pripyat (l11) are twice as large as before. The Redux X Meadow map is redone from its 2048 source.
- HD Map: the global map comes in two sizes, Sharp 8192x16384 (default) and Light 4096x8192.
- PDA: the first Esc lowers the 3D PDA so you can walk, the second puts it away. MCM option "Esc lowers the PDA first", on by default.
- Relations tab: the text next to the button is gone.
- PDA Notes: launcher icon in the grey of the other icons; opacity slider (also in MCM); no X, "Press Esc to close" in its place.
- RF receiver: the PDA has it only with an app launcher (Fatal Error, Mod App Creator). It no longer replaces the Radio tab, and a receiver left on in an old save stays off without the launcher.
- Black and white kill targets are part of Better Taskboard; the MCM option is removed.
- Installer: launcher icon fixes install by themselves, scanlines are on by default, clearer texts for HD Map, Fatal Error and Living Devices.

## 2.0.0

HD PDA Icons Overhaul is now PDA Expanded. Not tested in game.

- Merged: PDA My Tasks2 (Better Tasklist), PDA Taskboard Redesign 1.3-test and Taskboard Redesign Fixes 0.1.0 (Better Taskboard), SoC style PDA statistic window 1.1.5 (Expanded PDA Statistic), PDA Notes 0.1.0, PDA Notification Sounds 1.0.6 (Expanded Notification Sounds), Advanced map scale in the PDA (Map Zoom), IL BetterMaps Grey 1.0 and Meadow Grey PDA Map 0.1.0 (HD Map), Fatal Error Patches and Improvements 1.0.9.
- Better Tasklist: a task turned in from the PDA shows one money message with the reward and the item compensation together, rounded up to 50.
- Better Tasklist: the My Tasks turn-in patch is built in. The Task List button works with Fatal Error without replacing its script.
- Map Zoom: the limit is an MCM option (6 to 30, default 27), works after a game restart.
- Better Taskboard: two missing Russian strings.
- Installer: language page, one page per part, pictures and descriptions for every option.

## 1.0.5

- Icon frames (part 4) also on the task cards of PDA My Tasks: NPC frame on the giver portrait, task frame on the picture (follows MCM "Frames on task cards"). A giver that is a squad (My Tasks shows noise and "unknown") gets the portrait and name of its first member (follows "Offline portraits fix"). Does nothing without PDA My Tasks. Not tested in game.

## 1.0.4

- Larger message portraits: the picture box now keeps the shape of the 83x47 news pictures at any resolution, so changing the size scales the picture instead of cropping it (the engine crops a picture to its box). The slider now goes from 0.5 (smaller than the original) to 3.

## 1.0.3

- Icon frames (part 4) also on the Statistics tab of SoC style PDA: the leaderboard portraits get the NPC frame, the achievement pictures the notched ring. Follows the MCM option "Frames on contacts and articles". Needs SoC style PDA (the engine's own Statistics tab stays unframed).
- Not framed: message-history pictures (built by the engine, no way to attach a frame).

## 1.0.2

- Icon frames (part 4) also on the portraits of the PDA Contacts tab and on the Encyclopedia pictures: a double line, and notches at two opposite corners on achievement articles. New MCM option "Frames on contacts and articles".
- Not framed: leaderboard, achievements and message-history pictures (built by the engine, no way to attach a frame).

## 1.0.1

- 23 pictures of the HD pictures and Scanline style sheets redrawn after player notes.

## 1.0.0

- First public release. Same content as 0.8.2.

## 0.8.2

- Sniper picture of kill quests: a hooded stalker with a masked mouth, standing without a weapon.

## 0.8.1

- New sniper picture for kill quests: a clean render of a stalker aiming, in place of the damaged old picture.

## 0.8.0

- New installer option "Scanlines and softer colours" for the mod's icons, task and quest item pictures (off by default).
- The sniper picture of kill quests has the same crosshair as real targets: same place, same thickness.

## 0.7.10

- Much less wear on the duct tape, the grease jar and the sausage.

## 0.7.9

- Less wear on the caffeine box, duct tape, grease jar, stimpack, Rusak gun oil, sausage casing, the three sewing kits and the solvent bottle.
- New smooth anti-rad capsules in clear blister pockets.

## 0.7.8

- Blood on mutant hides is darker, like dried blood; on faction patches a little darker.
- Tea and mineral water are larger; antibiotic, anti-rad, cigar, antidote, jar and joint pictures are smaller.
- New models: cyan tablet strip, fracture hand and lurker tail. The sewing kit has more detail.
- Sausage has a textured casing, the battery has a Russian label, the marijuana bag has no blood.
- More wear on several items that looked new; less on the tobacco box, injector and sleeping bag.

## 0.7.7

- Faction patches and mutant hides have a little blood and dust.
- Weapons and several items show light wear; the metal magazines are more worn.
- Upgrade kits no longer have the yellow tier arrows.
- New models: sleeping pills, chlortetracycline blister, joint (unlit), marijuana (a bag of buds), mirror.
- PDAs have a working screen; bandage and gun oils are smoother; beer glass is darker and shinier; the expert toolkit is bigger.
- The chimera hunt picture is new and crouches.

## 0.7.6

- Mutant hides (all but boar and chimera) are new: flat furred or leathery pelts made from each mutant's own skin.
- The cat mutant stands upright instead of lunging.

## 0.7.5

- Cleaning kits are laid out like their inventory icons: open tins, a deep tool box with a handle and a canvas ramrod case. Much less wear, no rust stains.

## 0.7.4

- Cleaning kits look used: dirt, rust, scratches, stained patches and rags, worn labels, spare rods and instructions in the lid.

## 0.7.3

- Cleaning kits and the ramrod set are open cases and a pouch with solid rods, brushes, oil and patches.
- The flashlight has a reflector, a bulb and a glossy glass lens.
- Pills sit in clear plastic blister pockets; the radioprotector strip is smaller.

## 0.7.2

- The cooking kit is shown as a portable gas stove.
- The poltergeist picture has no body: lightning and lifted things in a dark room.

## 0.7.1

- Quest item pictures: many item pictures redone: bottles and cans stand, small kits are larger and laid across the picture, no more
  ground or asphalt under items.
- New models for pills, the injector, sewing kit, sleeping bag, tape, canteen, steel wool, bread, cards and the cat thyroid.
- Mutant hides are thick folded pelts; lurker and psysucker hides have their own pictures.
- The poltergeist is shown as a creature, like the other mutants.

## 0.7.0

- Quest item pictures: medicine, food, junk, backpacks and the rest of the requestable items have pictures now.
- Item pictures redone: many more surfaces and lights, soft backgrounds, sharper models.
- Mutant hides are shown as real pelts.

## 0.6.0

- Quest item pictures: many more "bring item" quests show the requested item: all mutant parts and hides,
  drinks and smokes, repair supplies and kits, devices, tools and upgrade kits (chevrons show the kit tier).

## 0.5.1

- NPC portraits fix is on by default.
- Corrected its requirement: only Dux's Innemurable Characters Kit, not Better Portraits Icons.

## 0.5.0

- New installer option, off by default: NPC portraits fix (from NPC Portraits Fix 1.0.0).

## 0.4.0

- MCM settings for every installed part except the HD pictures: on/off switches, frame brightness, crosshair
  opacity and message portrait size.

## 0.3.0

- New installer option: larger NPC portraits in HUD PDA messages (from PDA Message Portrait Size), size slider in
  MCM (1-3, default 2).

## 0.2.0

- The kill target crosshair is its own installer option (it was part of the quest item pictures).
- Demo pictures in the installer for quest item pictures, icon frames, black-and-white targets and the crosshair.

## 0.1.0

- First version: HD PDA Notification Icons 1.2.4, Quest Item Pictures 0.3.1, Taskboard Redesign Icon Frames 0.5.0
  and Taskboard Redesign Offline Portraits 0.2.0 merged into one mod with installer options.
- Painted picture style only (the Clean style is not included).
- No MCM menu: parts are chosen in the installer; frame brightness is fixed at 140.
- Icon frames and black-and-white kill targets are separate options.
