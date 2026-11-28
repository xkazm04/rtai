# Brief b11 (foes n33, item 4): the silhouette test at base (measure only)

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first. Hard stop 45 minutes
after launch: report and END. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes`
and `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`.
Windowed runs open on the secondary screen: `--position 0,1440`. One Godot of yours at a time, through the repo
tools (`tools/dev/run.mjs` or `tools/lib/godot.mjs` runGodot), never a raw `$GODOT_BIN`.

## Why

Owner: "enemy design and animations". The test: from a 32 px/m still with colour removed, can a person name each
of the 12 enemy kinds (bar 10 of 12)? This call measures the base; later calls fix the kinds that fail by their
drawing.

## Do

1. Render the native-scale cast: `project/dev/cast/cast_lineup.tscn` (read `cast_lineup.gd`: env
   `GTAI_CAST_OUT` (absolute), `GTAI_CAST_PITCH=70`, `GTAI_CAST_PPM=32`; it needs a GPU: `--rendering-driver d3d12`,
   windowed). It writes `audit_lineup_32ppm_tilt70.png` (portraits of the wave kinds + the prologue officers).
   Out to `build/n33/silhouette/base/`. Also the same at 64 px/m (for the owner's still). If a kind is missing from
   the sheet (the 12: patrol_cop, riot_cop, swat, robot_thug, robot_gunner, contractor, rocket_trooper,
   sentry_turret, shield_robot, war_machine, sergeant_mulroney, appliance_warden), say which and why.
2. A small Python tool `tools/art/silhouette_pack.py` (stdlib + Pillow if present; `python -I`): crops each
   portrait from the sheet (read `CastPlate` for the layout, `project/dev/cast/cast_plate.gd`), writes for each kind
   two images: `flat` (every pixel with alpha/ink -> black on white: the pure silhouette; the ground/shadow excluded:
   say how) and `grey` (luminance only), shuffled under neutral names `s01..s12` with a seeded shuffle, plus
   `key.json` (`[{"img","kind"}]`) and a `judge_sheet.png` (all 12 flat silhouettes in a grid at their native 32 px/m
   size, upscaled x3 nearest-neighbour, numbered, no labels) into `evidence/n33/foes/item4/base/`. A scorer mode
   `--score=answers.json --key=key.json` printing named per kind and overall. A unit test is not required; a
   `--selftest` on a synthetic sheet is.
3. Do NOT judge the silhouettes yourself and do not open the judge sheet after writing it (check only that it
   decodes and its size). A separate blind judge does it.
4. Commit `tools/art/silhouette_pack.py` + `evidence/n33/foes/item4/base/**` (pathspec commit; the hook runs
   tool-tests and may fail on `tools/merge/morning_run.break.test.mjs:134`, a load-timing flake not ours: if that is
   the ONLY failure, run the hook once more; if twice, commit the evidence alone and leave the .py staged, report).

## Owned files (allowlist)

`tools/art/silhouette_pack.py`, `evidence/n33/foes/item4/**`, `build/**`. Read-only: `project/dev/cast/**`
(if the lineup needs a change to include a kind, report a NEED with the exact lines, do not edit). Forbidden:
everything else. No stash, amend, rebase, `add -A/./-u`, reset; never push.

## End

Report: the commands and their verdict lines, kinds present/missing, how the silhouette was cut (threshold,
shadow), the commit, what you could not do. END.

## Launch notes (director, 15:12): b11b = steps 1, 3, 4 with the tool that exists

Step 2 is done: `tools/art/silhouette_pack.py` (`959fb65bc`, read its header; `--columns`, `--facing`, `--skip`).
The old lineup drew only 4 figures: make `project/dev/cast/cast_lineup.gd` draw all 12 kinds + Rivet (13 columns,
roster order, then appliance_warden, sergeant_mulroney: the tool's default `--columns`), which is yours for this
(`project/dev/cast/**`; keep its other callers working, commit with check + lint). Check that a wide figure
(war_machine) and a figure with detached parts still split into 13 columns. Then pack into
`evidence/n33/foes/item4/base/` and commit; the judge is a separate call.
