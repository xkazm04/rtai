# n32 ground g05b: prologue pilot re-pinned once for items 2+3

Tree: `n32-ground` after `d2cb57332` (foes patch `9be868705`, item 2 `92b1fb1f6` / `0355ff679` / `9f4887524`).
Logs: `build/n32/g05b/` (scen1.log first run, scen2.log after the re-pin, unit.log, main_scen.log,
main_handover.log, legacy7.log, cont_head.log / cont_legacy.log, prologue-yard-pilots*.json).

## Legacy check (`--foe-moves=legacy`, one seed)

Tool: `res://dev/ground_n31/pilot_stall_probe.tscn` (the scenario's pilot loop; given a `--foe-moves`
pass-through in this commit, because the scenario re-parses its own flags), arched_line seed 7:
**11682 ticks, sha `485439e5e628d28a...`** = the item-2-only values. Legacy reproduces the pre-patch tree.

## Yard rounds (copied from `g05_rounds.md`, probe `res://dev/ground_n32/yard_rounds.gd`)

| seed | legacy <4 / 4-8.8 / >8.8 = total | HEAD <4 / 4-8.8 / >8.8 = total | HEAD/legacy | cleared tick legacy / HEAD | deaths L/H |
|---|---|---|---|---|---|
| 7 | 5 / 23 / 35 = 63 | **0** / 14 / 19 = 33 | 52 % | 5368 / 4655 | 0/0 |
| 3 | 4 / 10 / 22 = 36 | **0** / 6 / 14 = 20 | 56 % | 4281 / 3643 | 0/0 |
| 11 | 34 / 24 / 50 = 108 | **0** / 6 / 12 = 18 | 17 % | 7040 / 3716 | 1/0 |
| 21 | 6 / 12 / 24 = 42 | **0** / 11 / 26 = 37 | 88 % | 4636 / 5549 | 0/0 |
| 42 | 18 / 8 / 28 = 54 | **0** / 14 / 17 = 31 | 57 % | 5011 / 4321 | 0/0 |

Totals legacy 303, HEAD 139; rounds inside 4 m 67 -> 0.

## Deaths: scripted pilot, default dressing (arched_line), `result["deaths"]` of `scenario_prologue_pilot`

main = `71ef7a745` in a temp worktree (`--only=prologue_pilot`, passed on its own pins), HEAD = this commit.

| seed | main deaths / ticks / lowest hp | HEAD deaths / ticks / lowest hp |
|---|---|---|
| 7 | 0 / 11552 / 4 | 0 / 10442 / 36 |
| 3 | 0 / 10051 / 23 | 0 / 9040 / 1.3 |
| 11 | 2 / 13383 / 0 | 0 / 8320 / 44 |
| 21 | 1 / 12466 / 0 | 0 / 10952 / 76 |
| 42 | 0 / 10451 / 36 | 0 / 10358 / 36 |

Seeds with a death: main 2/5 (3 deaths; the n31 report said 3 of 5), HEAD 0/5. On torn_line / plain
(same runs, identical bytes) HEAD dies on seeds 11 / 21 / 42 (1 / 4 / 1) and every seed finishes
(the foes notes' "seed 42 did not finish" does not reproduce on this tree).

## Pins old -> new (`scenario_prologue_pilot.gd`, `test_prologue_pump_tell.gd`)

Old = item-2-only where item 2 measured it (arched_line, pump tick), else the n31-merge pin item 2 did not move.

| pin | old | new |
|---|---|---|
| ARCHED_LINE_TICKS 3/7/11/21/42 | 9313 / 11682 / 12062 / 12517 / 10800 (file still had n31's 10051 / 11552 / 13383 / 12466 / 10451) | 9040 / 10442 / 8320 / 10952 / 10358 |
| ARCHED_SEED_7 | `485439e5...` (file: `b4a113db...`) | `c48a1e5c...` |
| RAISED_LINE_TICKS 7/3/11/21/42 | 11717 / 11210 / 10031 / 9576 / 10029 | 10715 / 11247 / 9614 / 9476 / 8913 |
| LINE_FIRE_TICKS 7/3/11/21/42 | 11123 / 9956 / 10616 / 10168 / 10333 | 10715 / 11883 / 9997 / 9476 / 8913 |
| COVER_SEED_7 | `2285282b...` | `4f854452...` |
| LINE_FIRE_SEED_7 | `30fca0d8...` | `4f854452...` (raised_line and line_fire now run identically on seeds 7, 21, 42) |
| LEGACY (torn_line, plain) 7/3/11/21/42 | `34263b7a` / `4a9e9741` / `37516f5d` / `cc779316` / `f00023e7` | `e3ad272d` / `bd5bb759` / `83b5ce89` / `0961c82b` / `760c1734` |
| seed-7 first shotgun tick (pump tell) | 6371 | 5742 (`shotgun_tick_probe.tscn`) |

## Scenarios after the re-pin (`build/n32/g05b/scen2.log`)

`prologue_checkpoint ok`, `prologue_pilot ok`, `replay_60s ok`, **`prologue_handover FAIL`** ("Continue
missed the saved street beat"; passes on main). Unit `--select=test_prologue_panic_gait,
test_prologue_pump_tell,test_prologue_yard_clear_spot,test_prologue_spawns,test_foe_gait,
test_prologue_encounter,test_prologue_game`: 31 passed, 0 failed.

Checkpoint scenario: **unchanged**. The foes notes' "unexpected death at tick 5999" does not reproduce
here (the bot takes no natural death in wave one on seed 7 with the trimmed yard).

## prologue_handover: the bot leaks into sim state (NEED, outside the allowlist)

Probe `res://dev/ground_n32/continue_probe.tscn`: plays the menu prologue with autosave to the
street_call checkpoint, then replays the tape in a fresh chapter as `NewGamePath.accept` does, comparing
`SimLoop.state_hash()` and the squad minds' script variables per tick.

- HEAD seed 7: hidden state first differs at tick **2195**: every squad mind's `search_ceiling` is 3 live,
  2 in the replay; the hashed state first differs at tick **7509** (wave two, squad members 14 / 15 at
  (48.24, 23.82) live vs (48.30, 23.90) replayed); checkpoint tick 7947, so the restore is rejected.
- `--foe-moves=legacy`: no divergence up to its checkpoint (tick 8782).

Cause: `ArenaSquad._schedule` sets `search_ceiling = _map.searches + ROUTES_PER_TICK`, and
`GuardRouteMap.route()` bumps `searches` (and swaps its `_paths` / `_destination` cache). The pilot
(`project/dev/bots/prologue_bot.gd` `_waypoint` -> `map.route`, reached from `_strafe` and the Dale
approach) calls it on the arena's own map during play; the replay feeds the tape and never runs the
bot, so the squad's route budget differs and wave two moves differently. The FIGHT/TRAVEL yard puts the
bot on a path where that matters; legacy happens not to. A real player sends no route queries, so this is
a harness leak, not a game desync. Fix (not in this lane's allowlist): the bot routes on its own
`GuardRouteMap` (or a query that does not count/cache), in `project/dev/bots/prologue_bot.gd`.
The scenario was not weakened.

## g13: bot route leak fixed

`project/dev/bots/prologue_bot.gd` now routes (and runs every `clear_line` / sight test) on its own
`GuardRouteMap`, built lazily from the arena map's own inputs (`region().grow(-4)` = the same bounds,
`stage.walls.boxes`, `stage.cells`, `tuning.human.radius_m`) and rebuilt only when `arena.guard_map` is
replaced. The arena's map (`searches`, `sight_checks`, `_paths` / `_destination`) is no longer touched by
the bot; `_waypoint`'s logic is unchanged. No `features/**` change.

- Probe `res://dev/ground_n32/continue_probe.tscn` (`build/n32/g13/probe*.log`): seed 7 checkpoint tick
  7763, first divergent tick -1 (was 7947 / 7509); seed 3 checkpoint 8864, -1; seed 42 checkpoint 12737, -1.
- Scenarios (`build/n32/g13/scen1.log`, again after a first line trim in `build/n32/g13/scen2.log`; the final 196-line trim for the dev/bots line ratchet is semantics-preserving and re-checked in `build/n32/g13/scen3.log`): `prologue_checkpoint ok`, `prologue_handover ok`,
  `prologue_pilot ok`, `replay_60s ok`.
- Pins b2b297a42 -> g13: **unchanged**. Every arched_line / raised_line / line_fire tick, the seed-7
  digests, the torn_line / plain digests and the seed-7 pump tell (5742) measure identical with the fixed
  bot (`build/test-results/prologue-yard-pilots.json`), so no re-pin was needed: in the pilot scenario's
  own run the bot's queries never changed an outcome; only the Continue tape replay (no bot) differed.
- Unit `--select=test_prologue_panic_gait,test_prologue_pump_tell,test_prologue_yard_clear_spot,
  test_prologue_spawns,test_foe_gait,test_prologue_encounter,test_prologue_game`: 31 passed, 0 failed.
- Deaths HEAD (arched_line, seeds 7/3/11/21/42): 0/0/0/0/0 = **0/5** (ticks 10442/9040/8320/10952/10358,
  lowest hp 36/1.3/44/76/36); main stays 2/5 (g05b).
