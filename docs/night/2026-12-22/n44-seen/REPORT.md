# n44 seen: report

`--seen-n44` (default off, render only). Branch `n44-seen`.

## How it looks now against main

- Whatever stands in front of Rivet, you see him through it as himself: brown body, striped collar,
  ink lines, paper edge. Behind Krump's canopy, a crate stack, a cop, a wall, a roof, Tonnage's ghost.
- Main in the same frames shows a helmet, a scrap of orange, or a black sliver of ink beside him.
- In the open the picture stays as it was, bar a shade on his paper edge. No ring, arrow or glow.

## Prediction, and whether it held

Predicted: at least half of him shows in about 100 % of frames in all five fights, a stranger can
point at him in every still, and nobody notices a rule. **The first two held. The third did not:**
three of four blind readers saw crate boards through him and called it a fault. I raised the fill
from 55 % to 70 % for that; I did not run a new blind reading at 70 %.

## What landed

- `5e088ba4e` Rivet's drawn figure is printed once more over everything on the actors canvas: ink,
  collar and paper edge in full, flat fills thinner. It rests while he holds a man in the claw, so
  the finisher's victim is not painted over.
- `2bb15229e` He keeps his brown behind crates (fill 70 %), and a meter that is fair to main.

**The rival that lost:** an ink figure only where he is covered. It needs a copy of the screen,
guesses wrong where the cover is as brown as he is, and split him into two half figures.
**Reverted:** nothing.

## See it

`node tools/dev/run.mjs project/dev/arena/arena.tscn --windowed -- --boss=krump --boss-brain=on --duel-kit=on --stance=on --seen-n44=on`

Takes: `C:\Users\kazda\kiro\gtai-masters\n44\seen\` (three before/after clips, five pairs of stills).

## Measurements

Main -> flag on, both arms drawn from the same frozen frame, every 12 ticks. Main's own ink capsule
counts as a mark. Taken at 55 % fill. Bosses: arena default seed, ticks 120-1800.

| run | frames | half seen or marked | 80 % | mean | worst frame |
|---|---|---|---|---|---|
| gauntlet seed 1, waves 2-3 | 157 | 98.1 -> 100 | 96.2 -> 100 | .950 -> .995 | .46 -> .94 |
| Torque | 140 | 97.1 -> 100 | 88.6 -> 100 | .882 -> .998 | .04 -> .99 |
| Krump | 135 | 97.0 -> 100 | 87.4 -> 100 | .870 -> .997 | .00 -> .92 |
| King | 140 | 100 -> 100 | 96.4 -> 100 | .914 -> .997 | .50 -> .99 |
| Kronk | 140 | 100 -> 100 | 93.6 -> 100 | .907 -> .998 | .67 -> .99 |

So on main he is more than half hidden in 0 to 3 frames of a hundred. This fixes moments, not the
whole fight.

Blind reading, the 12 moments where main shows least of him, unlabelled and off-centre, two helpers
(24 looks): **found 9 of 12 on main, 12 of 12 with the flag; ease 2.0 -> 3.7 of 5.** These are the
worst moments, picked for it, not a sample of play.

Also looked at: gauntlet seed 11 and rain seed 7 (80 % seen 89.1 -> 99.4), quest 1 start, a city
fight on foot, a police chase, behind a building.

**A mistake I made and fixed:** my first "before" pictures left out main's ink capsules, so main
looked worse than it is. Numbers, stills and the blind reading were all redone; the result moved by
a point at most. The video clips were right from the start. The gauntlet 11, rain, quest and chase
figures are from the old meter and count only what is visible on main, not its capsule.

## Shared edits

One hook or a few lines each, all inert with the flag off:
`rig_cast_shadows.gd` (attach), `prop_occlusion.gd`, `kronk_xray.gd`, `city_occlusion.gd` (leave out
Rivet's capsule), `rivet_half_sheet.gd` and `rivet_sole_sheet.gd` (`mirror`), `motion_rig_pose.gd`
(`placed`), `render_layers.json` (band `hero_over`), `core/render/README.md`.

Digests moved: none (`city_replay`, `moves_replay`, `replay_60s` pass).

- **Lint:** all 23 checks pass (full run, on the final code).
- **Unit** `--changed=int-n44`: 4510 passed, 0 failed, 2 skipped. After it only the dev meter
  `project/dev/seen/seen_meter.gd` changed.
- **Scenarios** `--changed=int-n44`: all 44 pass, but not in one run. The single run hit the runner's
  25-minute limit on the busy machine after 11, all green; the other 33 ran in two parts (25 and 8).
- Debt accepted: the dev meter (`project/dev/seen`, 273 lines, kept until 2027-01-31).

## Calls for the owner

1. **Turn it on by default?** Recommended: yes. It is render only and quiet in the open.
2. **Behind a crate he can read as on top of it.** That is the price of seeing him as himself.
   Recommended: keep it; the other choice is main's black mark.

## Still weak

- While he holds a man in the claw the print rests, so there he is as covered as on main (worst 43 %).
- A foe's arm in front of him keeps only 30 % of itself over his figure. I saw no attack become
  unreadable in the seed 11 fight, but I looked at that at 55 %, in stills.
- Explosions, muzzle flashes, sparks, damage numbers and health bars still draw over him.
- The straight top-down view (`--view=top`) draws him in parts and does not get the print.
- Reduced motion was not run; nothing in this moves by itself.
- The other lanes were checked for merge conflicts at about 11:13 (none) and their drawing code was
  read; the lanes were not played together.
- Seen on main too, not mine: a dumpster drawn over Krump for a few frames (Krump take, 0.7 s).
