# n45 servo-slam: report

`--servo-slam-n45`, off by default, drawing only. Servo's pad slam and his spin. 04:59 to 05:50 on 31 December 2026. No images used.

## How it is now against before
- **Slam:** before, two pads came down in the middle of a 2.7 m hit and the floor took no mark. **Now** the pads land further apart, his body goes after them, and
  the floor breaks under it: a dent under each pad, forked cracks out to where it hits, torn slabs, bolts and dust.
- **Spin:** before, his pads stood out at his sides as the blow bit, up to 3 m from the Rivet it hurt. **Now** he is already turning, and a pad is on Rivet as it bites.
- Hits with clear floor between Rivet and what is drawn, in ten fights: **3 of 7 before, by up to 1.14 m; 0 of 7 now.** Nothing is on the floor before a blow lands.

## Expected, and whether it held
- That the slam falls short: **yes**, as counted by shell-shadow, on the same tick of seed 5.
- That the spin is short by 0.39 m: **worse than that.** That number is the nearest his pads came in the next 8 ticks. In the picture the hit freezes it was 3.05 and 1.61 m.
- That longer pads would do for the spin: **no.** They were at his sides while Rivet stood in front. The turn had to begin before the bite.

## Earlier work found and used
n38: no zones, so the body tells it. shell-shadow: the first picture has to be nearly whole, because the hit holds it; its counter. n34 `BlastRing`: spikes over the
fighters hid them, so all of this lies under them. servo-duel: a blow travels in the last ticks of its wind-up; its poses are not touched.

## Landed, and taken back
- `servo_slam.gd` (the pose), `servo_break.gd` and `servo_bits.gd` (the slam's floor), `servo_furrow.gd` (the spin's), small hooks in the rig, the strike and the body view.
- The counter `project/dev/shell_shadow/` now also asks what lies on the floor (`floor_watch.gd`).
- **Taken back:** even plates round the slam's middle (on film a paved wheel, so a disc) and furrows all the way round under the spin (a closed circle).

## See it
`node tools/dev/run.mjs arena --windowed --boss=servo --rigs --bot=boss --bot-human --boss-brain=on --duel-kit=on --stance=on --seed=5 --n45=on --servo-slam-n45=on`

The slam hits at tick 1394, 23 seconds in; with `--seed=1` the spin hits at tick 1727. Films and pairs: `C:/Users/kazda/kiro/gtai-masters/n45/servo-slam/`.

## Measured
Human-like bot, 40 s a fight. "First picture" is the tick that hurts, "8 ticks" the nearest in the 8 ticks from it. The sizes are the draw code's own numbers, not counted pixels.

| | hits | first picture, off | on | 8 ticks, off | on |
|---|---|---|---|---|---|
| slam, `--n45=on`, seeds 1 to 10 | 5 | 3 outside, up to 1.15 m | 0 | 2, up to 1.14 m | 0 |
| spin, the same fights | 2 | 2, up to 3.05 m | 0 | 1, 0.39 m | 0 |
| slam, normal start, seeds 1 to 4 | 1 | 0 | 0 | 0 | 0 |
| spin, normal start, the same fights | 2 | 1, 2.22 m | 1, 0.30 m | 0 | 0 |

- **Few hits:** seven in ten fights. So a unit test also asks 24 directions at three distances, for the slam on three spots of the floor.
- **The 0.30 m** (seed 4, tick 1763) is a Rivet at 1.6 m, between trunk and pad. The arm swings over him there, and the counter does not count arms.
- **At the very edge** of the slam's reach up to 0.35 m can stay clear between two cracks (worked out from the draw code's numbers over 61 spots, before the pads and dents are counted).
- **Same fight:** state hashes (every 10 s) and lengths equal off and on, 10 of 10 with `--n45=on` and 4 of 4 in a normal start.
- **Frame time** was not measured.

## Checks
- **Lint:** all 25 checks pass (commit hook).
- **Unit:** 17 files on Servo, the shells, the flag registry and `test_crowd_readback`: 106 passed, 0 failed. The runner called that run "unverifiable" because I also named
  a file that does not exist. Five flag and replay files then ran on their own: 30 passed.
- **Scenarios:** `arena_pit` and `torque_duel` pass. None plays Servo. The full suites were not run, as told.

## Written outside my own folders
One row in `launch_flags.json`, one line in `docs/decisions.md`, one in `tools/debt/accepted.jsonl`, one changed line in `project/dev/servo_look/look_rig.gd` (servo-duel's
lab: where a pad hangs), the counter in `project/dev/shell_shadow/`.

## Found, not mine
- **The parked van is painted over Servo** while he fights behind it: seed 1, ticks 1700 to 1760, with `--n45=on`, off as well as on. Half of him cannot be seen in the blow that kills.
- **His led dash and lance** still hit beside his drawing: 4 of 10, up to 1.66 m, and 2 of 7, up to 1.37 m (`--n45=on`, seeds 1 to 10). The counter is rough there.

## What a player will not notice
The bolts, that the pads now come down on the floor instead of hanging over it, and that he sinks a little lower.

## For the owner
Turn `--servo-slam-n45` on? **I recommend yes**, together with `--servo-look-n45`: all films and the ten fights had both on.

## Still weak
- **The spin's dust** is a row of puffs of nearly one size, a little like beads. It is gone after a fifth of a second.
- The spin now goes round twice in the time of one turn. Nobody played it by hand or read it blind; it may look hasty.
- The new picture comes with the blow. How early a player sees that he stands too near is as it was: only the raised pads tell it.
- Filmed on asphalt only, and only in phase 1.
