# n43 halves: his legs keep running

Flag `--halves-n43`, off by default, view only. Head when the gates ran: ea8a7a207.

**Now against main**
- Rivet claws, reloads, swings a blade and takes a hit while his legs keep his stride. On main each of these freezes his legs and he slides (a reload on the run was not drawn at all).
- A gun fired on the run rocks his upper body back; main draws no kick there. Armed boots plant on the run.
- He keeps one size and one metal through an action. On main he swells by up to a quarter as he strikes.

**Prediction**: legs taken from his own run would make a running claw read as "he ran through him", and fresh eyes could not find the seam. The first half held, the second only in part. A reader who was given four unnamed claw sheets (mine and main's, both pitches) called both of mine running and both of main's sliding. He also named weak waists at the boss pitch: see Still weak.

**Landed** (branch `n43-halves`)
- 7a9b5076b legs run under a claw strike; the interface for claw
- bfc2f5359 reloads on running legs, gun kick on the run, armed boots plant
- c0e2264ca a hit rocks him without stopping his legs
- 4cb93d079 one metal for both halves
- 7cc0f5024 blades on running legs
- e15ab538c boots stay planted under a strike
- e9f49c3fa a shot on the run rocks him back whole
- 6793e30f7, 2912074af one size through an action, one size per facing
- 644771aaa whole legs in the street's step to the right
- 7841741bf the dash ghost runs too
- 63a30e284 an action keeps the size he started it at, standing or running
- 831a2f44c blade wind-ups no longer shrink him; the plasma sword stays bronze
- ea8a7a207 a loose scrap of boot removed; the course can start or stop him inside a strike
- 19b94e00a course only: the hit reaches him in every heading

**Rival that lost**: bending the strike's own legs with a mesh. The crotch tore, the hose stretched, and he still never took a step. It is kept in dev (`--rival`).
**Tried and dropped**: bending only the gun arm on the run (visor became a beak); a guard ring round the helmet (the barrel sheared); every action at his running size (a standing Rivet shrank; claw found it); the plasma-sword run's legs for the step to the right (a hole at the hips).

**See it**
`node tools/dev/run.mjs res://dev/rivet_motion/halves_course.tscn --windowed --act=claw,reload,hit:claw,fire:katana --view=tilt70,tilt --pair`
First main, then the flag. Takes and `frames.json`: `C:\Users\kazda\kiro\gtai-masters\n43\halves\`; start with `clip_run_p70_side_by_side.mp4`.

**Measured** (halves course, seed 1, same camera)

| | main | now |
|---|---|---|
| Different leg poses in one claw strike, 5 samples, mean of 8 facings, street / boss | 3.0 / 3.3 | 4.8 / 4.4 |
| Helmet width in a running claw strike against his run, street, by facing | 0.99 to 1.19 | 1.00 by construction |
| The same at the boss pitch | 1.04 to 1.26 | 1.00 by construction |
| Size change when he starts or stops walking inside a strike (unit test, 8 facings, 2 pitches) | not measured | under 0.2 % |

The pose count compares the outline of the lower body in the sheets, so an arm crossing it can count as a pose. The street widths are partly overlays judged by eye.

**Shared edits**
- `arena/arena_rigs.gd`: 1 line, tells the view which blow of the chain it is
- `characters/rivet_strip_warm.gd`: 2 lines, loads the cuts early
- `player/player_guard_view.gd`: 1 line, and `player/player_guard_pose.gd`: 5 lines, a heavy hit rides his legs at his size
- `player/player_motion_dash_view.gd`: 2 lines, the ghost copies both halves

n43-claw is merged in up to aed3b98b3. Decisions are in `docs/decisions.md`; my debt rises are signed in `tools/debt/accepted.jsonl`.

**Gates**
With `--changed=int-n43` on ea8a7a207:
- unit: 2014 passed, 0 failed, 0 skipped
- scenarios: 24 passed
- lint: all 23 checks pass
- digests and goldens: none moved

Hunt's round 5 ran the same commit with all ten lanes on, 21 runs, without a fault.

**Calls for the owner**
1. Turn it on? I recommend yes: the slide under every running action is gone at both pitches.
2. His stand, run and strikes are painted in different metals and at different sizes. I level them in code. I recommend repainting the bare stand to match the run when character art is next made; that would also end the colour jump below.

**Still weak**
- Boss pitch, running up-left: his torso tilts and juts behind his hips, so the waist looks badly joined.
- Boss pitch, running up-right: his legs are pinker than his torso. The run sheet is painted that way.
- Street, running straight up or down: the legs are foreshortened and can read as one leg. A small flap shows at the hip in some steps, also up-left.
- Street: if he starts walking inside a strike his metal turns redder at that moment. On main the same jump comes when the strike ends.
- A gun's boots still slide a little on the two down diagonals.
- Katana at the boss pitch: part of the drawn arc on the left strike is cut.
- The assault rifle has no running sheet at the boss pitch, so the gun floats over a bare run, as on main.
- Not looked at by me: the dash ghost in a take (unit test only), and the look with all ten lanes on. Hunt's run does not judge looks.
