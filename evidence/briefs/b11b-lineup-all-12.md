# Brief b11b (foes n33, item 4): the lineup draws all 12 kinds; the silhouette pack at base

Builder in lane `foes`, run n33 of RTAI (Godot 4, internal id `gtai`). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`,
branch `n33-foes`. Read `AGENTS.md` first. Hard stop 50 minutes after launch: report and END; the lineup change committed by
25 minutes in, the pack by 45 (pathspec commits `git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; a hook can take 12 min). Before every Godot
run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; windowed runs
`--position 0,1440`; one Godot of yours at a time, through the repo tools (`tools/dev/run.mjs`). Astra edits code in this
tree: never stage or revert its files. Fix lint and format findings in your own edit and go on.

## Why

Owner: "enemy design and animations". Item 4: from a 32 px/m still with colour removed, can a person name each of the 12
enemy kinds (bar 10 of 12)? The tool exists (`tools/art/silhouette_pack.py`, `959fb65bc`: crops, shadow removal, shuffle,
key, judge sheet, `--score`; read its header). The lineup (`project/dev/cast/cast_lineup.gd`, 200 lines, `cast_lineup.tscn`)
draws only some kinds (Rivet, patrol_cop, robot_gunner, the officers): see the b11 brief
`evidence/briefs/b11-silhouette-base.md` for the render env (`GTAI_CAST_OUT`, `GTAI_CAST_PITCH=70`, `GTAI_CAST_PPM`).

## Do

1. Make the lineup draw all 12 kinds, one column each in roster order (patrol_cop, riot_cop, swat, contractor, robot_thug,
   robot_gunner, rocket_trooper, sentry_turret, shield_robot, war_machine, sergeant_mulroney, appliance_warden) plus Rivet
   first, each in its idle/walk pose facing the camera's S-ish diagonal (the same facing for all; say which), each through
   the view the game uses for it in the gauntlet (card view or rig: read `cast_card_kinds.gd` and the squad's view
   choice; a kind drawn by a rig in play is drawn by the rig here). If the file would pass 200 lines, split a helper
   `cast_lineup_kinds.gd` (+ `.uid`). Render at 32 and 64 px/m to `build/n33/silhouette/base/`. Read the 32 px/m sheet
   yourself: all 13 figures present, none clipped; name any kind you could not draw and why.
2. Run `silhouette_pack.py` on the 32 px/m sheet (`--columns 13` or what it needs, Rivet excluded from the pack) into
   `evidence/n33/foes/item4/base/` (shuffled `s01..s12`, `key.json`, `judge_sheet.png`). Do NOT look at the judge sheet
   beyond checking it decodes and its size (a separate blind judge reads it). Copy the 64 px/m colour lineup to
   `C:/Users/kazda/kiro/gtai-masters/n33/foes/lineup12_64.png` and add one `frames.json` row (keep existing rows).
3. Debt: a new dev file may trip the dev_loc ratchet: `node tools/debt/debt.mjs --update --accept-regression="n33 foes
   lineup 12"`, commit `tools/debt/baseline.json` with it.

## Owned files

`project/dev/cast/cast_lineup.gd`, `project/dev/cast/cast_lineup_kinds.gd` (+ `.uid`), `project/dev/cast/cast_lineup.tscn`
(only if needed), `tools/art/silhouette_pack.py` (fixes only), `tools/debt/baseline.json` (through the tool),
`evidence/n33/foes/item4/**`, `C:/Users/kazda/kiro/gtai-masters/n33/foes/lineup12_64.png` + its frames.json row,
`build/**`. Forbidden: everything else (game code, data, art sheets, `docs/decisions.md`, JOURNAL, REPORT, other
worktrees). Any other path: stop and report a NEED. No stash, amend, rebase, `add -A/./-u`, reset, push.

## End

Report: commits, the view used per kind, kinds missing and why, the pack's files and sizes, what you could not do. END.
