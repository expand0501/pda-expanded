# PDA Expanded: in-game test list

## 2.11.0 to 2.14.4 (one pass)

None of this was tested by Expand yet. Build: 2.14.4 (the live link "PDA Expanded (Claude live)", or the zip with every part and "Fatal Error: Yes").
On Quark 1.5.5 only our level info shows, the game's box with the level's name must never appear (since 2.14.4); marked stashes are not listed there.
Priority order: with little time, do parts 1 to 4. "FE" = needs Fatal Error, "IT" = needs Immersive Tasks 1.4.0.
Setup: a mid-game save with several tasks, a marked stash, a few PDA models, and a second save made before 2.11.0.

Autotest first: suites `pdaxmap` and `pdaxnew` (`tools\autotest\suites\`), written 2026-12-24. `pdaxmap` found the crash fixed in 2.14.1 (`docs/history.md`, "Test runs"); the rest of it and `pdaxnew` are not run yet. What they pass needs only a look.

### 1. Start, saves, log

- [ ] Load the old save, play a minute, save, load again: no crash, nothing twice (tabs, buttons, labels).
- [ ] Open the PDA and click through every tab, then change the level and open the map again.
- [ ] MCM, PDA Expanded, in English and Russian: no raw text ids. Press "Default" on the PDA Screen Shader page: the PDA picture stays readable.
- [ ] After the session: no line in `xray_*.log` that starts with `!` and has `[PDAX`, `[HPIO]`, `[PdaxDistance]`, `[TaskboardTextFit]`, `[TCD]` or `[SoCPDA]`.

### 2. Map Labels (2.12.0 to 2.14.0)

- [ ] Zoomed out: level names readable, also Darkscape, Rostok, Wild Territory, Yantar, Pripyat, Generators. Zoomed in: place names with a black outline and up to three patches.
- [ ] Zoomed out, cursor on a level: our pop-up shows your tasks, marked stashes, factions. Watch for the game's own pop-up flashing at the end of zooming out.
- [ ] Same level with PDA 1, 2 and 3: 1 tells no amounts and no mutants, 2 both, 3 also the two most common mutants. Do the words "low / average / elevated / high" (presence of a faction, mutant population) feel right?
- [ ] Patches: a weak PDA shows fewer factions than a strong one, also after changing the PDA. "Patches follow the PDA" off: every faction.
- [ ] A circle on a labelled place has no second pop-up with the name; an anomaly field keeps its own. "Place names" off: all circles have theirs again.
- [ ] "Level info" off: no level pop-up. "Level names" off too: the game's pop-up is back.
- [ ] Map open for a minute, zooming (mouse wheel) and dragging in a busy level: both work as before, no stutter.

### 3. Task board cards (2.13.0, 2.13.1)

- [ ] Reward on the right in gold ("unknown" when not known), long cards ("Cold-blooded Betrayal") don't run into it, also in Russian.
- [ ] "You have" on a fetch card is green only with enough items in the inventory and nearby stashes together.
- [ ] Distances make sense for the own level, a neighbour level and a lab. The variant arrows change text, distance and reward together.
- [ ] Sort by reward and by distance; the order stays after save and load. MCM "Show reward estimate on task cards" off hides the reward.
- [ ] Bounty offers still appear, no stutter when the board refreshes.
- [ ] The task board key does nothing in the inventory, a trade, a dialog and after death.

### 4. Turning in, Contacts, statistics (2.11.0 to 2.13.1)

- [ ] Note the task money in the statistics, turn in one task from the PDA: it rises by exactly what you were paid (reward + compensation, rounded up to 50).
- [ ] A task given by a squad shows the leader's portrait, name and faction.
- [ ] Contacts with a weak PDA: a nearby loner has no distance and no "Show on map"; a trader and a task giver have both. With PDA 3 the loner has them too.
- [ ] FE: turning in works with the GETAC (Tasklist and Contacts), not with the HP iPAQ h1930. Cancelling works with both.
- [ ] FE: the task board opens on the GETAC, Advantech and Kulon (launcher icon, tab, key); their item descriptions have no "Taskboard" line.
- [ ] IT: after a turn-in in Contacts, bargain once and threaten once; the money paid is right.
- [ ] With Artefact Identification: an unidentified artefact counts as "Unknown artefact" in the statistics.

### 5. Messages (2.11.0, 2.13.0)

- [ ] A message from a person has two header rows: time and location, then patch, faction, name. "New task" has one row.
- [ ] MCM "Message header brightness" 30 and 100 changes it.
- [ ] Receive and lose: a quest item, a scoped gun, a medicine, a tool, an outfit. Right picture and background, green plus or red minus at the bottom left, clean fade out.
- [ ] Give and get an item in a dialog, then keep talking and play on: right picture, no error, inventory normal.
- [ ] "No disassembly messages" on: taking a weapon and an item apart is silent, tool warnings still come. Off: messages are back.

### 6. Look (2.13.0, 2.13.1)

- [ ] PDA screen by day, by night, in rain and with a lamp behind you: readable, no black or flickering screen, on each PDA model you own (FE).
- [ ] FE: "Big icons" of the launcher changes without loading a save.
- [ ] Living Devices: "PDA Glow Reach" at the default looks as before; a higher value reaches further.
- [ ] Pictures in dialogs have the frame chosen for the notifications (after loading a save).
- [ ] Cities of Ghosts: "Family Heirloom" shows the photo album, "Disco in the Zone" the radio.

### 7. Second install, only if you want to check the installer

- [ ] A "Mouse cursor" choice: right arrow, sign and size in the main menu, inventory and PDA; the click point is the arrow's tip.
- [ ] FE: without the option for the GETAC, Advantech and Kulon the task board is blocked there.

### Results

Date, MO2 profile, engine, failed points (with the log file's name):
