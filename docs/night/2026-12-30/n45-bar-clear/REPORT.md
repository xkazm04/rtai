# n45 bar-clear: report

`--bar-clear-n45`, off by default, drawing only. Branch `n45-bar-clear`, cut from `int-n45` at b7247a8a8.

## How it is now against before
- **Before:** when King or Kronk stood north of Rivet, the paper with name and health lay over his head, shoulders and raised arm, for seconds on end.
- **Now** the paper goes up out of the picture as soon as he comes near it. His health and stance stay as a 20 px strip of the same paper on the top edge.
- When the place has been free for a second and a half, the paper with name and crest comes down again.

## Measured
60 s a fight, the bot, `tools/bosses/bar.mjs`: every tenth tick drawn with and without the boss, Rivet and the bar, and the pixels compared. "Covered" means more
than a tenth of what is drawn of him. Ticks of 3600, off -> on:

| fight | covered | covered in a wind-up |
|---|---|---|
| king, seed 1 | 810 -> **0** | 240 -> **0** |
| king, seed 2 | 550 -> **30** | 280 -> **0** |
| kronk, seed 1 | 790 -> **0** | 470 -> **0** |
| kronk, seed 2 | 370 -> **10** | 170 -> **0** |
| servo, seed 1 | 130 -> **20** | 10 -> **0** |
| servo, seed 2 | 0 -> **0** | 0 -> **0** |
| torque, seed 1 | 0 -> not run | 0 -> not run |
| torque, seed 2 | 0 -> not run | 0 -> not run |
| all pairs | 2650 -> **60** | 1170 -> **0** |

- The brief's stop (a wind-up covered in less than a tenth of today's ticks) is reached.
- What is left, 60 ticks and none of them a wind-up: the strip itself over 10 to 22 % of what is seen of King or Servo (50), the paper on its way up over Kronk (10).
- Torque was never covered with the switch off, so I did not shoot him with it on.
- Rivet was never covered, in no fight: the camera keeps him in the middle.
- **The sim does not move:** the state hash, once a second for 60 s, is the same off and on in all six pairs.
- **Calm:** in Kronk's minute (seed 1) the paper goes up three times. It is a strip for 69 % of that minute.

## What I expected, and whether it held
- That the camera would be the cheapest way: **no.** The mouse aims from the middle of the screen (`LiveInput.origin_px`), where Rivet stands. A camera off
  Rivet would bend the shots of everybody who plays with a mouse. So the camera was not touched.
- That a strip is thin enough by itself: **not at 26 px**, it still took 11 % of King. At 20 px hardly ever (King seed 2, 30 ticks).
- That `boss_body.json` knows how tall a boss is drawn: **not for King.** It says 4 m; his card stands 7 m tall, on a car roof of 1.45 m.

## Earlier work found and used
- `n45-kronk-sweep` ("Found, not mine") for the fault; n7-servo and n38 for the boss camera, which keeps a boss below the bar but runs only with `--boss-cam`
  and on handhelds; n8-hud for the paper, whose look is kept; `n45-kronk-seen` and `n45-tell-reader` for drawing one frame several times.

## What landed, what was taken back
- `project/features/bosses/boss_bar_clear.gd` (new) decides when; `boss_bar.gd`, `stance/boss_stance_bar.gd` and `hud/hud_paper.gd` draw the strip.
- `tools/bosses/bar.mjs` with `project/dev/bar_clear/` (new) counts it, for any boss and seed.
- **Not built:** the bar at the foot of the picture. Judged from the same pictures it leaves 70 wind-up ticks of 1160, and the ghost strip already stands there.
- **Taken back:** the 26 px strip; coming down after 45 ticks (it dropped for 10 ticks and went up again; now 90).
- **Thrown away:** my first Servo numbers. His view also draws the depot's doors, and the meter took them for him.

## See it
`node tools/dev/run.mjs arena --windowed -- --boss=kronk --bar-clear-n45=on`

Takes in `gtai-masters/n45/bar-clear/`: `kronk_s1_pair.png` and `king_s1_pair.png` (same tick, same crop, for the card), and the films off and on
(Kronk seed 1, 14 s, ticks 1280 to 2120; King seed 1, 10 s, ticks 1840 to 2440).

## State
- **Lint:** all 23 checks pass on 836ba54c2, the last commit with code or tools; after it only this page.
- **Unit** `--changed=int-n45`, in four parts: parts 1 to 3 on the last code: 6836 passed, 0 failed, 3 skipped. Part 4 had not come back from the load gate when this was written; before the last edits (strip 26 to 20 px, King's height) it passed whole, 2106 of 2106.
- **Scenarios** `--changed=int-n45`, in two parts on the last game code: 40 ran, 0 failed.
- **Merge:** a trial merge with `int-n45` at 0bc816cfd has no conflict. The tests were not run on the merged tree.
- No image was generated.

## What I wrote outside my own folders
- `boss_view.gd` (two lines that give the bar its eyes), `stance/boss_stance_bar.gd`, `brain/mind/boss_recall_view.gd` (his words after a defeat move up with
  the paper), the row `bar_clear_n45` in `launch_flags.json` (the brief said it was there; it was not), `docs/decisions.md`, one line in `tools/debt/accepted.jsonl`.
- The prologue draws its own `BossBar`. It has no such eyes, so it stays as it is.

## Found, not mine
- **`--boss-cam` moves the camera off Rivet, but the mouse still aims from the middle of the screen.** Whoever plays with that flag and a mouse shoots askew.
  I read this in the code; I did not play it.
- When a boss stands very high, the picture's own edge cuts him: Kronk seed 1 touched the top edge in 810 of 3600 ticks, mostly with his crane. No bar can mend that.

## What the owner has to decide
- Turn on `--bar-clear-n45`? **I recommend yes.** It costs name and crest while the boss stands high.

## Still weak
- In the strip the stance is a line of 3 px: one sees roughly how much is left. While he is down, the time left to hit him runs on that same line.
- The strip comes out of caution more often than it must: it goes by a box round him, not by his outline.
- His words after a defeat, which hang under the bar for 3 s, are not checked in a picture with the strip.
- Krump was not counted; the brief named four bosses. He goes by his 4.5 m and 2 m more.
