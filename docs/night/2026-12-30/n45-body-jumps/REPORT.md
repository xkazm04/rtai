# n45 body-jumps: report

Worked 21:22 to 22:14 on 30 December 2026. Switch `--body-jumps-n45`, off by default. It changes the drawing only.

## Now against before
1. Before, nearly everyone who fell hopped: on his knees in one picture, flat out up to 1.9 m further on in the next.
   With the switch he goes over from where he knelt: most of the way in ten pictures, all of it in about 23.
2. Before, many of the dead hopped once more, 0.56 or 0.72 m, six to nine seconds after death. With the switch they lie still.
3. Over 30 runs (15 chases, 15 fights) with 274 bodies: 563 jumps and slides without the switch, 63 with it.

**What a player will notice:** the second hop of a lying body, and the big one (knees to flat) when a man falls alone and
near. **What he will hardly notice:** the small steps between the first drawings, and falls in a crowd or behind smoke.
At normal zoom and speed the gain is modest; the count sounds bigger than it looks.

## What I expected, and whether it held
- *Expected from the brief: blasts and cars shove bodies about.* It did not hold. In nearly all jumps the sim's body stands
  still; the five drawings of a fall do not lie over each other. Anyone who falls does it, shot, struck or blown up.
- *Expected: a body in a wall that leaps out of it is a second cause.* I built a mend and took it back, see below.

## Causes, counted without the switch

| Cause | Chases (15) | Fights (15) | With the switch |
|---|---|---|---|
| from one drawing of the fall to the next, or to the lying one | 422 | 28 | 0 |
| the lying body changes hands (`StreetDeadRest`) and gets the blow's slide a second time | 49 | 0 | 0 |
| standing drawing to hit drawing, on the tick of the blow | 51 | 0 | 51 |
| a machine's own fall drawings | 0 | 3 | 3 |
| the sim, slips, getting up, slow slides | 4 | 6 | 9 (one of the four is gone) |

## Landed
- `project/features/bodies/body_path.gd`: what a new drawing moves the body by is paid out over the next ticks. A body whose
  sprites change hands stays where it was seen. The game still poses, sorts and measures every card at its own place.
- `project/features/bodies/fall_middles.gd` with `project/data/tables/fall_middles.json`: where the body lies in each drawing of
  166 sheets, made by `tools/art/fall_middles.py`. **New fall drawings need that script run again.**
- The lab `project/dev/body_jumps/` (goes on 2027-01-31).

## Taken back
A step out of walls in `BodySettle` and `GauntletStreet`. The turret it was written for leaps 4.48 m with it as without it, and
it moved the sim in two of 15 fights (seeds 9 and 15). Both files are as they were.

## See it
`node tools/dev/run.mjs project/dev/body_jumps/body_jumps.tscn --windowed -- --jumps-take=chase --jumps-seeds=1 --jumps-seconds=22 --body-jumps-n45=on`
(`=off` for the before). Films, strips and `frames.json`: `C:/Users/kazda/kiro/gtai-masters/n45/body-jumps/`; start with `chase_strip.jpg`.

## Measured
Limits: a drawn middle that moves over 0.4 m in a tick, or over 0.8 m in all without a reason. 30 s a run.

| | Bodies | Off | On |
|---|---|---|---|
| chases on foot, seeds 1 to 9 and 12 | 110 | 305 | 28 |
| chases, new seeds 13 to 17 | 71 | 221 | 26 |
| rocket fights from wave 8, seeds 1 to 10 | 55 | 12 | 3 |
| rocket fights, new seeds 11 to 15 | 38 | 25 | 6 |
| chases 1 and 3 with `--n45=on` | 31 | 93 | 8 |

- The sim's hashes are equal off and on in all 15 chases, in both `--n45=on` chases and in the fights. Fights 3, 6, 9, 11 and 15 were run again on
  the final code; the other fights' "on" numbers come from earlier forms with the same hashes.
- The 51 that are left in chases are 0.4 to 1.03 m, one is 1.96 m (seed 13, tick 1036). Part of it is the gun arm, which counts as body.
- Cost of the pass itself, timed with a counter since removed (chase seed 1, 22 s, no window, busy machine): 0.04 ms a frame on average,
  99 of 100 frames under 0.2 ms, one frame of 1.9 ms, probably the table being read. Whole frame times were not measured.
- **Not done:** fights with driven cars; "blasts" here are rockets, not grenades.

## Checks
- Lint: all 23 checks pass (one inherited debt line, `project/dev/chase_clean`, is not mine).
- Unit: ten files, 74 passed; the three nearest, `test_crowd_readback` among them, again on the final code, 23 passed.
- Scenarios: `bodies_crowd`, `city_chase`, `corpse_horde`, `quest_collect_call` pass, switch off. The other quest scenarios were not run; the
  only line that reaches a quest does nothing with the switch off.

## Written outside my folders
One line each in `project/features/arena/arena_rigs.gd` (and a comment shortened) and `project/boot/city_characters.gd`; the table and its schema;
the flag row, which did not exist; a line in `docs/decisions.md`; three in `tools/debt/accepted.jsonl`.

## Found, not mine
1. **A dead officer stands up again.** Fight seed 14 (`--jumps-seeds=14 --jumps-wave=8`), killed by a rocket at tick 664. At 767 he kneels, at 775 he is half up,
   at 793 he stands for four ticks, then lies down. This is worse than anything I mended, and my switch does not help. Likely cause, read and not
   proven: `project/features/combat/react/react_link.gd:195` counts a dead man's state as "none", which lets a held knockdown run on into getting up.
   Needed: a dead man's knockdown stays down. Picture: `dead_man_stands_off.jpg`. This is also where a dead riot officer slides 2 m.
2. The second hop's cause: `project/features/characters/street_dead_rest.gd:47` adds the slide to a rig that was not put back on its point that tick.
   My switch covers it; the mend belongs there.
3. A shot-down `sentry_turret` leaps 4.48 m in the sim: fight seed 3, tick 1495; 0.57 m at seed 10, tick 1596. Cause not found.
4. Most kills in street fights are drawn by the kill's own copy (`project/features/combat/kills/`). My count does not see those and the switch does not touch them.
   They may have the same hop.

## Not found again
The brief's three cases themselves: the thug of hunt seed 921 was not replayed (no command known), the riot officer at seed 12, tick 1752 did not show
in my chase, and no officer was carried under a cruiser in 15 chases on foot.

## For the owner
Turn `--body-jumps-n45` on? **I recommend yes**: it draws only, costs next to nothing, and no cause rose in the count. Look at
`chase_strip.jpg` first: that is the taste question, a short glide instead of a hop.

## Still weak
- In the glide the body hangs a little above its shadow for some pictures, and its blood is there before it.
- It is still five drawings. A drawing between knees and flat would do more than any glide.
- Machines' falls (0.45 to 0.89 m) are not in the table.
