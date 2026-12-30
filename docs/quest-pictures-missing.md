# Missing quest item pictures

Checked 2026-12-18, MO2 profile `Claude Test` (`tools/quest-items/list_fetch.py "Claude Test"`; "done" = listed in the mod's
`qip_pictures.ltx`): fetch quests can request 334 sections, **none is missing**. The four corpse quest items (`rioc_*`) and
the kill-mutant pictures (`hunt_*`) are done too.

Other task types, checked 2026-12-31 in the winning task configs of the same profile (no wrong picture found):

| Type | Tasks | State |
|---|---|---|
| Fetch a weapon for Warfare | 2 | use `<task>_fetch`: covered |
| Several items (`tasks_multifetch`) | 2 | had none (the game's default). Freedom's shows the medkit now; `army_south_mechan_mlr_task_4` (`prt_i_transistors`, `prt_i_copper`, `prt_i_scrap`) still needs a picture |
| Delivery | 7 | the game's general picture; `quest_package_1` to `_8` have none |
| Stash (`drx_sl_quest_item_1` to `_3`) | 21 | the game's general pictures; the three items have none |
| Stash (New Tasks Addon: `nta_quest_documents`, `nta_quest_pda`) | 3 | the quest's own picture |
| Laboratory documents (`drx_*_documents`) | 10 | the game's general picture |
| Fate (find a person), measurement, anomaly scanner | 9 + 5 + 2 | nothing to bring: the general picture fits |
