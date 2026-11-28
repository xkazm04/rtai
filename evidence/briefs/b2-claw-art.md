# Brief b2 (foes n33): a narrower robot-thug claw strike, drawn (art round 1)

You are a builder in lane `foes` of run n33 of RTAI (Godot 4, internal id `gtai`). Worktree
`C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read `AGENTS.md` first (repo law).
Wall clock: hard stop 60 minutes after launch: report and END. **Commit each finished part as soon as its
checks pass, the first by 30 minutes in.** Never end with work uncommitted (a half art round stays in
`C:\Users\kazda\kiro\gtai-art\foes-n33\claw-r1\` with a `state.md`, that is fine; a half change in the
repo is not).

## Why (the owner's play complaint)

"A sidestep out of a drawn baton or claw swing is safe" (owner verdict, n31). Run n32 made enemy melee
land by the drawn weapon's volume (a capsule along the locked aim, `hit_half_width_m` in
`project/data/tables/enemies.json`: baton 0.1, claw 0.57). The robot thug's claw is DRAWN as a wide
sideways sweep (half 0.57 m at p70, see `evidence/n32/foes/melee/thug_claw_p70.png`: front strike claw
edge 112 px lateral), so a sidestep still eats 16 of 51 lab trials. The fix is in the drawing: the strike
becomes a straight forward claw thrust along the facing (a piston punch, arm extended toward the target),
so the drawn volume is narrow and the honest hit capsule can be narrow. The tell stays the readable
draw-back of the claw (cocked behind, wind-up) the player sees before the hit.

## Steps

1. Find what the game reads: `cast_cards.json` `robot_thug` p70/p55 `attack` = `robot_thug_attack.png`
   (find its path under `project/`), its layout (directions x frames), which frames play as tell vs
   strike (`project/features/combat/squad/foe_thug_card_view.gd` and what it calls), and the n32 drawn
   volume measure (`project/dev/foes_n32/foe_strike_pose.gd`, `foe_strike_pose_rig.gd`, how it produced
   0.57 m). Write what you found in `C:\Users\kazda\kiro\gtai-art\foes-n33\claw-r1\state.md` first.
2. Art round with Codex image gen: `node C:/Users/kazda/kiro/gtai-art/gen.mjs <roundDir>` reads
   `<roundDir>/jobs.json` (`{style, jobs:[{name, track, refs:[files in <roundDir>/refs/], prompt}]}`),
   writes `<roundDir>/out/<name>.png`. Round dir `C:\Users\kazda\kiro\gtai-art\foes-n33\claw-r1\`. **One
   direction row (or column) of the strike frames per job**, with the shipped row cut out as the
   reference image (same cell size, same robot, same palette and line, transparent or flat key
   background as the shipped sheet uses). Prompt: the same robot thug; the strike frames show the claw
   arm driven straight forward along the facing (fully extended at the hit frame), not swung across
   the body; the claw stays closed/narrow, its width no more than the arm's own; feet and body as in the
   reference. Keep the tell frames (claw drawn back) unless a tell frame swings wide. Known fault: a job
   can stall on the copy to `./out` after the image exists under `~/.codex/generated_images/`; if a job
   sits more than ~3 minutes after its image appears there, copy it by hand at once. **At most 12
   images in this call.** If the image tool answers with a usage limit: write `BLOCKED images` in
   state.md and stop the art part. Colour law: no new red, blue, vermilion or teal on the robot.
3. Slice/clean the outputs into the shipped sheet layout (use the repo's cast art tools under
   `tools/art/**` where one fits; a new helper goes under `tools/art/`), save as the shipped file name
   (the game reads that path), run a Godot `--import`, and look at it IN GAME before any commit: a
   64 px/m still and a 32 px/m still of the thug on its strike frame, front and side, before | after
   (render the before from the base sheet via `tools/film/blob.mjs` or a temp copy; never `git show` an
   LFS file). Look at the stills yourself (Read the PNGs). Reject and redo a direction that reads wrong
   (a different robot, a broken arm, a cell offset).
4. Measure the new drawn half-width with the n32 strike-pose measure (same method as 0.57) and write it
   to `evidence/n33/foes/item2/claw_width.md` (before 0.57 m, after X m, per direction).
5. If time is left (>= 15 min): set `robot_thug` claw `hit_half_width_m` in `enemies.json` to the new
   drawn half-width, run the n32 sidestep lab (`project/dev/foes_n32/foe_sidestep.gd` probe +
   `node tools/gauntlet/foe_sidestep.mjs --raw=... --widths=baton:0.1,claw:<new> --label=claw_r1
   --before=evidence/n32/foes/melee/capsule_after.json`; send its output under `evidence/n33/foes/item2/`;
   if the tool hard-codes the n32 output dir, pass/adjust only via its args or copy the result). Bars:
   claw sidestep hits <= 5 of 51, straight-on/standing hits 100 % kept, unfair hits 0. Commit the width
   change ONLY if the bars hold and the drawing is in; otherwise leave `enemies.json` untouched and
   report the numbers.

## Commits

- art: the sheet (+ `.import`), any new tool, the stills under `evidence/n33/foes/item2/` —
  `n33 foes item 2: robot thug claw strike drawn as a forward thrust (art r1)`.
- width (only if bars hold): `enemies.json` + lab md/json, and ONE line appended at the end of
  `docs/decisions.md`: `- [2026-11-27] DECISION foes n33 item 2 claw: ...` (before/after half-width, lab
  sidestep hits before/after, straight-on kept, images used).
- Re-pin a test or scenario that pins the claw width only if it fails because of this change; name it in
  the report.

## Checks before each commit

`node tools/godot/check.mjs` on any .gd you touched; `node tools/tests/run_unit.mjs --changed`;
`node tools/lint/lint.mjs` (fix lint and format findings in your own edit and go on). If the pre-commit
hook fails on `tools/film/kill_reel_*.break.test.mjs`, the class cache is stale: run a Godot `--import`
and commit again (never skip the hook). Budget ~12 min for the hook.

## Repo law (short)

Stage per path, never `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, never push.
Commit `.uid`/`.import` with new files. Before every Godot run
`export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`;
`--rendering-driver d3d12` for rendering runs; windowed runs `--position 0,1440`. One Godot process of
yours at a time, through the repo's tools (runGodot); kill only your own PIDs. Another builder runs a
headless gauntlet sweep in this worktree meanwhile: that is expected.

## Owned files (allowlist)

The thug's attack sheet (+ `.import`), `enemies.json` robot_thug claw `hit_half_width_m` only,
`project/dev/foes_n32/**` and `project/dev/foes_n33/claw_*` (probe tweaks if needed),
`tools/art/**` (new helpers only), `evidence/n33/foes/item2/**`, `C:\Users\kazda\kiro\gtai-art\foes-n33\claw-r1\**`,
one appended line in `docs/decisions.md`. Forbidden: `project/dev/foes_n33/kind_*`, `tools/gauntlet/kinds*`,
`tools/gauntlet/dot_clips*`, hit/fall/death cells and `project/features/combat/react|kills|decay/**`
(lane fight's), `JOURNAL.md`, `REPORT.md`. Any other path: stop and report a NEED.

## End

Report: images used (count), files, commits, the width before/after, the lab numbers if run, the
stills' paths, what you could not do and why. Then END.
