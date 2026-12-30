# n45 cop-low: report

## How it is now against before
- **Before:** the patrol cop held both arms at Rivet whether he walked, waited or shot; only a red dot of a few pixels told them apart. After a ground slam he could shoot while drawn lying on his face.
- **Now, with `--cop-low-n45=on`:** the pistol hangs at his leg. It comes up when a wind-up begins, stays up through the volley and 9 ticks after, and hangs again. A slam he survives doubles him up on his feet.
- **Without the red dot,** a fresh reader names who is about to shoot in 19 and 15 of 20 stills (two seeds); before it was 8 and 4. Off is the default and changes nothing.

## See it
`node tools/dev/run.mjs project/dev/squad_beat/beat_gauge.tscn --windowed --seed=1 --bot=average --run-n43=off --beat-crowd=patrol_cop+patrol_cop+patrol_cop --cop-low-n45=on`

Films and stills: `C:/Users/kazda/kiro/gtai-masters/n45/cop-low/` (`fight_off_on.mp4` first, then `slam_off_on.png`).

## The flat cop: the drawing was wrong, not the sim
`human_reactions.json` gives the survivors of Tonnage's slam the 2.2 s knock-down drawing. The sim never lays them down, so they walk on and shoot.
Where the sim does lay a man down (rockets, cars, rams) he does not shoot; that stays as it was. I did not lay the slam's survivors down in the sim: that would make the slam stronger.

## Measured
**Readers,** 20 stills each, a fresh one for every number, the same ticks off and on:

| | seed 1 off | seed 1 on | seed 2 off | seed 2 on |
|---|---|---|---|---|
| marks hidden | 8 | **19** | 4 | **15** |
| as the player sees it | 14 | 20 | 18 | 18 |

A guesser gets about 7. One reader a number is one reading; three points apart is the same.

**Shots out of a gun that was not up for three ticks** (headless, seeds 1 to 10, three cops a wave, switch on): 82 of 159 in my first version, **0 of 159** now. The gun is up 21 % of his time.

**Shots while drawn lying down** (seeds 1 to 10, 1500 ticks each):

| | off | on |
|---|---|---|
| normal gauntlet, first version | 0 of 405 | 0 of 405 |
| three cops a wave who take eight times as much | **4 of 163** | **0 of 163** |

The normal gauntlet shows no difference: in ten seeds only one cop was thrown flat and lived, and he did not shoot. All four shots off come from seed 1, so the proof rests on one fight.

**The fight itself does not move:** the state hash at the end is the same off and on, in ten of ten seeds, in both rows above. The final version was compared in the second row.

## What I expected, and whether it held
- Today's cop 8 to 10 of 20 with the marks hidden: 8 and 4. Seed 2 was worse than I thought.
- Gun low, 17 or more: held on seed 1 (19), **not on seed 2 (15)**. 15 is exactly the brief's bar, with nothing to spare.
- I had not expected my first version to be wrong. It read 18 and 18, but the gun dropped between two rounds of a volley and the second round left on the tick it came up. The readers are asked only about opening rounds and could not see it; the film showed it.

## What landed, what was taken back
- **Landed:** `CopGunLow`, six sheets (walk, run and rest with the gun low, at both pitches), the flat cop's stagger, 11 unit tests. Only the picture is swapped: size, boots and facing are the old ones.
- **For the tell reader:** `shoot --with=<flag=value>`, `sheet --marks=off`, and `flat_census`, which does both counts above.
- **Taken back:** the wind-up clock alone as the rule for the gun (see above).

## Earlier work found and used
`RangedTell` (when the next volley opens), `FoeGaitDrive.gun_down`, the tell reader of n45, the whole-figure cop of n35 to n37, StumbleView's place in the drawing order.

## Checks
- **Lint:** all 23 checks pass at the commit of the final version.
- **Unit:** the full suite on the first version: 8861 passed, 0 failed, 3 skipped; the run was still red, because the compile guard refused `flat_census.gd`. That is fixed and checked. On the final version: my own three files, 28 passed, 0 failed. The run of everything the fix reaches (`run_unit --changed=3296a7654`) got no engine from the machine's gate before the end: **not run**.
- **Scenarios:** 54 of 54 that the branch reaches on the first version; the one the fix reaches (`react_line`) again on the final one.

## Outside my own folders
- `project/features/combat/squad/cop_gun_low.gd` (new) and one line in `foe_cast_view.gd` to attach it
- one call in `project/features/combat/react/react_link.gd` for the flat cop
- `project/data/tables/launch_flags.json`: the row `cop_low_n45`, which did not exist yet
- `project/tests/unit/test_cop_gun_low.gd` (new), `test_tell_reader.gd`
- `docs/decisions.md`, `steam/ai-provenance/2026-12.jsonl`, `tools/debt/accepted.jsonl` (4 lines)

## Found, not mine
- The second round of a volley has no mark at all: the red dot shows only before the opening round.
- From behind, the old aiming drawing hides both arms and the pistol, and with them the red dot.

## For the owner
**Switch it on by default?** I recommend yes: the arm now says what only the dot said, and no number of the fight moves. Look at `fight_off_on.mp4` first.

## Still weak
- **Seen from behind** a raised gun looks almost like a lowered one. Two of seed 2's three missed wind-ups are this. It needs new aiming drawings.
- **He sometimes holds his aim without firing,** when a round is left or something blocks the line. Two of seed 2's five wrong answers are this. The alternative is a shot out of a lowered gun.
- One of the eight walking steps at the steep pitch, seen from behind at an angle, has the pistol on the wrong side.
- Cops in scripted scenes, led by no squad, keep the old aiming pose.
- Not measured: whether people play better against him. All numbers are stills and bots.

## Images
5 of 5 used; one of them was the retry of a refused job.
