# n45 paper-true: report

**Half mended.** In a chase by car the WANTED paper now stays whole. The picture in the brief (seed 18, officers round him on foot) is **not** mended: it has another cause.

## Now against before
1. **By car (seed 4):** the paper was thin four times, up to 3.7 s, while they chased him. Now it stays whole.
2. **Just out of the car (seed 18, tick 2403):** 21 ticks thin under fire, now none.
3. **On foot with an officer near the paper (seed 18, from tick 2490):** as before, see-through for the 350 ticks I counted, under fire all the time.

## What I expected, and whether it held
- **That `held` instead of `seen` mends the picture: no.** From tick 2474 the fight is open and he counts as seen. The paper fades because an officer comes near it: `HudSeeCalm` makes the whole paper see-through, word and signs too, and that looks the same as "they lost him".
- **That the smaller fault (seed 4) is the same: no.** There the level really is cooling. The paper went thin after 0.75 s, but the gaps in a chase by car last up to 4.5 s, and a level takes 10 to 25 s to fall.

## Landed
- The paper asks `CityHeat.held`, which is what the level itself asks (`RoamWorld.feed_sign`).
- It goes thin after 5 s of cooling, not 0.75 s (`HudWanted.UNSEEN_TICKS`).
- `paper_probe` (`project/dev/paper_true/`), the counter.

## Taken back
- **A second place to the right of the paper for when an officer is under it.** Its unit test passed, but the film was byte for byte the old one: the officers come from the right and stand in the second place first. After that no time was left for another form.

## Measured
Ticks in which the paper was less than whole within one second of a round or a blow, `--n45=on`:

| | before | after |
|---|---|---|
| seed 18, to tick 2900, all causes | 415 | 350 |
| of these: "nobody sees him" | 65 | 0 |
| of these: an officer near the paper | 350 | 350 |
| seed 4, to tick 3000, all causes | 116 | 0 |

- Thin at all through "nobody sees him": seed 18 from 332 to 0 ticks, seed 4 from 583 to 0.
- **State hashes** once a second, before and after: equal, 55 of 55 (seed 18) and 50 of 50 (seed 4).
- The final form was filmed on seed 4 only. For seed 18 the 350 come from the run with the second place, which changed nothing in the picture.

## See it
`node tools/dev/run.mjs city_frames --windowed --drive=chase --drive-heat=3 --drive-seconds=20 --seed=4 --n45=on` (from 14 s on)

The count: `node tools/dev/run.mjs paper_probe --fixed-fps=60 --paper-scene=city --paper-until=3000 --paper-out=<abs .json> --drive=chase --drive-heat=3 --drive-seconds=70 --seed=4 --n45=on`

Takes in `C:/Users/kazda/kiro/gtai-masters/n45/paper-true/` with `frames.json`: a pair of tick 900, `after.mp4`, and `still_open.mp4` for what is left.

## Checks
- **Lint:** all 25 checks pass. An earlier run had `kill_reel_scout.break.test.mjs` red; it passed alone (11 of 11) and in the last full run. I take it for load.
- **Unit:** 38 passed, 0 failed, in six files, `test_crowd_readback` among them. The new test in `test_foot_hunt_n45` fails with the old line (`heat.seen`): tried.
- **Scenarios:** `city_chase` and `quest1_city_cover` pass. The full suites were not run.

## Earlier work used
wanted-sign (the paper), foot-hunt (`held`), card-steady (`HudSeeCalm`; it rejected a card that is never see-through, because it hides an officer who aims), look-again (seeds, film of seed 4 as "before").

## Outside my folders
`project/boot/roam_world.gd`, `project/features/hud/hud_wanted.gd`, `project/features/police/city_heat.gd`, two test files, the note of `--wanted-sign-n45` in `launch_flags.json`, `docs/decisions.md`, two debt lines for the counter. No new switch. The brief said it would act only with both switches on; the 5 s act with `--wanted-sign-n45` alone. A normal start has no such paper.

## For Athena and the owner
- **Next step, my recommendation:** when an officer is near, let only the sheet go see-through and keep the word and the signs whole; and make "getting away" look different from that, for example with grey signs. Not built, not tried.
- `--wanted-sign-n45`: still better on than off, but look-again's "yes, after fault 1 is mended" is **not** met on foot.

## Still weak
- What a player will not notice: the 21 ticks after getting out.
- A real escape is now told 4.25 s later. The paper going thin in an escape is held by a unit test, not seen on film.
- Two seeds, a bot at the controls.
