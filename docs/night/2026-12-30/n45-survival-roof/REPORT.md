# n45 survival-roof: report

## How it is now against before (`--stall-roof-n45=on`, off by default, now also in survival)
1. A foe behind the yard's dumpster or crates stands behind it: the lid hides his boots. Before, he stood on it.
2. A man killed at a wall lies at its foot. Before, he slid through and lay on top of it.
3. Nothing else moves: the state hashes are equal off and on.

## What I expected, and whether it held
- The street's covering would do for the yard: **yes**, but at the street's half strength one could hardly see it here. The yard's cards hide
  only boots and shins, so crates and dumpsters cover in full; the high near wall keeps the half strength.
- The dead man would need the same covering: **no**. Nearly all of him lay on the wall, so cutting him there would leave a head and a pool.
  He is no ordinary body either: he is the claw kill's own drawing, which slides up to 4.2 m along the blow and asks no wall.

## The count
Average bot, `--pick-view --pick-hold=0`, every drawn frame, body-frames. No dead body and no Rivet came behind a piece in these runs.

| | seed 3, 900 ticks, off -> on | seed 5, 1600 ticks, off -> on |
|---|---|---|
| Foe behind a piece, painted over it | 245 -> **0** | 145 -> **0** |
| Foe behind a piece, covered by it | 0 -> 245 | 0 -> 145 |
| Foe close in front of a piece, painted away | 0 -> 0 (of 22) | 0 -> 0 (of 19) |
| ... of those, while the piece is laid over somebody else | 0 | 4, all whole |
| Dead man with his middle on a wall | 400 -> **0** | 0 -> 0 |
| State hash | `0d15c76d84` both | `fafd5d5f64` both |

- **"In front stays whole" rests on 4 frames** in the yard: only then was a piece laid over one man while another stood before it.
- Seed 3 with `--n45=on`: the same numbers as with the one switch.
- **Street:** one fight, seed 307, 1800 ticks, on: behind and covered 133 foes and 16 Rivet, painted over 0. **Nobody stood in front of a
  piece in it, so the question whether he stays whole on the street is still without a count.** Two more seeds (311, 303) waited for the
  capture slot until my time was up and did not run; the command is `roof_look.tscn` with `--roof-end=2400 --roof-blind=on`.

## Earlier work found and used
stall-roof (`GauntletPropFront`, its shader and counter), `StreetDeadPlan.solid` (n9: how the street and the city keep a lying body off a
wall), no-boards' and body-jumps' way to find the drawing of a dead man, survival-look's film.

## Landed / taken back
- Landed: `SurvivalPropFront` (the covering, and the walls told to ordinary deaths), `SurvivalFallen` (a kill's body copy is held inside the
  yard by its ink), the counter for the yard `roof_yard`, 6 tests.
- Taken back: half strength on the yard's crates and dumpsters.
- **Not compared by me:** the arenas' covering on the yard's ground. stall-roof had it lose on the street (a grey dumpster printed black, the
  hidden man a black lump), and the yard has the same kind of dumpster under the same print. I took that result over.

## See it
`node tools/dev/run.mjs survival --windowed --seed=3 --bot=average --pick-view --pick-hold=0 --stall-roof-n45=on` (the kill at the wall about
tick 510, the dumpster from tick 576). Takes in `C:/Users/kazda/kiro/gtai-masters/n45/survival-roof/`: one film pair, two close pairs.

## State of the checks
- Lint: all 24 checks pass in the commit hook.
- Unit: 68 passed, 0 failed, eleven files with `test_crowd_readback`. Scenarios: `enemy_waves`, `street_wave` pass. Full suites not run.
- **Frame time not measured.** The covering costs one more copy of the picture while somebody is behind a piece, as on the street. The first
  time a kill's body comes near a wall or a piece its sheet is read back from the graphics card; n39 measured up to 25 ms for a big one.
  A dropped gun often reads the same sheet anyway, and the last one is kept.

## Outside my own folders
`project/features/gauntlet/gauntlet_prop_front.gd` (three small functions the yard can answer otherwise; the street as before),
`project/dev/survival/survival.gd` (3 lines), `project/dev/stall_roof/` (the judge is a file of its own now, used by street and yard), the
flag's note, `docs/decisions.md`, 3 debt lines, one line in `tools/tests/leak_allow.json` (InputMap, as the other survival tests).

## What a player will not notice
- The crates: the row laid lengthwise is drawn no higher than its own ground, so nobody was ever on its roof.
- The near wall: nobody stood behind it in the counted fights. It is covered by rule and test of its place, not seen on film.

## Found, not mine
- The boss arenas and the city very likely have the same fault with a claw kill at a wall: the slide is in `KillNewStyles.pose` and asks
  no wall. I read that in the code and did not film it.

## For the owner
Nothing new: the switch is stall-roof's. My recommendation is on, for both places.

## Still weak
- Only whole bodies are held. The halves of a blade kill and torn-off parts can still reach over a wall with their edges.
- The blood stays where the blow put it; at a wall it is at his head, not under him.
- A kill's body copy lying close *in front of* a piece while somebody stands behind it would be covered too. I did not see it happen.
