# Brief b11c (foes n33, item 4): silhouette pack without the robot cards' contact shadow

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. Pathspec commits (`git commit -m "..." -- <paths>`, message ends
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`; never `--no-verify`; a new untracked file: `git add -- <path>`
only). No stash, amend, rebase, `add -A/./-u`, `add -N`, reset. Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; free only a PID you
started. Fix lint and format findings in your own edit and go on.

## Why

The base silhouette pack (`evidence/n33/foes/item4/base/`, b11b `442e29087`) was judged 9 of 12 (bar 10). The three
misses are all robot cards (gunner, turret, shield robot swapped among each other). Looking at `judge_sheet.png`: every
robot card still carries its contact-shadow ellipse (`CardContactShadow`, mounted by each `foe_*_card_view.gd`), because
the pack skips the shadow cut for robots (`--shadowless`) and the lineup's shadow-free exposure only hides
`RigCastShadows` (`project/dev/cast/cast_lineup.gd:159`). A black ellipse under the gunner reads as a turret's base. The
humans had theirs removed. The test is unfair to the robots until their shadow goes too.

## Do

1. In `project/dev/cast/cast_lineup.gd` (dev only, stays <= 200 lines): when `GTAI_CAST_CARD_SHADOW=0`, hide every
   `CardContactShadow` under the subject's view for the whole render (read `CardContactShadow` for how it is mounted; a
   `find_children` over the scene by type is fine). Default (unset) = unchanged. `node tools/godot/check.mjs` on the file
   before its commit; commit.
2. Render the 32 px/m lineup with it (the same way b11b did: `build/n33/run_lineup.mjs` or `tools/lib/godot.mjs` with
   `--rendering-driver d3d12`, `GTAI_CAST_PITCH=70`, `GTAI_CAST_PPM=32`) into `build/n33/silhouette/base2/`. Read the
   sheet yourself: the robots stand with no ellipse, nothing else changed.
3. Pack it with `tools/art/silhouette_pack.py` into `evidence/n33/foes/item4/base2/` (same `--seed` as b11b, `--shadowless`
   list unchanged or empty: say which and why; the robot bodies must not be eaten). Check `judge_sheet.png` decodes and its
   size only: **do not judge it**. Commit `evidence/n33/foes/item4/base2/**`.

## Godot timing

Another builder holds the lane's second Godot slot until about **02:10** local time (`date`); its commit message contains
`b27b2`. Do the code edit first; start NO Godot process (not even `check.mjs`) until `git log --oneline -5` shows a b27b2
commit or the clock passes 02:12. Hard stop **02:33**: everything committed by then, then report and END.

## Owned files

`project/dev/cast/cast_lineup.gd`, `tools/art/silhouette_pack.py` (fixes only), `evidence/n33/foes/item4/base2/**`,
`build/**`. Forbidden: everything else (Astra is editing `project/features/combat/squad/**`, `project/dev/foes_n33/**`,
tests, `docs/decisions.md` in this tree right now: never stage or revert them). Any other path: stop and report a NEED.

## End

Report: commits, how the shadow was hidden, the sheet path, the pack files, what you could not do. END.
