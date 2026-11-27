# n32-g05a1 (ground lane, item 3, SHORT): the yard rounds table, HEAD vs --foe-moves=legacy

Builder in `C:\Users\kazda\kiro\gtai-wt\n23-controls` (branch `n32-ground`). Read `AGENTS.md` first. **Start your commit by 02:44; END by 02:53 local time whatever state** (if the hook still runs at 02:53, report that and END; never kill it, never skip it).

The foes patch (yard patrol FIGHT/TRAVEL) is applied in `9be868705`; notes `evidence/n31/foes/prologue_moves.md` section "Rounds per band" (read it: bands <4 / 4-8.8 / >8.8 m, 5 seeds 7, 3, 11, 21, 42).

1. Restore the probe: `git show c72106a2e:project/dev/foes_n31/yard_rounds.gd > project/dev/ground_n32/yard_rounds.gd` (fix any `class_name` clash and its header comment to say n32 ground copy). Make its `.uid` with a Godot `--import` through the repo tools. The new lane dir raises the debt metric: `node tools/debt/debt.mjs --update --accept-regression="dev/ground_n32 probes for n32 ground"`.
2. `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ground`; lane lock `build/n31-godot.lock` (create exclusively with `g05a1 <pid>`, remove after; if create fails STOP). Run `node tools/dev/run.mjs res://dev/ground_n32/yard_rounds.gd --out=<abs>/build/n32/g05/rounds_head.json` and again with `--foe-moves=legacy` to `rounds_legacy.json`.
3. Write `evidence/n32-ground/g05_rounds.md`: a table per seed, legacy | HEAD, rounds in each band and total, plus the dev verdict lines. Bar from the owner's item: **HEAD rounds inside 4 m = 0 on every seed**. Say plainly whether it holds.
4. `node tools/gate/quick.mjs` (it may fail compiling prologue scripts in isolation, a known tool limit: note it and go on if the failure is only that); commit per path the probe + `.uid` + `tools/debt/baseline.json` + the md: `n32 ground g05a1: yard rounds table legacy | HEAD (probe restored from foes n31 into dev/ground_n32)`. No `git add -A/./-u`, no stash, no amend, no rebase.
5. Report the table and the commit, then END. Allowlist: `project/dev/ground_n32/**`, `tools/debt/baseline.json` (through the tool), `evidence/n32-ground/g05_*`, `build/n32/g05/**`. Anything else: stop and report a NEED. No scenario runs, no pin changes.
