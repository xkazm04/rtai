# n45 servo-duel: report

Switch `--servo-look-n45`, off by default. 22:37 to 23:57 on 30 December 2026. No images used.

## Now against before
1. **His blows travel.** Before, a pad was wound up in one picture and thrown, 6 to 7 m further on, in the next. Now it
   swings round him over the last eight ticks of the wind-up and arrives on the tick the blow can bite.
2. **His backhand is drawn where it hits.** Before, 22 of 37 backhand hits landed with no arm of his near Rivet. Now 1 of 45.
3. **He flies over what is in his way.** Before, a crate held him up in the air and he then crossed up to 3.8 m in one
   tick; the vault turned him 180 degrees in one picture. Now it is one flight, with the turn in it.

**What a player will notice:** the swing of every swipe, backhand and thrust, and the vault. **What he will hardly
notice:** the softer lean of the drone calls, and the dash, which now flies with both pads in front of him.

## What I expected, and whether it held
- From the brief: idle seconds and sliding feet. **It did not hold.** He stands still in reach for 0.2 s a minute, his
  planted feet do not slide, his middle is in a box for 0.4 % of the time. Nothing to mend there.
- That jumps were a matter of drawing only. **Half true:** the jump at a crate was the fight itself, so this switch changes
  the fight too. `sim` is `true` in the flag table.

## Earlier work found and used
n38 (tells that follow Rivet until the lock, the cream and violet rims), n39 bossart (tells struck in 12 ticks and held; the
throw-back at a parry is full on its own tick, on purpose), n37 (planted feet, the rotors). All kept. Nobody had
written down the missing swing or the jump at a crate.

## Measured
Before and after with the same seeds. "Jump": the whole of him more than 0.6 m in a tick, a pad more than its own width
(1.4 m) against the body, a turn of more than 25 degrees.

| | boss bot, seeds 1-5, 5 min | average bot, `--n45=on`, new seeds 11-15, 3.8 min | duelling bot, seeds 1-4, whole fights |
|---|---|---|---|
| jumps of the whole of him | 111 -> **18** | 100 -> **18** | 40 -> **6** |
| jumps of a pad | 135 -> **8** | 112 -> **7** | 181 -> 84 |
| turns in one tick | 91 -> **0** | 74 -> **5** | 124 -> 51 |
| hits with no arm near Rivet | 29 of 51 -> **7 of 60** | 12 of 54 -> 8 of 56 | 4 of 10 -> 2 of 11 |
| blows a minute | 31.0 -> 30.8 | 31.2 -> 30.7 | 29.7 -> 28.8 |
| health Rivet lost | 583 -> 655 | 582 -> 604 | 248 -> 302 |
| deaths | 3 -> 4 | 2 -> 3 | 1 -> 0 |

- With the boss bot the longest step of his whole body is now 0.68 m; most of the 18 are the vault's own speed (0.62 m a tick).
- What is left with the duelling bot is nearly all the throw-back at a parry and the fall when his stance breaks.
- Fight length, duelling bot, all won: 88, 52, 52, 46 s before; 54, 53, 53, 51 s after (the 88 s had a death in it).
- **Rivet lost 6 to 22 % more health in these three sets.** In a fourth, earlier one (average bot, seeds 1-3) it was
  8 % less. The fights part ways after the first crate, so this can be chance; I cannot rule out that he is a little harder.
- Drawing step alone (first commit): state hashes equal off and on, 9 of 9 fights.
- **Switch off:** state hashes each second and every drawn row equal to the untouched tree, seeds 1 to 3 on the final code
  (1 to 5 just before the last tidying).
- Phase 3 was counted only before the flight mend (pads 59 -> 6).

## Landed, and taken back
- `servo_swing.gd` (drawing), `servo_flight.gd` (fight); small hooks in the rig, strike, wings, hover, legs, kit and moves.
- A lab, `project/dev/servo_look/`, and `tools/bosses/servo_look.mjs`, which prints the table above.
- Taken back: nothing. Not built: a swing to the middle of the cone; that is the old end pose, which misses.

## See it
`node tools/dev/run.mjs arena --windowed --boss=servo --rigs --bot=boss --boss-brain=on --duel-kit=on --stance=on --seed=2 --servo-look-n45=on`
(vault over the crate at tick 471). The counts: `node tools/bosses/servo_look.mjs --bot=boss --seeds=1-5`.
Takes in `C:/Users/kazda/kiro/gtai-masters/n45/servo-duel/`: `duel_s2_off.mp4` / `duel_s2_on.mp4` (seed 2, same ticks, 6.5 s),
stills of tick 469, the backhand and the vault frame by frame.

## Checks
- **Lint:** all 23 pass (commit hook).
- **Unit:** the 53 files on Servo, bosses and the duel with `test_crowd_readback`: 317 passed, 0 failed. The runner called that
  run "unverifiable" because I also named a file that does not exist; the flag tests (8 files) then ran: 47 passed.
- **Scenarios:** `arena_pit`, `replay_60s`, `torque_duel` passed. None plays Servo. The full suites were not run.

## Written outside my folder
One row of `launch_flags.json`, one line of `docs/decisions.md`, two lines of `tools/debt/accepted.jsonl` (the lab; eight lines in
`servo_moves.gd`), `project/dev/servo_look/`, `tools/bosses/servo_look.mjs`, `test_servo_swing.gd`, `test_servo_flight.gd`. No file all bosses share.

## Found, not mine
- **A crate is painted over Servo while he flies above it**, white over his rack: seed 2, ticks 456 to 468, off as well as on.
- Dash and vault still hit now and then 1.6 m or more from his arms: the body's own ring is wider than the drawing. The
  sim's zones, so not touched.

## For the owner
Turn it on? I recommend yes, after one fight by hand to feel whether he has become harder.

## Still weak
- He was never played with a hand on the stick, and his blows were not shown to a blind reader; whether swipe, thrust and
  dash are told apart in the first half of the wind-up is as it was.
- Fewer first-look fights than the brief asked: five with each bot, one film, not ten and two.
- A tell he drops (Rivet runs out of reach) still ends in one picture, up to 2 m of pad, about once in three minutes.
- Landing on a crate he is still pushed out of it, up to 1.8 m; that is now a slide of some ticks, not a landing beside it.
- The frame cost was not measured.
