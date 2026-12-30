# n45 gunner-tell: report

## How it is now against before
- **Before:** the robot gunner looked the same walking, waiting and about to fire. The long cannon stood up from his shoulder the whole time.
- **Now** (`--gunner-tell-n45=on`): he drops into a wide squat, swings the cannon down at Rivet and sinks behind it. Each of the five shells kicks him, then he gets up and walks on.
- He is down 9 ticks (0.15 s) into the wind-up. That leaves 45 ticks (0.75 s) to roll before the first shell. His timing is unchanged: 54 ticks, then five shells 8 ticks apart.

## What I expected, and whether it held
| expected | result |
|---|---|
| a reader told nothing sorts wind-up from walking nearly every time | held, 20 of 20. But today's drawings also got 20 of 20 on sharp stills, so that test does not show a gain |
| the new drawings read better at a glance | held on blurred stills: today 13 of 20, new 20 of 20 |
| boots do not slide while planted | held: 0 px sideways, at most 1 px up or down |
| the fight does not change | held: one fight's log is the same to the byte off and on |

The blurred round was added after the sharp one failed to separate the two; its blur was fixed before anyone saw a result. One reader for each sheet of 20 stills, so these are four readings, not a study.

## Earlier work found and used
The gunner's sheets, foot anchors and card view; the robot deaths, which copy the card as last drawn and so work with the new sheet; the strip loader's worker threads; the gauntlet with a chosen crowd from n43 (`project/dev/squad_beat/beat_gauge.gd`).

## What landed
- `c228b6751` the braced drawings for both cameras, the acting, shells and muzzle flash from the cannon's mouth
- `36f657b29` a finishing blow starts from where he squats
- `20e32e5dc` the new sheet is read by a worker while he walks up. Read at the wind-up it cost 22 to 25 ms, a visible hitch

**Taken back:** turning the existing cannon in code (torn shoulder, barrel over the lens, no change from behind).

## See it
`node tools/dev/run.mjs project/dev/gunner_tell/gunner_tell.tscn --windowed --gunner-tell-n45=on`

He fires one salvo from each of the five facings. In a real fight:
`node tools/dev/run.mjs project/dev/squad_beat/beat_gauge.tscn --windowed --gunner-tell-n45=on --run-n43=off --bot=average --seed=59 --beat-crowd=robot_gunner+patrol_cop+robot_gunner+contractor`

Takes, best first in `frames.json`: `C:/Users/kazda/kiro/gtai-masters/n45/gunner-tell/`. Every take has its pair from the same seed and camera.

## Measured
- **Readers:** stage with three other foes, seed 1, aim line hidden, 10 wind-up and 10 walking stills a sheet. Average sureness, sharp: today 77 %, new 92 %. Blurred: today 50 to 62 %, new 78 to 88 %.
- **Same fight:** seed 59, one wave, average bot, positions logged: identical files. On the stage with the crowd, wind-ups at ticks 101, 350, 553, 756 and 959 in both arms.
- **Wounded or killed while braced:** a wound, a blade cut, a shot in mid-salvo, a blast and fire, once each, by eye: clean.
- **Not measured:** frame time over a whole fight, and whether a player rolls in time more often.

## Lint, unit, scenarios
- **Lint:** the full run passes, all 23 checks.
- **Unit**, `--changed=int-n45`: 8693 passed, 0 failed, 3 skipped (two bosses without a card strip, one owner file that is not on this path; none are mine).
- **Scenarios**, `--changed=int-n45`: all 50 pass, no digest moved. My 10 minute limit cut the first run after 20; the other 30 ran in a second call by name.
- `int-n45` has taken in other lanes since I branched. I did not test against its newest state.

## Written outside my own folders
- `project/features/combat/shot_draw.gd` and `project/features/combat/enemy_muzzle_art.gd`: shells and flash start at the cannon's mouth. Without the switch the offset is zero.
- `project/data/tables/finale_registration.json` and `tools/art/finale_registration.py`: two entries for the new sheet, nothing else changed.
- `docs/decisions.md`, `steam/ai-provenance/2026-12.jsonl`, `tools/debt/accepted.jsonl` (the dev stage).

## The owner decides
**Switch it on by default?** I recommend yes. It shows most in `fight_on.mp4` at 2.9 s against `fight_off.mp4`.

## Still weak
- **From behind,** when Rivet is north of him, the barrel still points up the screen. Only the squat tells there, and the readers were least sure of it.
- **When he collapses** the cannon jumps back up, because the old fall drawings carry it upright.
- **Killed in the two ticks of a shell's flame,** he keeps the drawn flame for about a quarter of a second of the shutdown.
- **The shells are drawn** from the muzzle but fly where they always flew; the two lines meet 2.2 m out.
- My frame dumps reached 5.4 GB before I deleted them, over the 2 GB rule. The takes left are 64 MB.

## Images
2 of 6.
