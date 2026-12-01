# RTAI n35, lane types2: report (2026-12-01)

Branch `n35-types2`, slot `gtai-wt/n23-street`, from int-n35 `0ba7cd3bc`, head `0b7c0ac08` (12 commits). Builder: Claude sub-agent (Opus),
04:04-06:22. The builder could not write this file (the harness blocks sub-agent report writes); the director saved its final message here,
condensed. Takes `C:\Users\kazda\kiro\gtai-masters\n35\types2\` (`frames.json`).

**Status:** Y1-Y4 landed, Y5 diagnosed. `--spark-body` and `--type-hint` default on after takes showed they read. Y1-Y3 are view only: staged
takes have the same hit and kill ticks and hp on and off. No digest moved. Full unit 5168 passed, 0 failed (1 flaky); targeted re-run 77/77; lint
20/20.

## What a player feels
- The spark lands on the robot: the chainsaw's bite star moved from Rivet's saw grip to the thug's near shoulder, 1.3x bigger; at 32 px/m it reads
  "that robot took it". On the shield robot in a close swing Rivet covers most of it, so the star sits on its leading edge.
- The wheel says what works: on every weapon row in front of a robot, two cream up-chevrons = effective, a small cream ring = normal, one vermilion
  down-chevron = poor. Walking from the gunner to the shield robot, the chainsaw flips up -> poor and the plasma sword ring -> up. Pips are small
  (13 px chevrons at 1080p) but the shapes read without the colour.
- No false block: a plasma hit through the shield robot's plate no longer plays its block flash.

## Items
- Y1 `SparkBody` (`features/combat/hit_feel/`), wired in `TypeSparks` and `FxView`: anchors on the robot's shown card (or a bare rig at 2.0 m),
  origin = foot, drawn height = card cell foot-to-top x scale x 0.85, spark 0.55 of that up, nudged 0.1 toward Rivet; size 1.3x (bite) / 1.9x (ping)
  the T3 size per 2 m of figure. Cause measured: the struck thug's sim point was 0.45 m from Rivet while its card drew 1.9 m further on. A first
  version (sim point + drawn height) put the spark on Rivet's head.
- Y2 `foe_armor.gd` skips the shield robot's block when the hit's type skips its plate (`_goes_through`); dead `MeleeLethal.damage_scale`
  removed; `gauntlet_take.gd` `_track_rivet` returns once the session is freed. `test_foe_armor_types`: plasma 2.5 hp, no block; pistol 0.12,
  blocks; types off plasma 0.2, blocks.
- Y3 `TypeHint` (`features/combat/damage/`), `TypeHintPip` (`features/hud/`), pips in `WheelReadoutView`. Target: nearest living robot with a
  resist row in a 55 deg aim cone to 14 m, or any robot within 2.5 m. Read = resist x the robot's front plate (plate = 1 when the type skips it):
  effective if it skips the plate or >= 1.5, poor if <= 0.5 (k alone called the pistol "normal" on the shield robot's front, where it times out).
  Pips on every wheel-readout row and the HUD weapon slot's corner. Read only, no strings.
- Y4 waves on the final tree, average bot, greedy, wheel, 20 paired seeds, waves to 10, `--damage-types` off vs on:

  | | gauntlet off | gauntlet on | survival off | survival on |
  |---|---:|---:|---:|---:|
  | waves 1-5 paired change (n) | | +0.57 HP, +0.06 s (84) | | 0.0 HP, +0.01 s (79) |
  | waves 6-10 cleared | 14 | 15 | 16 | 6 |
  | waves 6-10 paired change (n) | | +3.43 HP, +2.49 s (13) | | -5.4 HP, +4.8 s (6) |
  | deaths / alive at wave 10 | 19 / 1 | 18 / 2 | 19 / 1 | 20 / 0 |

  Survival with types on: the bot dies earlier in 4 seeds, later in 1. Switching arm (`--bot-switch=on`): gauntlet late waves -2.13 s and
  +7.62 HP per paired wave, 15 -> 13 late clears, one more death; survival identical but one seed. The bot carried 2+ weapons in only 3 of 20
  gauntlet and 1 of 20 survival seeds: little measured; `--bot-switch` stays off.
- Y5 the "7620 frames / 4.85 GB" stop is not a recording cap: the bot died in wave 5 under `--pick-view` and the gauntlet quit (before Y2 the
  exit also tripped the nil and failed the take). Filming late waves needs a seed that survives under `--pick-view` or a keep-alive dev flag.

## Takes
`still_sparks_32_before_left_after_right.png`, `still_wheel_pips_32_before_gunner_shield.png`, `hint_shield_switch_{before,after}_32.mp4`
(three scrolls in front of the shield robot; the third scroll was swallowed by the draw, so Rivet met it holding the chainsaw the pip marked
poor: one swing took 1.02 of 10 hp), `staged_saw_plasma_robots_{before,after}_32.mp4`, `still_saw_thug_64_before_left_after_right.png`. Take
tools `evidence/n35/types2/take.mjs` (hit feel on; `owner_takes.mjs` passes `--feel=off`) and `hint_take.gd`. No sentry ping take (the staged
robot row has no sentry; unit tested).

## Tests, lint, mutation
New `test_spark_body` (11), `test_type_hint` (8), `test_foe_armor_types` (3). Mutation `spark_body.gd` 11/20 -> 19/20, `type_hint.gd` 12/20 ->
18/20, `foe_armor.gd` lines 27-44 10/12 (survivors on older lines).

## Flags, decisions
`--spark-body` (on), `--type-hint` (on) in `launch_args.gd` and the gauntlet list; the survival entry accepts `--damage-types`, `--bot-switch`.
Debt accepted three times (flag lists). DECISION lines Y1-Y3; MEASURE lines Y4, the switching arm, Y5.

## Calls for the owner
1. With types on and a bot that never switches, survival's late waves get much harder (late clears 16 -> 6 of 20 seeds); the street barely moves
   (14 -> 15, +3.4 HP, +2.5 s per late wave). The advantage you want, or should light guns lose less against armoured fronts in the yard?
2. The gauntlet has no HUD weapon slot, so its pips show only about 1 s after a wheel scroll. Show the weapon slot (with its pip) all the time?

## Next steps
A gauntlet weapon-slot view; a seed or keep-alive flag that survives under `--pick-view`; a staged sentry for the ping take; a bot profile that
carries two weapons, to measure switching.
