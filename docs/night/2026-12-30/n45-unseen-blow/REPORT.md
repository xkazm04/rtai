# n45 unseen-blow: report

**Under the brief's line, so I stopped: 18 of 275 hurts were unseen, 1 in 15. No game code, no switch, no flag row.**

## How it is now against before
- The game is the same. New is a counter that says of every loss of health who did it and whether a player could see it coming.
- Nobody hit Rivet from outside the picture or from behind a car. One of the 275 came from behind another foe.
- What there is, is mostly a rifle that fires with no aim drawn first. Each such hit costs 1.2 health.

## The count (normal start, wave 5 on, 50 s a fight)

| | Fights | Hurts | Unseen | One in | Health lost | of it unseen |
|---|---|---|---|---|---|---|
| Average bot, seeds 300 to 319 | 20 | 197 | 16 | **12.3** | 1826 | 70 |
| Bare hands, seeds 300 to 309 | 10 | 78 | 2 | 39 | 967 | 2 |
| **Both** | 30 | 275 | 18 | **15** | 2793 | 73 (3 %) |
| The same thirty with `--n45=on` | 30 | 256 | 18 | 14 | 2803 | 70 (2 %) |

**It is close.** The twenty street fights alone stand just under the line, and with 18 cases the true share may lie anywhere from about 4 to 10 %
(the line is 8.3 %). I took the thirty fights together, as the brief names them.

**By reason** (normal start, of 275)

| Reason | Hurts | Who |
|---|---|---|
| No aim drawn before the first round | 12 | SWAT 8 of 56, contractor 4 of 30 |
| The snapper's jaw answers a roll at once, on purpose | 4 | snapper 4 of 8; 10.8 health each, most of the unseen health |
| His wind-up was hidden | 1 | sentry turret |
| Behind another foe | 1 | riot officer behind a war machine |
| Outside the picture, behind a car | 0 | |

Always seen: war machine 49, patrol cop 47, pouncer 17, rocket trooper 17, robot thug 8, robot gunner 3.
In the half second before a hurt, 0.5 others struck on average. 36 blows and bursts a minute, 123 health lost a minute.

**Why a gun fires unannounced:** a loaded gun shoots on the tick its man gets his turn (5 of the 12), or he finishes a burst cut off
earlier, or gets a clear shot with the gun loaded (7; read from the code and his rounds, not traced one by one). Counting misses too, 72 of 405 bursts of the three street guns (18 %) begin like that.

## With the riot officers close (`--riot-mill-n45`)
Slam course, seeds 16 to 21, men made tougher:

| | Hurts | Unseen | Baton hurts | of these, raised arm hidden |
|---|---|---|---|---|
| off | 98 | 10 | 9 | not counted |
| on | 105 | 9 | 13 | **0** |

Here it is 1 in 10 off and 1 in 12 on, but none of it is a shield: all but one are guns with no aim drawn, one is the snapper. So the wider ring is not the mend, and I did not build it.
The shields do overlap in the picture; they do not hide the blow that lands.

## What I expected, and whether it held
- That most would come from outside the picture or from behind cars: **wrong**, none did.
- That shields would hide batons: **wrong** in these six fights.

## Earlier work found and used
Riot-mill's gauge (the way to play whole fights), tell-reader's `TellState` (what a foe is doing), draw-order's finding that who stands nearer is
drawn on top, seen-helper's box on the screen. `docs/decisions.md` has nothing on blows from outside the picture in the street.

## See it
- The numbers, about a minute: `node tools/dev/run.mjs project/dev/unseen_blow/unseen_gauge.tscn --unseen-seeds=300-309 --unseen-tell=on`
- The counter's boxes over the fight: `node tools/dev/run.mjs project/dev/unseen_blow/unseen_look.tscn --windowed --seed=313 --bot=average --pick-view --look-boxes=on`

Take: `C:/Users/kazda/kiro/gtai-masters/n45/unseen-blow/boxes_313.mp4`. **No off and on pair:** nothing was changed, so there is nothing to compare.

## Checks
- **Lint:** all 23 checks pass on the final files (three debt rises of the dev counter are declared).
- **Unit:** `test_unseen_blow_n45` (4 tests, new) and `test_crowd_readback`: 8 passed, 0 failed. After that run only a comment changed.
- **Scenarios:** none run. No file the game loads was changed, so no digest can move.

## Written outside my folders
`project/dev/unseen_blow/`, `project/tests/unit/test_unseen_blow_n45.gd`, a line in `docs/decisions.md`, my rises in `tools/debt/accepted.jsonl`.
Nothing in `project/features/`.

## What the owner decides
**Mend the unannounced rifles anyway?** My recommendation: not now. Each round costs about one hundredth of his health and few will notice. If it is
wanted, the place is `ArenaSquad._ranged`: hold the first round until the aim has been drawn for 0.3 s, while the man walks on.
It will cost some of the guns' rounds; how many I have not measured.

## Still weak
- **Boxes, not pixels.** Smoke, sparks, damage numbers and the panels in the corners are not counted as cover.
- "Wind-up drawn" means the clock the drawing goes by was running, not that a person noticed it. A bot does not look.
- Ten bare-hand fights and six slam fights are few. The free city and the boss arenas were not counted.
- The film was taken before I enlarged Rivet's and the men's boxes.
