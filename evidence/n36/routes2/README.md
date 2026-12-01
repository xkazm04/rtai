# n36 routes2: the war machine's last deaths (W1, W2) and the matrix framing (W3)

`scores.json` is the register-ready matrix for the five robot rows (`weapon/kind -> {hit, reaction, death}`, 0-3, 64 px/m,
tilt 70, seed 1, scored by eye). It is `evidence/n36/routes/scores.json` with the death cells re-judged on the new framing
(`after/`: W3 framing, W1 `--war-saw-pop` and W2 `--war-overload` on). **hit and reaction are carried from n35 (not re-judged).**
`scores_after.json` is the same map, written where the matrix tool keeps its labelled scores.

Death 2 -> 3: chainsaw, katana on robot_thug and robot_gunner, claw on robot_gunner and war_machine. In the old framing the
victim stood straight right of Rivet at 1.15 m, so his drawn body filled the space behind it, and the cut halves slid out of
the 3 m crop. The new framing stands a lethal melee victim 40 degrees round toward the camera at the same reach, with Rivet
aiming at it. The crop now measures the robot death's own drawn parts, so it widens to keep the halves. electro_baton/war_machine
also goes from 2 to 3 because of W2: the war machine has its own overload instead of the standard power-down. Still 2:
hand_cannon/war_machine, where the blunt death reads like the pierce topple. That is a death-art call, not framing. Mean death
2.89 -> 2.99 over 70 cells, and no cell is under 2.

The run's revision header says `f574ac774`. The working tree also had the W1/W2 default flip and the overload's smoke/sag
values, committed right after the run. Strips and sheets are in
`C:\Users\kazda\kiro\gtai-masters\n36\routes2\matrix_after\` (too big for the repo).

Rebuild: `node tools/fight_n33/react_matrix.mjs --kinds=robot_thug,robot_gunner,sentry_turret,shield_robot,war_machine --ppm=64
--label=after --out=evidence/n36/routes2/after`. For the old framing add `--game-flags=--matrix-frame=line`. For the old deaths
add `--war-overload=off,--war-saw-pop=off`.
