# Missing quest item pictures

Checked 2026-12-18, MO2 profile `Claude Test` (`tools/quest-items/list_fetch.py "Claude Test"`; "done" = listed in the mod's
`qip_pictures.ltx`): fetch quests can request 334 sections, **none is missing**. The four corpse quest items (`rioc_*`) and
the kill-mutant pictures (`hunt_*`) are done too.

Other task types, checked 2026-12-31 in the winning task configs of the same profile (no wrong picture found):

| Type | Tasks | State |
|---|---|---|
| Fetch a weapon for Warfare | 2 | use `<task>_fetch`: covered |
| Several items (`tasks_multifetch`) | 2 | covered since 3.7.0: Freedom's shows the medkit, `army_south_mechan_mlr_task_4` the electronic parts (`prt_i_transistors`) |
| Delivery | 7 | covered since 3.7.0: the package the quest picked (`quest_package_1` to `_8`; 6, 7 and 8 share one) |
| Stash (`drx_sl_quest_item_1` to `_3`) | 21 | covered since 3.7.0 |
| Stash (New Tasks Addon: `nta_quest_documents`, `nta_quest_pda`) | 3 | the quest's own picture |
| Laboratory documents (`drx_*_documents`, `lx8_history*_documents`, `main_story_7_mon_con_documents`) | 10 | covered since 3.7.0: one shared picture, the last one its own |
| Fate (find a person), measurement, anomaly scanner | 9 + 5 + 2 | nothing to bring: the general picture fits |

`tools/quest-items/list_carry.py "Claude Test"` lists the delivery, stash and laboratory tasks with their item ("(none)" = no picture; 2026-12-31: none left).
The talk window message with the stash location shows the item since 3.7.0-test7. The "failed" message of a delivery task was right all along, also after
a load: the engine saves the picture with its task, and the message goes out before the quest clears its data (run 20261231-051130).
