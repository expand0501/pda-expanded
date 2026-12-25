# Demo video: shot list

State: approved by Expand (2026-12-24), scenes written: `zzz_claude_demo_pdax.script`. **Not run in game**: offline tests and
the dry run pass, the rehearsal is next. How demos are made: skill `gamma-demo`. About 80 s. Written against 2.14.0; compared
with the 3.0.0 source on 2026-12-25: the functions the scenes use are unchanged.

```powershell
powershell -ExecutionPolicy Bypass -File tools\autotest\demo.ps1 -Mod pdax -Save claude_test_pda -Rehearse
```

First person, the real 3D PDA raised to the eyes, game in English, save `claude_test_pda`, daylight on open ground.
No camera movement: the mouse cursor glides to each button and the screen changes. Demo Camera only hides the HUD.

| # | Shot | What happens | s | English caption | Russian caption |
|---|---|---|---|---|---|
| 1 | `pdax_map` | whole Zone with level names, then zoom in on Cordon until places and faction patches show | 16 | The map shows places and the factions there | Карта показывает места и кто там находится |
| 2 | `pdax_board` | all offers, then the bounty and fetch categories, a short scroll | 14 | A new taskboard with pictures and rewards | Новая доска заданий с картинками и наградами |
| 3 | `pdax_turnin` | task list, filter "Ready to turn in", turn in one task, the money message | 14 | Turn in tasks right from the PDA | Сдавайте задания прямо из КПК |
| 4 | `pdax_contacts` | contacts list, a task giver's card, the conversation about giving the task up opens (no answer is chosen) | 14 | Talk to task givers without walking back | Говорите с заказчиками, не возвращаясь к ним |
| 5 | `pdax_relations` | Relations tab, the cursor moves over two factions | 10 | See how every faction feels about you | Узнайте, как к вам относится каждая группировка |
| 6 | `pdax_notes` | the notes window opens over the PDA, one filled note | 10 | Keep your own notes in the PDA | Ведите свои заметки в КПК |

Staged, for the post:
- Tasks of shots 3 and 4 are taken during the setup; the one turned in is brought to its last stage by the script.
- The notes of shot 6 are written by the script.
- MCM: nothing is changed except "pause" of PDA Notes (off, also its default). The rest is what profile `Claude Test` has:
  compare it with the defaults before the post.

Not shown: statistics, notification sounds, HD icons as a comparison, screen shader, cursor, Fatal Error parts, waypoint
and map pins (65: an installer option again since 3.0.0, but not in the live link the demo uses).

## Before recording
- Profile `Claude Test` uses the live link `PDA Expanded (Claude live)` (2026-12-25), so the demo shows `live\gamedata`:
  `tools\live.py --check` must report 0 to copy. No install needed.
- Map Labels (shot 1, since 2.12.0) and the new task cards (shot 2, 2.13.0) are newer than the last tag, v2.10.1, and not
  tested in game. Record when that version is tested and released.

## Check in the rehearsal
- Shot 1: the level info pop-up (2.14) shows over the zoomed-out map: does it appear at the waiting cursor (`CORNER`)?
- Shot 1: the map zooms by its numpad keys while the PDA counts as the flat one for one call (`zoom_key`); read in the
  engine source of the modded exes, the test runs use Quark. Speed and depth: `ZOOM_EVERY`, `ZOOM_MORE`.
- Shot 3: the money message must not cover the task or the conversation. The shot fails when no bounty or assault task is on offer.
- All: captions below the PDA frame (`CAPTION_Y`), no HUD parts, the cursor on the buttons.
- The last picture run (`pdaxshots`, 2026-12-18) ended in its log right after the map, before the switch to the task list; the
  reason is unknown. Shots 1, 3 and 6 use the same switch.
