# Game facts this mod relies on

Read in the source on 2026-12-27. V = `anomaly-1.5.3/scripts`, X = `xray-monolith-baseline/src/xrGame`, FE = Fatal Error 1.8 hotfix 2, MP = Milspec PDA `item_milpda.script`,
UDE = `dynamic_news_manager.script` of UDE, 425 = GAMMA's `dynamic_news_manager_patch_dmg.script`. Read a line again when its file changed.

## Tasks
- The "I finished" dialog accepts a task only at stage == `stage_complete` (default 254) | V `axr_task_manager.script:721`
- A task given in conversation stores the squad's id as giver | V `axr_task_manager.script:792-794`
- `check_task` runs every 0.5-1 s and computes the target before the stage changes | V `task_objects.script:190-247`
- Spy tasks: stage 2 = the spy follows, 3 = brought within 10 m of the giver | V `tasks_agent_rescue.script:346-398`
- `give_task` for a running task logs an error and still replaces it; the engine refuses the second one | V `task_manager.script:61-82`, X `GametaskManager.cpp:94-101`
- A task missing in Lua counts as completed for the engine; the message comes before the check | V `task_manager.script` `task_complete`, V `bind_stalker_ext.script:321-329`
- "Completed" is sent before `task_manager.task_callback`, "failed" inside it | V `bind_stalker_ext.script:321-330`
- The engine asks `task_complete` / `task_fail` for every running task each frame | X `GametaskManager.cpp:161-192`
- `inc_goodwill_by_tasker_id` pays only for an online giver stored as a person | V `xr_effects.script:1330-1348`
- `commander_id()` of an empty squad is 65535 | X `alife_online_offline_group.cpp:380-385`
- `change_map_location` puts the task's stored hint on the new marker | X `GameTask.cpp:72-128`
- The messages "completed", "failed", "updated" take their picture from the engine's task, which is saved with it; the Lua task's `icon` is not saved | V `news_manager.script:181`, X `GameTask.cpp:224`
- `save_state` runs before the engine writes tasks | X `alife_storage_manager.cpp` `save`
- The map's filter for secondary tasks knows two fixed spot names | X `ui/UITaskWnd.cpp:173-205`
- The game's task list sorts itself by priority each time it is built | X `ui/UISecondTaskWnd.cpp:67-68`, `ui/UIScrollView.cpp:149-152`

## PDA and windows
- `SetActiveSubdialog` doesn't move the tab control; a click on the tab it holds as active is ignored | X `ui/UIPdaWnd.cpp:308-321`, `ui/UITabControl.cpp` `SendMessage`
- `ResetTab` is open to Lua only in the newest engine | `xray-monolith/src/xrGame/ui/UITabControl_script.cpp:26`
- `SetPdaXml` builds the contents again in the same window; older children end up below (baseline) | X `ui/UIPdaWnd.cpp:161-172`
- Newer exes (xray-monolith "SetPdaXml changes", 2026-12-10): `SetPdaXml` deletes the map, ranking and logs windows and every auto-delete child (`delete_data`, `DetachAll`); a kept pointer crashes `DetachChild` | upstream `ui/UIPdaWnd.cpp` `SetPdaXml`, branch `all-in-one-vs2022-wpo`, read 2027-01-02; user crash report
- FE calls `SetPdaXml` only when the interface of the PDA model differs | FE `fe_utils.script:125-140`
- FE sets apps, layout and error screens on its PDA keys, slot changes and after loading | FE `fatal_error_mcm.script:589-684, 925-929`
- The engine sets its own window as active before it calls `pda.set_active_subdialog`; a returned window replaces it | X `ui/UIPdaWnd.cpp:323-343`
- Closing the PDA sends `ui_pda_hide`, then the map window becomes the active dialog | X `ui/UIPdaWnd.cpp:279-288`
- A load on the same level keeps the PDA window and restarts Lua (not with `-keep_lua`) | X `Level_network_messages.cpp:307-326`, `alife_simulator.cpp:28-34`
- On a load the actor's items are destroyed before the actor: the 3D PDA closes first. `HideShownDialogs` doesn't close the 2D one | X `xrServer_sls_clear.cpp:29-41`, `UIGameSP.cpp:40-49`
- `CUIScrollView:Clear()` scrolls to the top | X `ui/UIScrollView.cpp:115-120`
- `IsCursorOverWindow` ignores the clipping of a list | X `ui/UIWindow.cpp:245-268`
- Disabled children get no mouse actions, hidden but enabled ones do | X `ui/UIWindow.cpp:436-450`
- `on_key_press` / `on_key_release` are silent while a registered window is open | V `bind_stalker_ext.script:241-263`

## Messages and factions
- `give_talk_message2` shows nothing without an open conversation | X `script_game_object_inventory_owner.cpp:96-106`
- Opening a random supply package reports with `st_dis_text_11` | V `itms_manager.script:585`, `utils_item.script:926`
- UDE sends its queue without asking `channel_status`; welcome messages after joining go straight into the queue | UDE `:287-330`, `:3432-3532`
- 425 asks `GetCommunityDescription(npc, 6)` for every online stalker, at most every 5 s | 425 `:75`, `:255-284`
- MP updates the player's faction only in `on_option_change` | MP `:817-825`
- MP: access counts as held when progress >= required; it ends only with `access_resets` on (default off) | MP `:367-377`, `:499-527`
- MP counts `army_npc` as army and `greh_npc` as greh | MP `:241-245`

## Engine calls
- `level.iterate_nearest` goes from near to far | X `level_script.cpp:2331-2351`
- `game.translate_string(nil)` is a Lua error | `xray-monolith-baseline/src/3rd party/luabind/detail/policy.hpp:555-556`
- `ui_mcm.get` of an unregistered path writes an error line and returns nil | `mcm/gamedata/scripts/ui_mcm.script:704-714`
- `CUIPdaWnd::MouseMovement` uses `Actor()` without a check: a load with the PDA window open can crash | X `UIPdaWnd.cpp:234-236`, Quark 1.5.5 `UIPdaWnd.cpp:198-200` | 2026-12-27
