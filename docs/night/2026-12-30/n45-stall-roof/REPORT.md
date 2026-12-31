# n45 stall-roof: report

## How it is now against before (`--stall-roof-n45=on`, off by default, the gauntlet street only)
1. An officer or robot behind a stall, dumpster, drum stack or planter is behind it: its lines run over him, his hat and gun show
   over the edge. Before, he stood on its roof.
2. What is covered shows through at half strength, so an aim from behind cover can still be read.
3. The market's two pale rectangles in the road have a kerb. Before, they lay there like paper.

**Survival is not mended.** It has the same fault; its files are not mine. Rivet himself looks as before (see "Still weak").

## What I expected, and whether it held
The brief's guess was that throws and falls end inside the solid square. **Wrong.** In 35 fights nobody's feet were ever inside a piece:
no living foe, no dead one, not Rivet; nobody was thrown, knocked or born into one. So I changed nothing about throws, births or falls.
It is drawing alone: the street's furniture is painted on the floor, under everybody, and its picture reaches up past its solid box.

## The count
Ticks with the feet behind a piece and under its drawn top, that is, painted on the roof. Average bot, wave 5 on.

| | fights | ticks | inside a piece | foes on a roof | dead on a roof | Rivet on a roof |
|---|---|---|---|---|---|---|
| Street, seeds 300-319 | 20 | 55345 | **0** | 4454 | 2312 | 527 |
| Survival, seeds 300-304 | 5 | 12697 | **0** | 187 | 0 | 95 |
| Street, new, seeds 320-329, 1800 ticks each | 10 | 16053 | **0** | 1473 | 430 | 207 |

These are places, and the switch does not move anybody, so they are the same off and on. What changes is who is on top. Asked of the
drawn figures, every frame, 3000 ticks a fight:

| | behind and painted over it | behind and covered |
|---|---|---|
| seed 307, off -> on | 351 -> **0** | 0 -> 351 |
| seed 311, off -> on | 85 -> **0** | 0 -> 85 |

**Only two seeds were counted this way** (none of the ten new ones): the shared machine needed 130 s a run. No dead body lay behind a
piece in those two, and nobody stood close *in front* of one, so "in front stays in front" rests on `PropOcclusion`'s rule and
its own test, not on a count of mine. The covering strength was lowered to 0.5 after this count; the order rule was not touched.

## Two ways, same seed and tick
- **The arenas' way** (`PropOcclusion`: draw the piece again over him, with an ink figure). Lost twice: up there one ink a pixel is
  printed, so a grey dumpster turned black whenever somebody walked behind it; and the ink figure was a black lump (`tried_ink_figure.png`).
- **Kept:** the printed street is copied before any body is drawn and laid back over him, as the city does with its houses.
- Strength: 1.0 and 0.62 hid a rifleman who was aiming from behind the drums. 0.5 does not.

## Earlier work found and used
`PropOcclusion` and `RigDepthSort` (view lab), `CityOcclusion` (n8: the copied street), `RivetSeen` (n44: thin instead of hide),
look-whole's numbers 12 and 33, draw-order (cars only), unseen-blow (how to play whole fights without a picture).

## Landed / taken back
- Landed: `GauntletPropFront` with its small shader, the kerb, the counter and film scene in `project/dev/stall_roof/`, 4 tests.
- Taken back: the redrawn card, the ink figure.

## See it
`node tools/dev/run.mjs project/dev/stall_roof/roof_look.tscn --windowed --fixed-fps=60 --seed=307 --bot=average --pick-view --pick-hold=0 --stall-roof-n45=on`
(the food stall from tick 1563). Takes: `C:/Users/kazda/kiro/gtai-masters/n45/stall-roof/`, three film pairs of the same seed, tick and
camera (one of 8 s), one pair of the kerb, one take with `--n45=on`.

## State of the checks
- Lint: full, all 24 checks passed in the commit hook.
- Unit: 32 passed, 0 failed: my own file, `test_prop_occlusion`, `test_gauntlet_floor_blocks`, `test_gauntlet_block_ahead`,
  `test_gauntlet_dressing`, `test_prop_lying`, `test_gauntlet_flags`, `test_crowd_readback`.
- Scenarios: `street_wave`, `moves_street` passed. Full suites not run, as the rules ask.
- Same hashes: ten new seeds off and on; seeds 300 to 303, off, first against last version of this piece.
- **Frame time not measured.** While somebody is behind a piece the frame costs one more copy of the picture, as in the city.

## Outside my own folders
`project/features/arena/prop_occlusion.gd` (one small function, so that the street can give its own outline; the arenas do as before),
one row in the flag table, `docs/decisions.md`, 5 lines in `tools/debt/accepted.jsonl`.

## Found, not mine
- **Survival, the same fault:** `project/dev/survival/survival.gd`, `_open_view`, never mounts an occluder. `PropOcclusion.for_view(view)`
  after `add_child(view)` would give the right order, but with the two faults above (not run by me). Better: a sibling of `GauntletPropFront`
  that takes its rectangles from `ArenaPropCards.stand_rect`.
- The boss arenas probably show the same black lump for a hidden man; I saw it only on the street.

## For the owner
On by default? I recommend yes: it is drawing only, and the fault is in most street fights. What it costs: a foe behind cover is
harder to see than one on its roof. That is one number, `COVER`.

## Still weak
- **Rivet** behind a stall still shows strongly over its roof: `RivetSeen` prints him over everything, which the owner chose in n44.
- A player will not notice it at the bench, the planter or the small market stalls: their pictures hardly reach past their boxes.
- A foe close behind the drum stack has no part of him in the clear but his gun.
