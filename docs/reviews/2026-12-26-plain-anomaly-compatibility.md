# PDA Expanded 3.0.0 on plain Anomaly (modded exes)

2026-12-26. Code reading only (work tree at 3.0.0), against `reference/anomaly-1.5.3` and `gamma-main`; not run on plain Anomaly.
No code changed. Paths are below `src/`.

**Result: partly compatible.** Better Taskboard and PDA Screen Shader need GAMMA content, and the installer recommends both.
`README_EN.txt` line 2 says "For S.T.A.L.K.E.R. Anomaly / G.A.M.M.A.".

## Problems

1. **Better Taskboard (20): `blacklist_helper` used without a check.** Verified in code; the Lua error (likely a crash) is an inference.
   - `selected_blacklist` in `z_taskboard_bounty_variants.script:84` and `z_taskboard_fast_stash.script:25`; also
     `z_taskboard_bounty_variants.script:464,468`.
   - The script comes from `463- Tasks QoL Pack - Serious` (GAMMA). Both patches install on `on_game_load` and replace
     `xr_effects.setup_bounty_task` / `drx_sl_create_quest_stash`, so setting up a bounty or stash task reaches them.
   - `z_taskboard_fate_fix.script:22` and `pda_taskboard.script:342,501` do check.
2. **Better Taskboard (20): no Taskboard tab.** Verified: plain `pda_16.xml` has no `eptTaskboard` button. GAMMA's comes from
   `293- PDA Taskboard - iTheon`; ours is left out on purpose, it would replace Fatal Error's (`docs/notes.md`, part 20).
   Whether the taskboard key opens it without the button: unknown.
3. **PDA Screen Shader (61)** needs Screen Space Shaders 23 or newer; without them the game may not start (installer text).

Icon frames (04) and Kill target crosshair (06) need 20, so they go with it.

## No use on plain Anomaly

- NPC portraits fix (08): only for Dux's Innemurable Characters Kit.
- Fatal Error parts (80-99, 101) and Living Devices patch (100): only for those mods. Fatal Error parts without it break the game.

## Should work

No unguarded call to a GAMMA-only script found in Better Tasklist, Better Contacts, Statistic, Relations, Notes, Sounds,
Waypoints, Map Zoom, Labels, Icons and HD Map. Two differences:
- RF receiver app: no launcher to open it from.
- Mutant tracking database: never in trader stock (`trader_autoinject` is GAMMA's; checked in `pdax_mutant_forecast.script:106`).

## Options (Expand has not chosen)

- **Recommended:** nil checks for `blacklist_helper`, plus a Taskboard tab added by DXML only when the button is missing. Shader stays GAMMA-only.
- Only the nil checks.
- Only document in the readmes and installer which parts need GAMMA.

After a fix: test on plain Anomaly with modded exes, taking a bounty task and a stash task.
