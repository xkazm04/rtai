# survival-look: is survival worth another round?

Yes. The fight holds; what was poor was the picture at a wall, the end, and dull cards. Switch: `--survival-look-n45`, off by default.

## In three lines
- **Before:** at a wall often more than 40 % of the picture was dark ground; the window closed on the tick Rivet died; some hands were "+10 %" three times.
- **Now:** the camera stops at the yard's edge; he falls, a card says who felled him, and Enter plays again; every hand has a weapon, a ghost or an effect in it.
- **The price:** wave 2 looks harder (below). Not solved.

**Expected, and whether it held.** I expected unfair hits from outside the picture and dull stretches. Neither: 6 of 168 hits came from outside the picture (seeds 1 to 4), and the longest spell with no foe in sight was 10 s, once, between two waves.

## What I used
look-whole (24, 27, 29), walk-in (its rule and its probe), the survival decisions of 1 December, `WavePlay`, the menu pages.

## Minute by minute (average bot, seeds 3 and 4 on film)
- **0 to 30 s, wave 1:** 13 patrol cops, a threat all the time; the choice is where to stand. The bot drifts to a wall, and there the picture went dark.
- **30 to 40 s:** cards, then up to 9 s of repair with nothing to do: the dullest moment. Left alone.
- **From 40 s, wave 2:** pouncers join; wave 3 riot cops, wave 5 a war machine. Men come in from outside the picture.
- **The end:** read in the code and filmed: started directly, `quit` on the tick of his death, no word why, no second try.

## What landed
1. **Camera** (`SurvivalCamera`). The dark strip left above and below is as high as the panels on it, so he never stands under one. The mouse aims from where he now stands on the screen.
2. **Arrivals** (`SurvivalWalkIn`). My first camera let men appear inside the picture (15 of 154 at 1422x800). They now come from outside this picture too.
3. **The end** (`SurvivalLook`, `SurvivalEndPage`). The fall plays, then killer, wave, time, cards taken; Again (new waves), the same waves, the menu. Keys are ignored for half a second. Esc now opens the pause menu in a run started directly.
4. **Cards** (`SurvivalDraw`). Three bare percentages: the last card is dealt again from what is on offer at that wave anyway.
5. **Panel** (`SurvivalHud`). Bigger, both bars named, "9 left" instead of a clock; "Next wave in 7" in the last ten seconds.

**Taken back:** the camera without the arrivals rule; an edit of the tester's results page (`test_mode_pause.gd`).

## See it
`node tools/dev/run.mjs survival --windowed --survival-look-n45=on`

## Measured (headless, `look_probe`)
| Average bot | Off | On |
|---|---|---|
| Ticks with more than 40 % dark, seeds 1 to 4, 4 waves, 1280x720 | 2853 (11 % of the time) | 0 |
| The same, seeds 1 to 10, 3 waves, 1422x800 | 8811 | 0 |
| Men who appeared in the picture, seeds 1 to 10 | 0 of 386 | 0 of 386 |
| Hands of three percentages, seeds 1 to 4, 4 waves | 4 of 16 | 0 of 18 |
| Hits taken from a foe in the picture, seeds 1 to 10 | 355 | 384 |
| Health at the end of wave 2, mean of seeds 1 to 10 | 67 (lowest 40) | 55 (lowest 8) |
| Health at the end of wave 3, mean of seeds 1 to 10 | 69 | 75 |
| Deaths in three waves, seeds 1 to 10 | 1 | 1 |

- **Harder or not:** seeds 2 and 6 end wave 2 with 8 and 9 health on, 60 and 66 off. **Guess:** in a wide picture only above and below lie outside it, so a wave comes from fewer sides. Ten seeds do not settle it.
- Two guns (seeds 1, 2) and the expert bot with `--n45=on` (seeds 1, 2, this switch off and on): 0 dark ticks with it on, no death on either side.
- **Switch off:** the final state hashes of seeds 1 to 4 are the same as before my first change of the sim (9024a6ec8e80, 59d9f01781ad, 7c31675d5f66, d8090c67bcf0).
- **The end, real key presses, windowed (`again_flow`):** Enter at once is ignored, Enter a second later opens another seed, not paused.
- Load: two to nine threads, other lanes running. No frame time was measured.

## Tests
- Lint: 24 of 24 on the main commit; the commit of this report runs it again.
- Unit: 66 passed, 0 failed (ten files, `test_crowd_readback` among them; nine new tests).
- Scenarios: `enemy_waves` and `street_wave` pass. No quest scenario was run: only the survival entry reads the switch.
- The full suites were not run.

## Outside my folder
`project/dev/survival/` (entry, card, panel, probe, key-press proof), ten strings in `en.po`, one flag row (it did not exist yet), one line in `docs/decisions.md`, three in `tools/debt/accepted.jsonl` for the dev code.

## What a player will not notice
The arrivals rule, unless it is missing. The cards only now and then.

## Found, not mine
- The war machine's stomp is a red ring on the floor with a violet star over the soul (`end_on.mp4`, seed 2, tick 5700 on): a shape on the floor, and violet.
- A dead man lies on top of the yard's right wall (`edge_off.mp4`, seed 3, from tick 480), and some dead lie like boards (no-boards has that).
- The gauntlet, started directly, uses the same `TestModeLaunch.leave`, so I expect it to close on his death too. Not tried.
- `--seed=` on the command line beats Again: such a run repeats its seed.

## For the owner
Switch it on? I recommend yes for the camera, the end and the panel. Look at wave 2 first: if it feels too hard, the arrivals rule is what to change.

## Still weak
The repair break is empty. Every launch without `--seed` starts at seed 0, so the first round is always the same.
