# n44 slide: report

**Now against main.** Main: he turns into a striped ball that spins on the spot, the same ball whichever way he goes. With
`--slide-n44` he drops, skids feet first on one hip under the blow, claw hand trailing sparks and boot pushing dust,
and rises into his run. Four drawn poses, eight ways, street and boss pitch; the held weapon is gone while he slides
and back on the first step. The dodge itself is main's to the tick: same way, same safe ticks, same fights.

**Verdict: yes, it is good enough to replace today's roll.** It is plainest sideways, on the diagonals and at the boss
pitch, and best under a boss's arm. Straight away from the camera on the street it is only fair: his helmet hides
the leg.

**Prediction** (journal, before the drawings): the gain is largest sideways and on the diagonals and smallest straight
away; a reader told nothing says "he slides"; the risk is a held pose that glides like a cut-out. All three held: the
reader did say slide, and did call it "a sticker being dragged" until he rocked and the road answered.

## What landed

- `7d151f84b` design note, two animatics, the dodge act on the course
- `13d123f62`, `55422dc96`, `74aac2db0` merges of n44-roll (the shared dodge player); with the third the collar behind him is a tight rigid band at the boss pitch
- `b85b46108` the slide: four drawn poses, eight ways, both views
- `6c74f04d9` he unfolds into his stride without a hop; the dust is a cloud
- `413e7df4b` he rocks and stretches through the slide, his shadow stays, the dust thins out
- `fe698db6e` his dodge sheet is loaded before the first dodge
- `9f28fb5f8` straight away he leaves the slide mid stride
- `cb9492e58` the slide covers the ground as today's roll does; its poses are timed to that
- `720db9288` the brake leads into the rise, and his long shadow shortens while he is down
- `2f9655527`, `4a910ef63` merges of n44-roll (its speed list is gone too) and of int-n44 (seen, impact, stand)

**Rival that lost:** a standing skid on both boots (animatic B). From above it is a man leaning back; it passes
under nothing.
**Reverted or replaced:** a softer speed curve of my own (below); the first boss-pitch drawings (their collar was a rope, my prompt's fault); the run's collar
laid over them in the packer (it tore); a rise that handed over to the run too early (he hung in the air); my own
hook in `rivet_walk.gd` (lane roll's `exit_cols` does it).
Drawings: 8 of 8 calls.

## See it

`node tools/dev/run.mjs res://dev/rivet_motion/halves_course.tscn --windowed --act=roll --view=tilt70 --from=3,-1 --slide-n44=on`
(`--view=tilt` for the boss pitch)

Takes: `C:\Users\kazda\kiro\gtai-masters\n44\slide\` (`frames.json`; `street_on.mp4` against `street_off.mp4`, and
`torque_on.mp4` against `torque_off.mp4`, the same fight tick for tick, at 3.5 s and 9.6 s).

## Measured

**A softer speed curve, tried and dropped.** For a few hours the slide ran down from 13.7 to 3.7 m/s instead of main's 17.1 to 0.4.
When the safe ticks end (tick 14) it had covered 81 % of the 3.2 m, main 90 %, so he stood 0.3 m nearer to the blow.

| Prologue pilot, shipped yard, seeds 100 to 139 | main | softer curve (dropped) | the slide as committed |
|---|---|---|---|
| deaths | 3 | 6 | 3 |
| runs with a death | 2 | 4 | 2 |
| runs that never end | 0 | 0 | 0 |
| runs identical to main, byte for byte | | 0 of 40 | 40 of 40 |

Three more deaths in 40 runs prove little, but the looks did not need the curve: main's ease-out is an even braking, which is
what a skid does. The softer curve showed nothing in the fights (gauntlet, seeds 1 to 20: hits taken 688 to 675, deaths 0 and 0;
King, 40 fights: hits 1248 to 1252, deaths 164 to 162). As committed, all 20
gauntlet fights are identical to main, state hash and all. (Pilots and gauntlet ran on `cb9492e58`; later commits change drawing only,
plus the merges.)

| The drawing | |
|---|---|
| Helmet width, slide over run, eight facings, street | 0.94 to 1.09 |
| the same, boss pitch | 0.95 to 1.06 |
| Metal, helmet median, against lane stand's level, street / boss pitch | within 3 % / 4 % |
| Blind reader 1, three street directions: "slides" | 3 of 3 (sure sideways, fairly sure toward and away) |
| Blind reader 2, three directions, street and boss pitch: "slides" | 6 of 6 (sure 2, fairly sure 3, street away "fairly to guess") |

One street facing (left) gave 0.83 for the helmet; the circle fits that run drawing badly and side by side they match,
so it is not in the range.
The second reader saw the slide as committed but for two answers to him: the brake tips into the rise, and the long shadow
at the boss pitch halves while he lies.

## Shared edits (nothing with the flag off)

- `project/features/characters/rivet_dodge.gd`: one line in `placed()`, and `drawn()` split out of `begin()`
- `project/features/characters/rivet_dodge_move.gd`: `starts()`, `hold()`
- `project/features/characters/rivet_strip_warm.gd`: the dodge's sheet is loaded with his others (for the roll too)
- `project/features/player/rivet_beats_view.gd`: attaches the marks
- `project/data/tables/rivet_dodge.json`: the slide's row, first
- `project/data/tables/launch_flags.json`: my row's note, and `sim` false, because the flag now only draws
- `project/dev/prologue_yard/yard_pilot_rows.gd`: lane roll's `--with`, copied unchanged
- `project/dev/rivet_motion/halves_course.gd`, `halves_run.gd`: `--from`; both lanes' dodge act
- `tools/debt/accepted.jsonl`: `rivet_slide_marks.gd` 251 lines, `dev_loc` of the course and the pilot rows. The line for
  `rivet_walk.gd` is no longer needed: that file is as on main.

This branch contains n44-roll up to `2657970a4` and int-n44 up to `d6ec716f1` (seen, impact, stand). Conflicts settled here:
`halves_course.gd` (both `--flag` and stand's `--lane` work) and `rivet_strip_warm.gd` (stand's sheets and the dodge's sheet
are both loaded early). Both dodge lanes dropped their speed curves, so `player_motion.gd` and `rivet_motion.json` are as
on main. The slide is drawn when both flags are on.

**Gates, on `4a910ef63` (flag off):** `run_scenarios --changed=int-n44` 57 passed, no digest moved; `run_unit --changed=int-n44` 8656
passed, 0 failed, 3 skipped; full lint all 23 checks pass. The unit run on `2f9655527`, before the last merge, had one flaky test
(`test_a_flat_view_fetches_no_strip`, a null texture from the headless renderer; it passed on the rerun and today's last run).
**Flag on by default (default `on`, kind `arm`, set back after), on `2f9655527`:** 41 of 41 scenarios passed, pilots included. With
the dropped speed curve the same pass had failed three: moves_fuzz (no vault met), prologue_pilot (its pins moved) and
prologue_handover (seed 7 ran out of time).
Debt rises signed by this lane: `rivet_slide_marks.gd` (251 lines, over the soft cap of 200), `rivet_motion` (2946 to 3397 dev
lines, three lanes' course options together) and `prologue_yard` (819 to 821, lane roll's `--with`). An earlier line for
`rivet_walk.gd` is moot: that file is main's again.
int-n44 has moved on since (solid, turns); a trial merge of it has no conflict, but nothing was run on it.

## Calls for the owner

1. **The dodge: the slide or lane roll's new roll?** They share one player and are one switch apart. Recommendation: the
   slide if you want to see him go *under* a blow, which today's roll never showed. I have not judged roll's last version, so
   put the two takes side by side.

## Still weak

- Straight away from the camera on the street: the leading leg is a stub behind his shoulder. Straight toward us the rise is a
  head on one leg. Two more drawings.
- It is four drawings. The slide pose is held 11 ticks (0.18 s); it rocks, stretches and rattles, but the step from
  braking to rising can still be seen as a jump.
- The collar is a stiff ring from the side and from behind. Toward us at the boss pitch a fresh eye still took it for folded
  cloth, in the slide's braking pose and in main's run alike.
- Metal: on main's run sheets the slide looks browner than his run at the boss pitch. With `--stand-n44=on` (filmed together)
  slide and run match in seven of the eight rows looked at; straight away at the boss pitch the run is still greyer.
