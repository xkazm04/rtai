# n45 kronk-sweep: report

`--kronk-sweep-n45`, off by default, drawing only. Branch `n45-kronk-sweep`, cut from `int-n45` at 193703563.

## How it is now against before
- **Before**, the sweep's wind-up laid the magnet on the ground, the same picture as after a blow, and the back claw stayed at his knee until it struck.
- **Now** a blow to come is lit and lifted: before the sweep his trunk leans away from Rivet and holds the magnet out behind him, before the back claw
  he cocks the arm, elbow out and hand up. A blow that was is dark and down: he sinks, hauls the magnet to his feet and it tips over.
- Beside a Kronk of soot (`--kronk-seen-n45`) the cultists are dirty cloth and iron with a pale steel hook, and Kronk is drawn half see-through over one
  who strikes behind him.

## Measured
Fresh `Explore` readers, 20 stills each (10 wind-ups, 10 not), the picture and the question only. Right answers of 20, one number per reader:

| | off | on |
|---|---|---|
| phase 1, seed 1 | 12, 12 | **20, 20** |
| phase 1, seed 2 | 16, 17 | **20, 20** |
| phase 2, seed 1 | 16, 8 | **19, 19** |
| phase 2, seed 2 | 11, 10 | **19, 15** |

- The brief's stop (phase 1 at 15 of 20 on both seeds, phase 2 not fallen) is reached. Seed 1 was shot on the final code; the seed 2 stills are one commit
  older, from before the claw was cocked, and hold no back claw, so nothing in them changed.
- The first off number of phase 2, seed 1 is the one lane `n45-tell-reader` measured this morning; all others are mine.
- **A reader is a noisy instrument:** the same off sheet of phase 2, seed 1 got 16 from one and 8 from another. So every sheet had two.
- Same fight, off and on (seed 1, 20 s, `tools/doctor/doctor.mjs compare`): the sim's state hash is equal every second, and no new finding.
- Cultist's robe: colour strength 15.7 to 1.7, colour distance to Rivet's coat 33.5 to 42.2, hook lightness 26 to 34 (computed on the sheet).

## What I expected, and whether it held
- That winding the magnet up behind his back would do: **no.** Round 1 got 11 of 20 (off: 12). When he faces up or left, "behind him" is in front of his own
  body on the screen, and high in the picture the top edge cuts it off. Now it stands beside him, on the side away from Rivet.
- That a magnet lying where the swing ended reads as over: **no**, it was read as a backswing three times.
- That a claw held high is enough: **not when the arm is straight.** The three misses left in phase 1 were all "the swing is already out". So it is cocked.

## Earlier work found and used
- `n45-tell-reader`: the tool, the stills, and "a magnet on the ground reads as over", which became the rule for everything that is over.
- n39 `bossart`: the trunk drawings per blow (`wind`, `reach`), and that mirroring the wind drawing for the swing was rejected; I did not try it again.
- `n45-kronk-seen`: the shader the cultists' paint uses. `n45-cult-walk`: 22 ticks of full tell; only then and in the blow Kronk thins out.
- n38: a Kronk who fades out for half a fight is a ghost. So he thins out only while a cultist behind him strikes.

## What landed, what was taken back
- `project/features/bosses/kronk/kronk_wind.gd` (new) says where magnet, claw and trunk are in the two swings and how he looks when spent; the other classes ask it.
- With the switch the swing is drawn low and out to its full 9.5 m, where the sim hits. Before, it was drawn 4.4 m up and close to him.
- The rim of every crane blow lights within the first fifth of its wind-up (it crept up over the whole of it); the sweep's lights too.
- **Taken back:** the wind-up behind his back, the magnet lying where the swing ended, the straight raised claw, and a `--with=<flag>` option for
  `tools/tells/tells.mjs`: `n45-cop-low` built the same one and more, and two would have collided in the merge.

## See it
`node tools/dev/run.mjs arena --windowed -- --boss=kronk --kronk-seen-n45=on --cult-walk-n45=on --kronk-sweep-n45=on`

Takes in `gtai-masters/n45/kronk-sweep/`: `fight_s1_off.mp4` and `fight_s1_on.mp4` (seed 1, ticks 590 to 1190, same camera, with a sweep and a back claw),
and strips of both blows.

## State
- **Lint:** all 23 checks pass on e02912919 (the last commit with code or tools; after it only this page and the journal).
- **Unit** `--changed=int-n45` (it chose the wide suite), on the final game code 8215ea306: 8890 passed, 0 failed, 3 skipped.
- **Scenarios** `--changed=int-n45`, same code: 52 ran, none failed, exit 0. One time budget was **not judged**: `rig_stress` took 1.047 ms against 1.000 with
  five other runs on the machine, and it never went quiet in five minutes. This change does not touch the rigs, but I have no quiet number to show.
- **Merge:** a trial merge with `int-n45` at 2d19a5ac9 has no conflict. The tests were not run on the merged tree.
- No image was made; none is missing for this.

## What I wrote outside my own folder
- `project/data/tables/launch_flags.json`: the row `kronk_sweep_n45`. The brief said it was there; it was not.
- `project/tests/unit/test_kronk_wind.gd`, one line in `docs/decisions.md`.

## Found, not mine
- **Kronk's health bar hides his wind-up.** When he stands high in the picture the bar covers him from the hips up, the wound magnet with him
  (phase 2, seed 2, still 16: both readers missed it). No pose can mend that; the boss camera or the bar has to give way.
- The scene doctor sees the same with the switch off and on: two cultists glide on one drawing at the start of the fight, and a parked sedan stands in a wall.

## What the owner has to decide
- Turn on `--kronk-sweep-n45`? **I recommend yes**, together with `--kronk-seen-n45`: the cultists' new paint only shows beside a Kronk of soot.

## Still weak
- In phase 2 the slow slam holds the lit magnet right over Rivet's head from early on. One reader of two took that for a blow already out. The brief was the
  sweep and the claw; I left it.
- The quick claw jab has no tell to see from afar: both readers of phase 2, seed 1 missed it. It was their only miss.
- The cocked claw is read right every time, but with the least confidence (58 to 72 of 100; the sweep gets 76 to 90). It has no light on it as the magnet has.
- Two readers per sheet and two seeds are few. The step is large in phase 1, seed 1 (12 to 20) and smaller in seed 2 (16 and 17 to 20);
  in phase 2, seed 2 one reader gave 15.
