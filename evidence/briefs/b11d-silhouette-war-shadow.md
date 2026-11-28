# Brief b11d (foes n33, item 4): the war machine's contact rings out of the silhouette pack

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md`. Hard stop **02:28** local time (`date`): everything committed by then, then report and END. Pathspec commits
(`git commit -m "..." -- <paths>`, message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never
`--no-verify`; a new file: `git add -- <path>` only). No stash, amend, rebase, `add -A/./-u`, `add -N`, reset, `checkout --`.
Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot of yours at a
time (Astra holds the other); free only a PID you started.

## Why

`GTAI_CAST_CARD_SHADOW=0` (`project/dev/cast/cast_lineup.gd`, `_card_shadows()`) hides every `CardContactShadow`, but the
war machine card (`project/features/combat/squad/foe_war_card_view.gd:13,84,136-138`) draws its own contact rings in a
plain `_shadow` Node2D, so in `evidence/n33/foes/item4/base2/judge_sheet.png` the war machine still stands on a black
ellipse (a judge named it a turret by that base).

## Do

1. In `cast_lineup.gd` only (dev; it is at 200 lines now: up to 210 is allowed, prefer the shortest form; do not edit the war card): under the same env, also hide the war card's
   rings. Read line 84: `_shadow.visible = ViewMode.shared().cast_k > 0.0` runs every frame, so either set
   `ViewMode.shared().cast_k` to 0 for the render under the env (restore it after; check what else reads `cast_k` and say
   so), or set `modulate.a = 0` on the war card's `_shadow` child (it is the first `Node2D` child added with
   `show_behind_parent`; find it robustly, not by index alone). `node tools/godot/check.mjs` on the file; the debt ratchet
   may need `node tools/debt/debt.mjs --update --accept-regression="n33 foes b11d war rings"` with
   `tools/debt/baseline.json` in the same commit. Commit.
2. Render the 32 px/m lineup with the env (as b11c did: `build/n33/run_lineup.mjs`) into `build/n33/silhouette/base3/` and
   read it: no ellipse under any robot; heights unchanged against base2.
3. Pack into `evidence/n33/foes/item4/base3/` with `--seed=33` (same as base and base2) and the same `--shadowless` list.
   Check the judge sheet decodes and its size only: **do not judge it**. Commit `evidence/n33/foes/item4/base3/**`.

## Owned files

`project/dev/cast/cast_lineup.gd`, `tools/debt/baseline.json` (through the tool), `evidence/n33/foes/item4/base3/**`,
`build/**`. Everything else is forbidden (Astra edits `project/features/combat/squad/**`, `project/dev/foes_n33/**`,
tests, `docs/decisions.md`). Any other path: stop and report a NEED.

## End

Report: commits, how the rings were hidden (and what else reads `cast_k` if you used it), the sheet path, the pack files.
END.
