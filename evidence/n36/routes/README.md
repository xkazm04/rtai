# n36 routes: robot death cells per type (R3) and the war machine fatality (R2)

`scores.json` is the register-ready matrix for the five robot rows (`weapon/kind -> {hit, reaction, death}`, 0-3, 64 px/m, tilt 70,
seed 1, scored by eye): death scored fresh on `int-n36` (`28ab137b1`, `base/`, `scores_base.json`), overlaid by the three war machine
blade cells after R2 (`049783a48` + `--war-fatality=on`, `after/`, `scores_after.json`). **hit and reaction are carried from
`evidence/n35/register/scores_n35.json` (not re-judged in this lane).**

Death strips per kind: `C:\Users\kazda\kiro\gtai-masters\n36\routes\matrix_base\death_<kind>.png` (cells and sheets there too; too big
for the repo). Base: 70 cells, mean death 2.87, 0 under 2; scored 2: chainsaw and katana on the thug and the gunner (the halves part
behind Rivet in the matrix framing), claw on the gunner, and on the war machine claw (slash, hidden behind Rivet), electro baton (the
standard power-down: no electric death of its own) and hand cannon (blunt reads like the pierce topple). After R2: katana/war_machine
2 -> 3 (the core pop and cream ring read over Rivet); plasma_sword/war_machine 3 -> 3 (the plasma hole becomes the cut + pop);
chainsaw/war_machine 3 -> 3 (a held grind before the same rend finish).

Rebuild: `node tools/fight_n33/react_matrix.mjs --rev=<rev> --kinds=robot_thug,robot_gunner,sentry_turret,shield_robot,war_machine
--ppm=64 --label=base --out=evidence/n36/routes/base` (and `--weapons=katana,plasma_sword,chainsaw --kinds=war_machine
--game-flags=--war-fatality=on --label=after`).
