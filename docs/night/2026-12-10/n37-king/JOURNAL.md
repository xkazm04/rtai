# n37 lane KING: journal

Builder: Claude (Fable 5.2), alone, 2026-12-10 21:59 -> 2026-12-11 10:00. Slot `gtai-wt/n37-king`, branch `n37-king`,
base `df26dcc87`. Brief: `gtai-n37/briefs/common.md` + `king.md`. Takes: `gtai-masters/n37/king/`.

## How to resume (read this first if the context was summarised)
- Tools of this lane, all in this folder: `film.sh` (one take: probe.json, stills, mp4, through the dev entry
  `project/dev/n37_king/king_film.gd`), `sheet.sh` (contact sheet of consecutive stills), `ground.mjs` (the
  grounding number from a probe.json), `snap.sh` (mirror the tree to `build/snap` so `tools/bosses/numbers.mjs`
  can run THERE in the background while the tree is edited: run numbers with cwd `build/snap`).
- NEVER run numbers from the live tree while editing: each fight loads the scripts as they stand (the first
  exploit baseline was thrown away for that).
- The clock in this shell: `date`. Fights are ~1.5 min each headless (contended).
- One heavy job at a time, always `source C:/Users/kazda/kiro/gtai-cap/gov/env.sh`.

## 21:59 start, reading, baseline
- Read both briefs, king.md, brain.md, feel.md, King's code and rows.
- Baseline `n37-base` (duel flags on, seeds 1-3): duel 3/3, 54.1 s, taken 17.2, 0 deaths; humanduel 3/3, 66.1 s,
  taken 152.1, 3 deaths. Identical to feel.md's "after" row (the sim is deterministic). Exploit styles: see below.
- Filmed the on-foot fight at the base (`build/n37/base-p2-stills`, sheets in gtai-masters). What I saw:
  1. His card is ONE drawing per facing. In the 16 m/s dash, the 15 m/s charge and the slam's 6 m leap he stands
     bolt upright and translates: no lean, no hop, no dust. This is the owner's "flying over the floor".
  2. Speed pops: 0 -> 16 m/s in one tick and back (81 pops a minute over 4 m/s per tick).
  3. Rivet's blade shoves him ~1 m per third hit (15 m/s decaying), also in his own tells, and his legs play
     the WALK cycle while he is shoved.
  4. At 16 m/s the walk rows turn ~8 cycles a second (a blur).
- Exploit baseline (run from `build/snap` at the base): orbit 3/3 148.7 s taken 54.0, 0 deaths; hug 3/3 172.8 s taken
  273.3, 6 deaths; kite 3/3 153.3 s taken 133.3. All in `evidence/bosses/n37-base-king.json`.
- Not mine, noted once: `node tools/godot/check.mjs res://features/bosses/king/king_legs_card.gd` (any single King
  file) FAILS on the base too (a class-cycle load order: melee_lethal's static initializer). `quick.mjs` therefore
  reports FAIL for King files with the engine on; `quick.mjs --no-godot` plus the unit run is what I gate on.

## Cycle 1 (22:10 - 23:10): he pushes off the street (grounding on foot)
- Sim: `king_stride.gd` + `king.json stride` (accel 70, brake 55, arrive floor 4): velocity kept between ticks, a
  planting step into a tracking tell, a 1 m stumble after the charge. Flag off: no stride block is read and
  `KingMoves.write_state` writes the old 8 bytes (test).
- Render: `king_motion.gd` (modes STAND/WALK/BOUND/SKID/HOP, lean and squash springs, hop arcs),
  `king_footing.gd` (lays it on the rig's torso about the ground point, publishes the lift to the contact
  shadow), `king_ground_fx.gd` (dust, scuffs), legs row forced through `KingLegsCard.META_FORCE`.
- Grounding number (`ground.mjs`, seed 1, 19 s from the step-down): ungrounded 0.641 -> 0.093
  (shove 196/196 -> 29/191 unexplained ticks, run 87/87 -> 8/99, leap 106/106 -> 6/148); pops 81.9 -> 69.8 a minute
  (what is left is Rivet's shove, a 15 m/s kick, and the charge's start).
- By eye (`gtai-masters/n37/king/c1-grounding/`): the charge and the dash now read as a heavy run: a 15 degree lean,
  dust behind each footfall, a stumble. The slam's hop is small when Rivet stands in his face (0.45 of the arc,
  ~10 px at 32 px/m); the tell still has no raised-plates drama on the card. The shove reads as a skid.
- Not better / open: the pose itself never changes (one drawing); the slam tell; no sound for footfalls.
- Tests: test_king_stride (7), test_king_motion (9); `run_unit --changed` 164 passed; scenarios --changed 5 passed.
- Next: cycle 2, the throne-car (it translates toward Rivet whatever its heading and snaps its nose at every
  tell: verified in `KingMoves.brain_step` + `BossTurn.track`).

## Cycle 2 (23:05 - 23:40): the throne-car drives on its wheels
- Premise checked in code: `KingMoves.brain_step` let the mover translate the car at Rivet (crabbing), and
  `BossTurn.track` snapped the car's facing to the aim at every tell (the procession has no `turn_dps`).
- Sim: `king_car_drive.gd` (heading, speed, grip, reverse), `KingMoves._drive/_car_tick`, `KingBeats.car_dir`
  now the drive's heading; riders and the depth box follow it. Shared: `brain/boss_brain_moves.gd` `hold` (3 lines,
  identical to n37-kronk's). Also on foot: no tell above 8 m/s (`KingStride.RUN_MPS`).
- Render: `king_car_sway.gd` (squat, dive, roll, idle shake, tyre dust and marks), `KingCarWalls.sway/roof_lift`.
- By eye (`gtai-masters/n37/king/c2-car/`): the spin leaves a black circle on the street and the car turns
  through its headings instead of popping; side-on drives show dust and dotted marks. The sway is small at
  32 px/m (up to 7 px) and I could not judge it from sheets alone.
- Seen, for cycle 3: the reaction rows are not phase-bound: King throws `press_jab` (a 3.8 m cone of his
  plate) from the THRONE in the car phase (ticks 253, 665 of the take). brain.md says "current phase", the
  code (`BossReactions.take`) takes any row.
- Tests: test_king_car_drive (10). run_unit --changed 950 passed; scenarios --changed 6 passed.

## Cycle 3 (23:18 - 23:35): strings, breaths, memory, phase reactions
- Premise: baseline humanduel picks on foot were 79 of 89 jab / jab_b / slam (evidence n37-base-king.json).
- Built: `press_crush` row + follows; `king_rhythm.gd`, `king_memory.gd`, `king_wits.gd`; `KingDuel.enter` always
  hands the fight a COPY of the phase's brain block (a breath mutates its gap_s); king.json rhythm / memory /
  phases.*.brain.reactions / phases.on_foot.rhythm; schema.
- Probe (seed 1, from the step-down): picks now royal_charge, crush, slam, sweep, jab, crush, jab_b, slam, ...;
  gaps 56 (chain) to 176 ticks (breath) instead of an even stream.
- Tests: test_king_wits (9). run_unit --changed 1124 passed (bosses.json reaches every boss's tests).
- Numbers: see the table in the next entry (c2 measured while this was built; c3 after the commit).
