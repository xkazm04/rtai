# Brief b40 (foes n33, item 1): bring the flipped default back inside the waves 1-4 rail through the rocket's damage

Builder (Astra) in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 70 minutes after launch: report and END. Commit each finished part as soon as its checks
pass (first commit by 25 minutes in). Pathspec commits only (`git commit -m "..." -- <paths>`; a new file `git add -- <path>`;
message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`); never `--no-verify`, never `core.hooksPath`. No stash,
amend, rebase, `add -A/./-u`, `add -N`, reset, push. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`
and `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at
a time (a sub-agent may run one more in this tree: it touches only tests of `street_patrol_pose.gd` and evidence); free only a
PID you started; never `taskkill /IM` or `Stop-Process -Name`. Fix lint and format findings in your own edit and go on. The
pre-commit hook can take ~12 minutes on this machine: wait for it, never skip it.

## Why (numbers you can trust; do not re-derive)

The default flip (`a8114c6f7`: thug, riot, SWAT, gunner, contractor signatures on in the gauntlet) makes waves 1-4 harder
for the average bot: 75.50 HP against a base of 61.89 (20 seeds, rail = 115 % = 71.18 HP: MISS by 4.3). Round 3 of
`evidence/n33/foes/item1/flip/flip.md` found the cause is play, not a fault: rocket troopers (whose own signature is off)
live longer in the longer fights (8.7 -> 12.3 s) and fire 9.2 rockets a seed instead of 6.5; the full default landed 64
of 183 rockets for 516.75 HP (8.07 HP a hit) on the round-3 seeds. The owner's guard rail is +15 %. Foes owns enemy weapon
damage and cadence. The owner also said "AI is waiting to shoot too much", so the lever is the rocket's **damage, not its
cadence**: troopers keep firing as often, each rocket hurts less.

## Do

1. Confirm scope before any change: where does `enemies.json` `weapons.rocket` get read (grep), and which modes spawn a
   `rocket_trooper` (gauntlet; check `project/boot/**` quest 1 and prologue stages and the city). One line each in your
   evidence. If quest 1 or the prologue fire this weapon, STOP and report (a NEED director), do not change it.
2. Change `weapons.rocket.damage` 32 and `splash_damage` 20 by one factor k (start k = 0.75: 24 and 15). Update every unit
   test and scenario that pins those numbers (run `node tools/tests/run_unit.mjs --changed`, then the full unit suite once).
   Commit ("rocket damage k=<k> for the flip's waves 1-4 rail").
3. Rail at that commit: `node tools/gauntlet/kinds.mjs --rev=<the commit> --out=evidence/n33/foes/item1/flip/rail_rocket_k<k>
   --seeds=20 --waves=4` (read the tool header; it must be the same bot, picks and controls as round 3's rail). Report the
   waves 1-4 mean, sd, paired diff against the base per-seed numbers round 3 used (the 61.89 base: read where flip.md takes
   them), and the rocket launches, hits and HP (as round 3 counted them). Bar: mean <= 71.18 HP AND the rocket hit share
   within 3 points of the full default's 34.97 % (the troopers still aim as well).
4. If the bar misses, one more step at k = 0.65 (21 and 13, rounded half up), same commit pattern and the same run. If it
   passes at 0.75 do not run 0.65. Never go below 0.6.
5. Replays and digests: if a gauntlet replay / tape digest moves, re-pin it once in the same commit as the value, and
   append ONE line at the end of `docs/decisions.md`:
   `- [2026-11-28] DECISION foes n33 rocket damage: weapons.rocket damage 32 -> <d>, splash 20 -> <s> (k=<k>) so the flipped default's waves 1-4 rail passes (<mean> HP vs 71.18, base 61.89; rockets <launches>/<hits>/<HP>); cadence unchanged because the owner wants less waiting; digests re-pinned: <list or none>. Rejected: cadence, turning the SWAT pair off.`
   Quest 1's script, the native city sim and its parity digest must not move: run `node tools/tests/run_parity.mjs` once; if
   anything there moves, revert your value commit and report.
6. Append "Rail with rocket damage k" to `evidence/n33/foes/item1/flip/flip.md`: the table (k, mean, sd, paired diff, rocket
   launches / hits / HP / hit share), the verdict and one honest sentence on what a player feels differently (a rocket that
   lands takes about a quarter less, as often). Commit.

## Owned files

`project/data/tables/enemies.json` (the `weapons.rocket` damage and splash only), the tests / scenarios / digest pins that
the change forces (name each in the report), `docs/decisions.md` (one appended line), `evidence/n33/foes/item1/flip/**`,
`build/**`, `tools/debt/baseline.json` through the debt tool only. Forbidden: everything else, in particular
`project/features/combat/react/**`, `kills/**`, `decay/**`, `weapons.json`, `combat.json`, `project/boot/prologue/**`,
`project/dev/gauntlet/**` (except reading), `project/features/characters/street_patrol_pose.gd` and its tests (a sub-agent),
`evidence/n33/foes/item3/**`, `JOURNAL.md`, `REPORT.md`, other worktrees. Any other path: stop and report a NEED.

## End

Report: commits, the scope lines, the table + verdict, digests moved, parity line, what you could not do. END.
