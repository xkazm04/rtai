# n45 rounds-seen: report

## How it is now against before
- **Before:** on pale ground the police's rounds were amber on cream. Of 26 looked at on survival's floor and the pale square, 16 had almost nothing that stands off the ground.
- **Now** (`--rounds-seen-n45=on`, off by default): each has an ink edge. None of the 26 is lost. On the dark street they look as they did.
- **His own are long and pale:** the plasma bolt is a white-hot ball with three tongues of flame, 2.4 m long. Gloria's nail and the rounds he turns back pull a thin pale tail.

## What I expected, and whether it held
| expected | result |
|---|---|
| a thin ink line is enough for theirs | held, on every ground, in rain and at dusk |
| old plasma bolt and police round get mixed up | **not on stills.** Readers sorted all of them right with the old drawing too (17 of 17 sharp, 16 of 16 blurred and turned) |
| the new bolt is told apart more surely | held on the blurred cut-outs: sureness about 77 % before, 97 % after. The reader of the old ones said nothing in them looks like plasma |

One reader for each picture, so these are four readings, not a study. The gain in "whose is it" is smaller than the brief supposed; the gain in "one sees it" is large.

## Earlier work found and used
- `docs/decisions.md`, n32: the police's rounds became amber then. The amber plasma comet is the owner's call c-4 of 10 November, made before that.
- `docs/art/weapons.md`: "Rivet's rounds stay ink and paper". The new shapes follow it.
- `docs/night/2026-12-30/n45-look-whole/REPORT.md`, numbers 10 and 14; the bar-clear stage, for drawing one tick several times.

## What landed
- `project/features/combat/rounds_seen.gd`: the edge, the bolt, the nail's tail, the turned rounds.
- `project/dev/rounds_seen/` and `tools/rounds/rounds_step.py`: stop a fight on a tick, draw it before, after and without rounds, and measure the difference.

**Taken back:** a plain cone and a ball with hoops for the plasma bolt; bars behind the nail and as turned rounds.

## See it
`node tools/dev/run.mjs survival --windowed --rounds-seen-n45=on --seed=3`

The plasma rifle in a crowd:
`node tools/dev/run.mjs gauntlet --windowed --rounds-seen-n45=on --seed=13 --start-loadout=plasma_rifle`

Takes in `C:/Users/kazda/kiro/gtai-masters/n45/rounds-seen/` (`frames.json`): six pairs of the same tick and crop, and two 8 s films, each off and on.

## Measured
Same tick, off against on. "Step" is the lightness step (L*, 0 to 100) of a round's forty strongest pixels against the same pixels without it. "Hardly seen" means fewer than 12 pixels of 25 L* or more.

| whose | where | rounds | step | hardly seen |
|---|---|---|---|---|
| police pistol | survival, pale (seed 3) | 16 | 23.9 > 82.6 | 69 % > 0 |
| police pistol | pale square (seed 4) | 10 | 25.9 > 82.7 | 50 % > 0 |
| police pistol | the same in rain | 9 | 21.3 > 50.7 | 78 % > 0 |
| police pistol | dark street (seed 13) | 12 | 64.3 > 64.4 | 0 > 0 |
| police pistol | dusk (seed 5) | 10 | 56.3 > 57.1 | 0 > 0 |
| his plasma rifle | dark street (seed 13) | 11 | 65.1 > 73.6 | 0 > 0 |
| his Gloria | dusk (seed 5) | 6 | 21.1 > 49.5 | 67 % > 0 |
| rounds he turned | survival, pale (seed 3) | 6 | 67.1 > 77.8 | 0 > 0 |

- **With all of tonight's switches on** (`--n45=on`, survival, seed 7, 10 stops): police pistol on pale ground 30.3 > 82.3 (21 rounds), hardly seen 33 % > 0. One SWAT rifle round: 15.1 > 84.4.
- **His other guns, left as they are:** machine pistol 55 on dark and 67 on pale ground at dusk (7 rounds), gatling 80 on pale ground (4).
- **Time in the picture** (median): police pistol 0.5 to 0.9 s, plasma bolt 0.45 s, nail 0.2 s, machine pistol 0.23 s, gatling 0.13 s.
- **Forty rounds in the air:** the frame took 0.2 to 0.5 ms longer in three runs (last: 2.76 > 3.26 ms, median of 330 frames a side, off and on in turn).
- **Same fight:** seed 7, two waves, 2704 ticks: the state logs off and on are the same to the byte.

## Lint, unit, scenarios
- **Lint:** all 24 checks pass.
- **Unit:** 15 files beside the change, with `test_crowd_readback`: 107 passed, 0 failed.
- **Scenarios:** `gunplay_fight`, `gunplay_fire` and `street_wave` pass. No quest scenario was run: with the switch off nothing changes, but quest fights draw their rounds through the same code.
- The full suites were not run, as the brief says.

## Written outside my own folders
- `project/features/combat/weapons/art/weapon_fx_art.gd`: one question before a bullet's cell is drawn. The plasma bolt is not drawn in the two files the brief named.
- `project/data/tables/launch_flags.json` (the row did not exist yet), `docs/decisions.md`, `tools/debt/accepted.jsonl` (three lines, all for the measuring stage).

## The owner decides
1. **On by default?** I recommend yes. `pair_1_survival.jpg` and `pair_5_rain.jpg` show why.
2. **The plasma bolt** replaces the amber comet the owner chose on 10 November (c-4). I recommend the new one; amber stays as its heart. If the comet should stay, the ink edge does not depend on it.

## What a player will not notice
The edge on the dark street, and the turned rounds on pale ground, which were seen before.

## Still weak
- **The robot gunner's ice-blue shell** has the edge too, but no still caught one, so it is not measured. The SWAT rifle was caught once.
- **The plasma bolt on pale ground** was not measured in its last form: all eleven flew over dark ground.
- **Rockets, flames, the ray gun and the electro gun** are as before and were not looked at.
- The bolt is drawn about twice as thick as before; what it hits is unchanged.
