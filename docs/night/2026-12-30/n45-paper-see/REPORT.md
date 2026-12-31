# n45 paper-see: report

**Built, but only half seen in the game.** The new "getting away" look is filmed in a real chase. The look with an officer under the paper is held by a unit test and a still from a test scene: in the three seeds I played (18, 4, 1), no officer came near the paper in the game.

## Now against before
1. **Somebody under the paper:** only the sheet goes see-through (35 %). The word and the signs stay whole, with a thin edge of paper so that they are read on the dark road. Before, all of it faded.
2. **Getting away:** the sheet stays whole and the blue signs turn to grey ink. Before, the sheet faded and the signs stayed blue.
3. **Both at once:** see-through sheet, grey signs.

## What I expected, and whether it held
- **That the two looks can be told apart: yes**, on road and pavement, by my own eye. No blind reader was asked.
- **That seed 18 shows the officer at the paper: no.** The fight of paper-true's report no longer happens on this base (see "Measured").

## Landed
- `project/features/hud/hud_wanted.gd`, behind `--wanted-sign-n45`, no new switch.
- **One more change:** a level that falls no longer makes the paper look "hunted" for half a second. The signs stay grey until somebody looks at him. When a level falls is unchanged.
- `paper_probe` now counts grey or see-through signs (`drawn`) and the sheet (`sheet`) apart. New: `project/dev/paper_true/paper_sheet.tscn`, the four looks side by side.

Nothing was taken back.

## Measured
`paper_probe` with a window, `--n45=on`, to tick 2900. "Under fire" is within one second of a round or a blow.

| ticks under fire with signs less than whole | before | after |
|---|---|---|
| seed 18, paper-true's count on its older base | 350 | not repeatable |
| seed 18, this base | 0 | 0 |

- **So the brief's count proves nothing here.** On this base the sheet was never see-through in seeds 18, 4 and 1 (0 ticks each).
- **State hashes, old drawing against new on this base: equal**, 48 of 48 (seed 18) and 13 of 13 (seed 1, to tick 780).
- **The changed fight is not from this change:** the old drawing on this base gives none of paper-true's 48 hashes either. `--roll-fire-n45=off` does not bring the old fight back. I did not find the cause.
- **Seed 1, a real getaway:** ticks 675 to 776 and 1336 to 1406 are grey, none of them under fire.

## See it
- The game: `node tools/dev/run.mjs city_frames --windowed --drive=chase --drive-heat=3 --drive-seconds=14 --seed=1 --n45=on` (grey from about 11 s; this line itself was not run, the film went through `paper_probe`)
- The four looks: `node tools/film/take.mjs res://dev/paper_true/paper_sheet.tscn --out=<abs .mp4> --frames=4`

Takes in `C:/Users/kazda/kiro/gtai-masters/n45/paper-see/` with `frames.json`: the getaway pair of seed 1 (stills and 2 s films), the four looks, 8 s of seed 18 (without an officer at the paper).

## Checks
- **Lint:** the last full run was red on two checks (`gdformat`, `debt-ratchet`). Both are mended, and the commit hook's lint then passed all 25 (tool tests in the fast tier).
- **Unit:** 41 passed, 0 failed, in five files, `test_crowd_readback` among them. After that only one line was wrapped by the formatter and texts changed.
- **Scenarios:** `city_chase` passes. The full suites were not run.
- **Quest files:** "no quest file touched".

## Earlier work used
paper-true (cause, counter, the old film), wanted-sign (the paper), card-steady (`HudSeeCalm`, unchanged; it refused a card that never gives way, so the sheet still does).

## Outside my folders
`project/features/hud/hud_wanted.gd`, two test files, the note of `--wanted-sign-n45` in `launch_flags.json`, `docs/decisions.md`, one debt line for the dev scene.

## For Athena and the owner
- **`--wanted-sign-n45`: I recommend on**, after one look at an officer under the paper in a real fight.
- **Found, not mine:** a seed and tick from an earlier report can be another fight after a few merges. Counts in reports hold only for their own base.

## Still weak
- The whole signs and the word cover part of an officer under them; how much this hides one who aims was not looked at in the game.
- Three seeds, a bot at the controls.
- What a player will not notice: the thin edge of paper round the word.
