# n45 wanted-sign: report

`--wanted-sign-n45`, off by default, drawing only. Branch `n45-wanted-sign`, cut from `int-n45` at bb6e2a262.

## How it is now against before
- **Before:** at wanted 3 with police cars on him the picture said "$0" and "unarmed". **Now** a small paper hangs top left in free roam: WANTED and three
  signs, police blue for each level. It drops in when he is wanted, nods once at each change while the sign that came or went swells, and leaves when it is over.
- While no police see him, the paper goes thin and the signs stay readable: that is the time in which the level cools.
- **Also done:** (a) the panel of the four souls sinks for a boss under it; (b) damage flies off as 5 and 24, not 0.5 and 2.4.

## What I expected, and whether it held
- That mending `HudView._top_left` would do: **no.** In free roam `HudFeed.fill` also stops early, because there is no quest, so the level never reaches the HUD.
  The paper is a node of its own that asks the city's police; `HudView` is unchanged.
- That the game knows "nobody sees him": **yes**, `CityHeat.seen`, every tick. Nothing was invented.
- That thinning the whole paper is enough: **no.** At 45 % the word was lost on the roofs. Now only the paper thins (45 %), word and signs stay at 80 %.

## Earlier work found and used
n8-hud (paper, signs, the corner), `n45-card-steady` (`HudSeeCalm`: gives way to drawn bodies, without flicker), `n45-bar-clear` (its rule, unchanged, moves the
souls' panel), `n45-look-whole` numbers 4, 15 and 22.

## See it
`node tools/dev/run.mjs project/dev/n40_roam/roam_probe.tscn --windowed -- --seed=1 --roam-take=chase --roam-seconds=30 --wanted-sign-n45=on`

Takes in `C:/Users/kazda/kiro/gtai-masters/n45/wanted-sign/` with `frames.json`: chase, souls and numbers, each off and on from the same seed and tick, with a pair still.

## Measured
| | seed | off | on |
|---|---|---|---|
| Chase by car, wanted 1, 2, 3, 2, 1, none: state hash each second, 20 s | 5 | 21 hashes | the same 21 |
| Damage in the same burst (gauntlet, machine pistol) | 11 | 0.5, 0.5 | 5, 5 |
| King on his car at the panel, tick 2620 | 2 | car under the panel | car clear but for its lowest edge |

- **The levels of the car chase are set by a script** (`--wanted-at`, new in `city_frames`), so that 10 s show all of them. On foot (seed 1, normal start) the level rose from 2 to 3 by itself.
- Stills with souls, health card, money and signs together at 1280x720 and 1920x1080: nothing overlaps. They were taken before (b), so a hit still reads "1" there; it is "10" in `foot_on.mp4`.
- Filmed in a normal start and with `--n45=on`. No frame time was measured.

## State
- **Lint:** all 24 checks pass. Two debt lines accepted, both for `--wanted-at` in `project/dev/bench/city_frames.gd` (now 211 lines).
- **Unit:** the files beside the change and `test_crowd_readback`: all pass, 0 failed; 12 new tests in `test_hud_wanted` and `test_boss_souls_clear`.
- **Scenarios:** `city_chase`, `rivet_city_melee`, `quest_collect_call`, `quest1_input`: 4 passed. The full suites were not run.
- **Quest 1's picture was not filmed.** That it is unchanged rests on the code: only `RoamWorld` mounts the paper, the panel sinks only without a city view, whole
  numbers must be asked for and neither quest 1 nor the prologue asks. Tests hold the first and the last.
- No image was generated.

## Written outside `features/hud`
- `project/boot/roam_world.gd` (mounts the paper), `project/features/bosses/boss_souls_clear.gd` (new) with three lines in `boss_view.gd`, one line in `project/features/souls/ghost_form_hud.gd`.
- `project/dev/bench/city_frames.gd`, one text in `project/data/loc/en.po`, `docs/decisions.md`, `tools/debt/accepted.jsonl`, and the row in `launch_flags.json` (the common brief said it was there; it was not).

## What a player will not notice
- The souls' panel: look-whole saw the fault once in all its films. I did not count how often it happens.

## Found, not mine
- In a normal start the money paper goes almost invisible when officers' feet come near it (`foot_on.mp4`, first second, tick ~520): the old rule of the top corners, `HudSee`, which card-steady replaced only for the health card.
- `node tools/dev/run.mjs project/dev/bench/city_frames.tscn` ends with "FAIL ... unknown arg" for the scene's own flags, also the old ones such as `--drive`, although the run is good (exit 0, no script error).

## What the owner has to decide
- Turn it on? **I recommend yes.**
- The word: free roam says WANTED, quest 1 says HEAT over the same signs. I recommend WANTED in both; quest 1 was not mine to touch.

## Still weak
- I judged stills and sheets of the films, not the game at the stick. The paper has not been seen going by itself after a real escape: that takes 20 s a level.
- Cars do not count as bodies: one that drives under the paper is covered.
- While the souls' panel is down, its key numbers and the Madness bar are out of the picture. It goes by a box round the boss, so it also sinks when he only stands beside it.
- The shooting range keeps the half points; it mounts the numbers its own way.
