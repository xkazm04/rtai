# RTAI n35, lane deaths: report (2026-12-01)

Branch `n35-deaths`, slot `gtai-wt/n35-deaths`, base `int-n35` `ddb2e38d5`. Builder: Claude sub-agent (Opus), about 290 min.
The builder could not write this file (the harness blocks sub-agent report writes); the director saved its final message here, condensed.
Commits `18eabaa06`, `6c8e75d29`, `e0e297118`, `35160b279`, `162b6f43b`, `be728f853`, `bf7c7e0b4`. Codex images 0 of 16.
Films/stills `C:\Users\kazda\kiro\gtai-masters\n35\deaths\` (`frames.json`); tables and scores `evidence/n35-deaths/matrix/`.

**In short:** every robot now dies its damage type's death, the three big blades have robot fatalities, the war machine has two real boss
finishes, and the electric shutdown folds the robot's own card. Robot death cells under 2 in the react matrix: 4 -> 0 of 70 (64 px/m).
`--robot-deaths` defaults on.

## What landed
- D1 a death per type, keyed on the type: pierce (rounds land one by one with holes and sparks, topples away from Rivet), slash (cut in two
  along the blow, top slides off), rend (head and arms torn off, ragged opening, oil, trunk slumps), plasma (white-hot rimmed hole that cools,
  molten blobs out the back, slumps), fire (amber flames, blackens, collapses, smoulders), blast (the card cut into six pieces thrown on arcs
  over a soot scorch), blunt (a dent, then a squashed heap, plates pop). 64 px/m: every type is its own death. 32 px/m: blast, blade cuts,
  plasma hole and fire read; pierce holes and the blunt dent are a few pixels (pierce reads as a topple, blunt as a heap).
- D2 blade fatalities on robots (thug, gunner, sentry, shield robot) appended to the three blade rows of `signature_kills.json`: katana cream
  streak and bright edge; plasma sword glowing amber seam with molten drips; chainsaw a held grind with spark fountain and chunks before the halves
  part. Reads at 64 px/m; at 32 the top half leaving reads, the seam is thin.
- D3 war machine: blast (three internal pops over 24 ticks, a bigger blow with a cream shock ring and double scorch); rend (five plates peeled,
  the tear, collapse, a large oil pool). Shown in the matrix only: no organic run killed it with a rocket or chainsaw.
- Electric shutdown fix: thug/gunner used to fold into grey rig parts and the shield robot/turret a vector plate (score 1 on all four); the
  shutdown now folds the robot's own drawn card.
- How: `DeathPipe.kill_robot(rig, dir, type)` still powers the rig down and names the death; a new `RobotDeaths` node copies the last drawn
  card, hides the live card and rig, plays the type death in their place. Render only: no sim state, no RNG; robot rows of `signature_kills.json`
  are never handed to the sim, so no digest or replay moved.

## Measurements (D4)
React matrix 14 weapons x 5 robots, 64 px/m, death scored by eye (fresh flag-off before capture matches n34's scores): before 4 of 70 under 2,
mean 1.94; after 0 of 70, mean 2.67. A full 32 px/m robot run (`after32_table.md`) and forced-blunt probes at 32 and 64 (no weapon is blunt yet).
Gauntlet take seed 1, expert bot, ticks 4050-6450 (40 s), 32 px/m, before over after (`e1_robots_32_before_over_after.mp4`): pierce on a gunner
and a thug, a claw cut on a sentry, fire on a sentry and a thug. The pierce topple and the burn read at play speed; holes, the cut seam and a
turret's burn are small, and Rivet often stands over the body. About 80 min lost on takes: the average bot dies at the wave-5 war machine before
any robot dies (seed 6, seed 1 + rocket); seed 1 + katana crashed at tick ~660; the headless census timeline differs from the windowed take.

## Checks
New tests `test_robot_death_type`, `test_robot_death_fx`, `test_robot_blade_fatality`, `test_robot_shutdown_card`. Full unit 5064 passed,
0 failed, 2 skipped; scenarios 68/68; quest 1, city sim and parity unmoved; lint passes (debt moved with `--accept-regression` for the two
flags, the matrix flag list and the new dev folder). Mutation: `robot_death_type.gd` 15/16; `robot_deaths.gd` 57.9 % -> 18/19 after tests.
No digests re-pinned. 5 DECISION lines (2026-12-01). Flags `--robot-deaths=on|off` (default on), `--robot-death-as=<type>` (dev probe).
Outside strict scope: `project/dev/fight_n33/matrix/react_matrix.gd` accepts the two flags; new dev probe `project/dev/deaths_n35/robot_kill_census.*`.

## What did not work
No organic take shows the war machine's rocket/chainsaw finish or a D2 blade fatality. At play scale pierce lands on a rotated copy of the
standing card, not the robot's drawn fall cells, so its ending looks much like the old fall. Robot wrecks still pop out on corpse decay.

## NEED director
- Lane types (`damage_types.gd`): map `stomp`, `stomp_wave`, `ram`, `deploy_tonnage` to blunt and `dent_blast` to blast (11 of 44 robot kills
  in the census were ghost moves that still play the power-down); check the map's `assault-rifle` key against the real weapon id.

## Calls for the owner
- Pierce: use the robot's drawn fall cells after the rounds land instead of tipping the standing card (needs fall-sheet access in the card views)?
- A blade kill on the war machine: its own fatality, or keep the type death (slash cut / plasma hole)?

## Next steps
A rocket / chainsaw take once the bot survives wave 5; fade robot wrecks with corpse decay; make pierce holes and the blunt dent read at 32 px/m.
