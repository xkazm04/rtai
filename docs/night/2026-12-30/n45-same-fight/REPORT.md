# n45 same-fight: report

**Before:** seed 7 was one fight in a count and another on film, and nobody knew why or could tell for other seeds.
**Now:** the cause is proven. The window does not reach into the fight; the two runs were started differently. One command names
the first tick at which two starts part, and one flag gives a film exactly the fight of the counts.
**For a film beside a count:** 1280x720 and `--pick-view --pick-hold=0`.

## What I had expected, and whether it held
The brief guessed that a sim or bot asks something of the view, or that the two were not started alike. The second is right.
There was one place where the first is true (below); it never decided anything in the fights I measured.

## Why the fights part
1. **The pick cards.** With `--pick-view` the world plays on under a wave's last death before the cards show (`LastKillHold`),
   and Rivet walks on in that time. A run without cards takes the card at once. They part at the first clear. On purpose.
   `late-waves` had one of each: 3493 is seed 7 with cards, 3172 without; I get both numbers without a window.
2. **The width of a film's picture, only with `--walk-in-n45` on.** A film window shows a metre for every 32 pixels, so 1920x1080
   shows 30 m to each side and the first wave walks in from farther out. A player's 16:9 window and a 1280x720 film do not.
   On purpose too: the men must not appear in the picture.
3. **A fault, mended: the hold read the drawn body.** It asked the body's pose clock whether the death was over, and a body is posed
   once a frame. In a test with a pose every third tick the cards came at tick 67 instead of 66. Now it counts sim ticks.

## Measured
The state as each tick begins (input, all dice, every part of the stage, every fighter), average bot, two waves (seed 7 off: three
without a window). "None" = no tick differs.

First tick that differs, **n45 off**:

| | seed 7 | seed 1 | seed 3 |
|---|---|---|---|
| count against film with cards (what was compared before) | 1292 | 1231 | 1389 |
| no cards: count against the whole view, no window | none | none | none |
| no cards: count against a window | none | none | not run |
| cards: no window against a window, fixed rate | none | none | not run |
| cards: no window against a window at the machine's own rate | none | none | not run |
| cards: 60 frames a second against others, no window | none (30) | none (144) | none (20) |
| count against film with `--pick-hold=0` | none | not run | not run |

First tick that differs, **`--n45=on`**:

| | seed 7 | seed 1 | seed 3 |
|---|---|---|---|
| count against film with cards, 1920x1080 | 273 | not run | not run |
| count against film with `--pick-hold=0`, 1920x1080 | 273 | not run | not run |
| count against film with `--pick-hold=0`, 1280x720 | none | not run | not run |
| the same in a window | none | none | not run |

The window rows of seeds 7 and 1 (off) and the frame-rate rows are from before the mend of the hold. Seed 7 with cards has the same length after it (3388 ticks).

## Landed
- `tools/night/same_fight.mjs`: starts a fight several ways and names the first tick and value that differ (scene
  `project/dev/play_watch/same_fight.tscn`, trace `sim_trace.gd`).
- `project/dev/fight_n33/last_kill_hold.gd`: the mend. Its test fails on the old code without a window. Not behind a switch: it is a
  plain fault in how the cards are timed; counts and tests without cards never run it, and a tape keeps its recorded ticks.
- `walk_in_picture.gd`: a window that changes the walk-in now says so in the log ("not the fight of a count").

Taken back: nothing.

## See it
`node tools/night/same_fight.mjs --seeds=7 --ways=bare,cut,film,film20` (four runs; `-- --n45=on` at the end gives the other arm).

## Earlier work found and used
`late-waves` (the two numbers); wk02 CL-03, which already logs "batch parity: yes" for `--pick-hold=0` and proved right to the tick;
n45 walk-in, which records a wide picture on the tape instead of letting the sim ask the window.

## Checks
- **Lint:** all 23 checks pass (commit hook).
- **Unit:** 8940 passed, 0 failed, 3 skipped (`--changed=int-n45` came to the full suite, since `int-n45` has moved on).
- **Scenarios:** 5 passed of 5 (the smoke set `--changed=int-n45` chose).
- **Tool tests:** `same_fight.test.mjs`, 3 of 3.

## Written outside my own folders
`project/dev/fight_n33/last_kill_hold.gd`, `project/features/gauntlet/walk_in_picture.gd` (one log line), `project/tests/unit/test_gauntlet_pick_hold.gd`
(one test new, one rewritten: it ended the death by moving the drawn body's clock, which no longer counts), `tools/night/same_fight*`,
`tools/README.md`, `docs/decisions.md`, `tools/debt/accepted.jsonl` (three lines).

## Found, not mine
- **`project/dev/bench/street_frames.gd:17` to `:22` (city-cost owns it):** without a window it always opens the cards (`_open_view(true)`), whatever
  `street_ab.mjs --play` asked. This is how `late-waves` compared two fights. Mend: `_open_view(ArenaArgs.parse().has("--pick-view"))`.
- `tools/ground/play_take_lib.mjs:44` films with cards and the hold, so its films are not the fight of a count.
  `tools/gauntlet/play_takes.mjs` already passes `--pick-hold=0`.

## For the owner
Nothing to decide.

## Still weak
- Only the gauntlet was measured. Survival and the boss arena open their views in their own way.
- The cost of `--pick-hold=0`: the cards cover a wave's last death, so it is for comparisons, not for showing a kill.
- **Seed 3 is thin:** it was never run in a window, and with `--n45=on` not at all. The computer was full and the capture slot had a queue; I spent my time on seeds 7 and 1.
- **No takes.** I did not get a second turn at the capture slot, so there is no pair of pictures and no `frames.json`. The proof here is the traces, not a picture.
