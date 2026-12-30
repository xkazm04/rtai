# n45 first-poses, second round: the street is as it was; Torque and the chase keep their gain

**The question "is the street 2 to 6 ms slower?" is not answered.** I have no valid measurement of it, so the street's part is taken out, as the order allowed.

## What is in now
- **Torque and the police chase** ask for their sheets ahead, as measured in the first round (below).
- **The gauntlet's street loads exactly as on `int-n45`.** `arena_robot_rigs.gd`, `rivet_strip_warm.gd` and `warm_arts.gd` are that branch's files again, and nothing in the gauntlet asks `SheetsAhead` for anything.
- So these go back to before: the first robot rig (scripts about 15 ms), and Rivet's blow, guard and grab sheets, which are loaded on first use.
- The temporary switch is out.

## Why there is no answer: my mistake, then no slot
- I built the switch (`GTAI_FP_OFF`) and timed twelve street runs with it. **All twelve are void.** The switch put a warning, which counts as an error, into `warm_arts.gd`; it and scripts that need it, `launch_args.gd` among them,
  did not compile, and the runs carried 2888 script errors each. The unit run beside them was red and I started the timing without waiting for it.
- With the switch mended, both blocks of A B B A waited for the capture slot until the time was up. No engine started.
- The void runs say one thing about the machine only: at 52 to 68 % load the middle frame was 11.8 to 14.9 ms in either arm, and 20.6 in a run at 100 %. They say nothing about the change.

## Checks of this round
- **Unit:** 38 passed, 0 failed, in the five files next to the change. Not the whole reach.
- **Scenarios, `--parts=3`: not run.** No time was left.
- **Torque and the chase were not timed again in this exact form.** Their lists are unchanged; around them the robots' and the claw's lists are gone and `int-n45` is merged in.

## To settle it later
Put the three street files of `823728979` back and run A B B A twice on street seed 7. It needs about eight minutes of the slot.

---

# First round (14:49 to 16:08; what it says about the street, the robot rig and the claw sheets is taken back above)

## n45 first-poses: no jolt when somebody strikes a pose for the first time

## How it is now against before
- **Torque's first steps:** the two frames at ticks 64 and 76 took 42 to 48 ms each; now 5 to 12.
- **Police chase:** the first SWAT officer's frame (tick 1642) took 27 to 35 ms; now 9 to 11.
- **Street:** no sheet is read from disk in the middle of the fight any more. The first robot rig costs the scripts 5 to 9 ms instead of 15; **its whole frame is still 20 to 31 ms.**

## What was expected, and whether it held
- Expected: one cause, a sheet read in the frame it is first drawn. **Held.** The engine's own list of loads names each one; tick 76 is `torque_acts.png`, which `n45-first-hitch` had only guessed.
- Expected: Rivet's first blow at 37 to 57 ms. **I could not reproduce it:** here `rivet_blows.png` took about 2 ms, as in `n45-frame-cost`. I suspect the 37 ms came from a cold disk. It is now asked for at the start.

## What landed (`823728979`)
- `features/characters/sheets_ahead.gd` (new): the one place. A worker asks for a list of sheets, 1 ms a frame collects them, the scene holds them and lets go when it ends.
- `features/characters/scene_sheets.gd` (new): the lists. A street with a crowd: walk and run of patrol, riot and SWAT, their blows where a sheet is drawn for them, and the heads. An arena: the robot rig's parts.
  They are worked out by the calls the poses use, so a swapped sheet is swapped here too.
- Torque asks for his own sheets (`TorqueActs.sheets`); his separate `TorqueTells.warm` is gone.
- Rivet's strike, guard, beat, blows and grab sheets are asked for with his other strips, painted or shipped, whichever is drawn, never both.

**Taken back:** nothing.

## Measured
Whole frames in ms, windowed, 1080p, three pairs in turn on one tree (before = the seven changed files of `ee34ebecc`):

| what | tick | before | now |
|---|---|---|---|
| Torque seed 1: his walk | 64 | 43, 42, 48 | 6, 5, 12 |
| Torque: his acts | 76 | 44, 46, 44 | 10, 7, 12 |
| Torque: his hit sheet | 29 | 26, 19, 24 | 18, 15, 21 |
| Chase seed 2: first SWAT officer | 1642 | 33, 27, 35 | 9, 11, 9 |
| Street seed 7: first robot rig | 1339 | 32, 29, 33 | 31, 25, 20 |
| the same, scripts only | 1339 | 15, 16, 15 | 9, 6, 5 |

The rest of tick 1339 is mostly the sim's own step (10 of 18 ms in the one run I took apart). `foe_ordnance_view` and the first damage numbers did not reach 4.5 ms in a run timed node by node; I changed nothing there.

**The start is not later, as far as I can tell.** What is added to the load: 3.1 to 4.1 ms in Torque's view, 0.6 to 0.8 for the robots, 1.6 in the city (three runs, throwaway log lines).
Torque's attack sheet, 15 to 18 ms in his first frames, is no longer read there. Engine start to first frame swings by over 1 s from run to run and shows nothing either way.

**Memory held for the scene:** city 19 MB (9 once SWAT has come), Torque 29 MB until tick 64 and then 2 less than before, street 4 to 6 MB.

**One thing to know: the street pairs ran slower with mine.** Middle frame, ticks 280 to 840, before / now:
15.7 / 21.3, 15.7 / 20.9, 14.1 / 15.8, then four shorter pairs 15.6 / 15.1, 12.3 / 14.2, 11.9 / 10.2, 13.1 / 15.8. The very first pair, over ticks 280 to 1330, went the other way, 11.8 / 8.2. In the last four the run that
went first was the faster one each time. Draw calls are equal, every phase grew alike, and the loader is switched off by then. Chase and Torque show no such thing. I take it for the machine's load, **but it is not proven.**

## Same fight, same picture
- **State hashes, once a second:** equal in Torque seeds 2 and 7, King seed 1 (26, 21 and 21 of them) and chase seed 2, three pairs.
- **Stills at the same ticks:** 28 of 28 equal in those three boss fights, 42 of 42 on the street (seed 7, wave 1). The chase was not compared by picture: `n45-city-cost` found it not steady against itself.

## Earlier work found and used
`n45-first-hitch` (`PropAhead`: ask on a worker, collect a little a frame), `n45-city-cost`, `n45-frame-cost`, n12's `RivetStripWarm`, d40's `WarmArts` and `RobotRigSpares`, `tools/bosses/bar.mjs`, `tools/perf/street_ab.mjs`.

## See it
`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed --fixed-fps=60 --rigs --boss=torque --boss-brain=on --duel-kit=on --stance=on --bot=boss --seed=1 --frames=C:/tmp/t.json --frames-ticks=280`

## Checks
- **Unit,** `--changed=int-n45` (it chose the whole suite): 9000 passed, 0 failed, 3 skipped.
- **Lint:** all 23 pass.
- **Scenarios: `--changed=int-n45` did not finish.** I cut it off after about 7 minutes and have no result from it. Ten chosen by hand passed: arena_pit, arena_squad, bodies_cop,
  enemy_waves, rivet_claw, city_chase, city_scare, corpse_horde, rig_stress, rivet_city_melee. They run without a window, where the loader asks for nothing.

## Written outside my own folders
`features/combat/kills/warm_arts.gd` (one line: it warmed the shipped sheet beside the drawn one), `features/bosses/torque/torque_tells.gd` (its own warm removed), the two new files in
`features/characters/`, `tests/unit/test_sheets_ahead.gd`, `docs/decisions.md`, one line in `tools/debt/accepted.jsonl` (`character_rigs.gd`, 231 to 232 lines).

## Found, not mine
- **Street, tick 1416, wave 2 arrives:** 67 and 108 ms in two runs, more than half of it outside scripts and drawing, where the sim's step runs. The worst frame left on the street.
- **Chase seed 2, tick 1741:** one frame of 747 ms before and 970 ms now, both in the third pair, in none of the other six runs. Cause not looked for.
- **Servo, ticks 45 and 46:** 29 and 39 ms in one run, no sheet loaded there; mostly drawing.
- `rivet_run8_eq_pistol_body.png` and `rivet_walk_eq_pistol_body.png` at the boss pitch are still read on the spot, about 2 ms each here. Not mended.

## For the owner
Nothing to decide.

## Still weak
- One seed a scene for the times, on a shared machine. A cold disk, where this should pay most, was not tested.
- The street's slower runs, above. A few pairs on a quiet machine would settle it.
