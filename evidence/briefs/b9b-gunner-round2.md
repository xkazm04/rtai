# Brief b9b (foes n33, item 1): robot gunner round 2: walk less, damage back in band, 10 seeds, mutate

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`.
Read `AGENTS.md` first. Hard stop 60 minutes after launch: report and END. Commit each finished part as soon as its
checks pass, the first by 25 minutes in; pathspec commits (`git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`), never `--no-verify`, budget 15 min a hook. Before every
Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`. Fix lint and
format findings in your own edit and go on.

## Where it stands

`project/features/combat/squad/foe_sig_plant.gd` (`e4c7c2d88`, `90e119705`, `6748dedc3`), row `robot_gunner`
`signature` in `project/data/tables/enemies.json`; evidence `evidence/n33/foes/item1/sig_plant/sig_plant.md` (6 + 6
seeds): tell 17 % PASS, hold+tell+fire 44 % PASS, rel/s 0.60 PASS, **close+back 56 % MISS (bar <= 50)**, **dmg/min
3.57 vs 5.23 MISS (-32 %; band 3.92-6.54)**. `burst_damage_scale` 1.30 read 6.72, 1.05 read 3.57 (linear guess:
~1.18 hits 5.23). A gunner IN its lane already holds (`engages` -> `_recover` with no side step left); it walks
while out of lane: blind (`not e.sees`), beyond `attack_m` (18 m) or inside `danger_m` (3 m).

## Do

1. **Cause first (10 min, no code change):** from the existing `sig_plant/on/runs` (or one new probe seed), split the
   gunner's close+back ticks by why it was out of lane: blind / beyond attack_m / inside danger_m / in lane but moving
   (the side step). Write the split at the top of a new section "round 2" in `sig_plant.md`.
2. **The fix that the split names**, in `foe_sig_plant.gd` or the gunner row only. Candidates (pick by the split):
   beyond attack_m: plant from up to the accuracy's `far_m` (20) when it sees Rivet; blind: hold the last line and
   track instead of re-routing for `x` s; side step: shorter. Then `burst_damage_scale` so dmg/min lands in band
   (start 1.18).
3. **Measure:** `node tools/gauntlet/kinds.mjs --out=evidence/n33/foes/item1/sig_plant/on2 --seeds=10 --waves=10
   --game-flag=--foe-sig=robot_gunner`; none arm = base seeds 1-10 (`evidence/n33/foes/item1/sig_charge/none`,
   aggregated `none/kinds.md`). Bars, robot_gunner: tell >= 15 %, hold+tell+fire >= 45 %, close+back <= 50 %,
   rel/s >= 0.12, dmg/min 3.92-6.54 at the none arm's own value +-25 %, life p50 within +-30 %; bot damage paired diff
   and sd (pattern `sig_charge/sig_charge.md`). Append the table PASS/MISS as "round 2". Commit.
4. **Mutate:** `node tools/mutate/mutate.mjs --file=project/features/combat/squad/foe_sig_plant.gd --max=15
   --lines=<changed + the engages/step lines> --tests=<the plant tests (find them: grep FoeSigPlant tests/unit)>`;
   quote killed/(killed+survived); pin one survivor if time allows.

Acceptance: `tools/godot/check.mjs` clean, lint clean, `run_unit.mjs --changed` green, `--foe-sig=none` untouched
(the file only runs with the flag: say so, one seed byte-identical to `evidence/n33/foes/item1/base/runs/average-1.result.json`
if code outside the sig file moved).

## Owned files

`project/features/combat/squad/foe_sig_plant.gd`, the `robot_gunner` row of `enemies.json` (its `signature` and
`attack_m` only), the plant unit tests, `evidence/n33/foes/item1/sig_plant/**`, `build/**`. Forbidden: everything else
(`docs/decisions.md`: your decision line goes at the top of the round 2 section; JOURNAL, REPORT, `project/dev/gauntlet/**`,
react/kills/decay, other sig files, card views). No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: the cause split, commits, the round 2 table with PASS/MISS, mutate score, what you could not do. END.

## Addendum (21:14, director): Astra, after b22

You run on Astra after b15d (SWAT `run_k` in `foe_sig_row.gd`, `EnemyAgent.run_k`, the motor's `top` line) and b22
(rocket `still` signature) have committed. `git status --short`: if `foe_sig_row.gd`, `enemies.json`, the schema or
`foe_sig_plant.gd` are dirty, report a NEED and END. `e.run_k` is not yours: never write it for the gunner.

## Take (only if close+back and dmg/min both pass)

The highest-gunner-share wave both arms reach (pick from on2's results): `node tools/gauntlet/play_takes.mjs --seed=<s>
--wave=<n> --seconds=20 --follow=robot_gunner --left=flags:--foe-sig=none --right=flags:--foe-sig=robot_gunner
--out=C:/Users/kazda/kiro/gtai-masters/n33/foes --name=sig_plant_gunner2`. Find first the tick window where the followed
gunner plants and fires a burst, start there; ffprobe; Read 4 frames yourself in that window; check frame 0 and the last
show the followed gunner; one honest sentence: what a player sees right vs left; one `frames.json` row. Delete the raw avi.
Owned in addition: `C:/Users/kazda/kiro/gtai-masters/n33/foes/sig_plant_gunner2*` + its frames.json row.
