# JOURNAL lane foes, run n33 (2026-11-27 10:40 -> 2026-11-28 10:35)

Branch `n33-foes`, worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, base `int-n32` = `e4927ff3c`.
Evidence: `evidence/n33/foes/`. Briefs: `evidence/briefs/`. Films: `C:\Users\kazda\kiro\gtai-masters\n33\foes\`.

## Session 1 (10:36-)

- 10:36 MILESTONE start. No JOURNAL from earlier; tree clean at e4927ff3c. Astra lock: none, no calls yet. Fight lane has no JOURNAL yet (no NEED foes).
- 10:38 read n32-foes / n32-ground REPORTs, decisions tail. Facts checked: gauntlet roster tiers (gauntlet.json tier_map) = patrol_cop, contractor (t1, w1), riot_cop (t2, w3), swat, robot_thug (t3, w6), robot_gunner (t4, w9); war_machine is the w5 boss; roster_exclude warden + Mulroney. shield_robot, rocket_trooper, sentry_turret never appear in gauntlet waves -> they get the n22 `foe_duel` lab (pit, `--enemy=<id>`) for their measure.
- DECISION foes n33 item 1 measure: per-kind behaviour is read from the sim's own plan state per living foe tick (not from motion where a state exists), gauntlet 20 seeds average bot for the gauntlet kinds, the pit duel for the rest; blind test = 4 s dot clips (top-down, 32 px/m, sprite -> neutral dot, fire flashes kept, tells not), judged by a fresh sub-agent that gets only the kinds' names and one-line "what it is".

QUEUE: 1 kinds (measure -> blind test -> signatures one kind per call: patrol cover-pop, swat pairs, riot wall, thug charge, gunner plant, contractor, shield screen, rocket punish, warden, Mulroney) | 2 tells + narrow claw + sidestep take | 3 cop diagonals walk + down film | 4 silhouette test | 5 cover/shooters finish + mutate pins.
- 10:40 BUILDER RUNNING b1-kind-probe (opus) since 10:40: per-kind probe + kinds.mjs + base 20 seeds, brief `evidence/briefs/b1-kind-probe.md`.
- 10:41 ASTRA RUNNING a1-dot-clips since 10:41 (pid 67388): dot-clip renderer + scorer, brief `evidence/briefs/a1-dot-clips.md`, out `gtai-n33/logs/foes/a1-dot-clips.out`.
- 10:44 DECISION foes n33 order: art rounds (claw item 2, cop diagonals item 3) run in the parallel builder slot beside item 1, because image rounds are long wall-clock work that does not touch item 1's files; their in-play takes and ship decisions still follow item 1's order of evidence.
- 10:44 BUILDER RUNNING b2-claw-art (opus) since 10:44: thug claw strike redrawn as a forward thrust, drawn half-width, lab if time; brief `evidence/briefs/b2-claw-art.md`. IMAGES 0/120 (b2 cap 12).
