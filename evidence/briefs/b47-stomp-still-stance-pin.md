# Brief b47 (foes n33, items 2 + 3): an in-game stomp ring still; pin the patrol stance-shift block

Builder in lane `foes`, run n33 of RTAI. Worktree `C:\Users\kazda\kiro\gtai-wt\n23-prologue`, branch `n33-foes`. Read
`AGENTS.md` first. **Hard stop 45 minutes after launch: report and END.** Part A committed by 20 minutes in.
Pathspec commits (`git commit -m "..." -- <paths>`; message ends `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`;
never `--no-verify`; a new file `git add -- <path>` only, with its `.uid`). No stash, amend, rebase, `add -A/./-u`, `add -N`,
reset, push. Before every Godot run `export APPDATA=C:/Users/kazda/kiro/gtai-n33/appdata/foes` and
`export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; ONE Godot of yours at a
time (an Astra builder runs one more in this tree: it writes `evidence/n33/foes/item5/final/**` and
`tools/gauntlet/kind_ratio*`; never stage those). Free only a PID you started, never kill by name. Fix lint and format
findings in your own edit and go on. The pre-commit hook can take ~12 min: start each commit early. If `git commit`
waits on `index.lock`, wait and retry; never delete the lock.

## A. Pin the stance-shift block (`project/tests/unit/test_street_patrol_step.gd`)

`project/features/characters/street_patrol_pose.gd` `settle()` (about l.169-200): mutate (b43b,
`evidence/n33/foes/item3/cop_diag_film.md` "Mutate (b43b)") left four survivors in the `if new_stance:` block, l.~178-183:
`stance_shift -= along * ...` -> `+=`; `new_stance = false` -> `true`; `placed.origin += stance_shift` -> `-=`; and a `-`
-> `+` there. Read the block and the tests' helpers (`_eased`, `test_roll_keeps_the_support_point_fixed`, which set
`pose.new_stance = false`). Write the smallest tests that drive `new_stance = true` through `settle` and assert: the stored
`stance_shift` equals `(body - target)` limited to `ppm * 0.45` with its component along `landing` removed (when
`SHIFT_ACROSS_TRAVEL and LAND_MID_STANCE`; if a constant is false, say what is reachable); `new_stance` is false after
the call; and the returned origin moved by that shift. Hand-apply each of the four mutants, show the test fails, revert
(`git diff --stat project/features/characters/street_patrol_pose.gd` empty after). If one is equivalent, say why in one
sentence. `node tools/tests/run_unit.mjs --select=test_street_patrol_step` green. Watch the debt ratchet: if the test
file grows past its baseline, put the new tests in a new file `project/tests/unit/test_street_patrol_stance.gd` (+ `.uid`).
Commit. Then `node tools/mutate/mutate.mjs --file=project/features/characters/street_patrol_pose.gd --lines=175-184
--max=10 --tests=<your test file basenames>` and append "Mutate (b47)" to `evidence/n33/foes/item3/cop_diag_film.md`.

## B. In-game stomp ring still at 32 px/m (war machine, gauntlet wave 5)

`tools/gauntlet/play_takes.mjs` (read its header): `--seed=<s> --wave=5 --seconds=20 --ppm=32 --follow=war_machine
--left=rev:e4927ff3c --right=rev:<HEAD sha at launch> --name=stomp_ring_wave5 --out=C:/Users/kazda/kiro/gtai-masters/n33/foes`.
Pick a seed that reaches wave 5 on both sides from `evidence/n33/foes/item1/flip/on6/runs/*.result.json` and the base runs.
The ring is drawn only while the war machine winds up its stomp (`foe_walker_view.gd` `danger_ring`, called from the
war machine's tell): find that tick window from the take summary (`evidence/n31/foes/takes/stomp_ring_wave5.json`) or by
reading frames, and extract one frame per side where a ring is on screen (`ffmpeg -ss`). Write
`evidence/n33/foes/item2/ring/ring_ingame_32_{left,right}.png` and a 2x crop around the ring on the right. Never fake a
frame: if no ring is on screen, say so and try one other seed at most. Append "In-game still (b47)" to
`evidence/n33/foes/item2/ring/ring.md`: seed, tick, what you see on each side (ring colour against the ground, dark rim,
Rivet in or outside it). Do NOT add a frames.json row (the director picks rows). Delete the raw `.avi`s
(`build/n31/takes/stomp_ring_wave5/`). Commit the md + pngs + the take summary json.

## Owned files

`project/tests/unit/test_street_patrol_step.gd` or a new `test_street_patrol_stance.gd` (+ `.uid`),
`project/features/characters/street_patrol_pose.gd` (hand mutants only, reverted), `evidence/n33/foes/item3/cop_diag_film.md`,
`evidence/n33/foes/item2/ring/**`, `evidence/n31/foes/takes/stomp_ring_wave5*`,
`C:/Users/kazda/kiro/gtai-masters/n33/foes/stomp_ring_wave5_*` (and remove the row play_takes upserts into
`frames.json` for it, leaving every other row byte-identical), `build/**`. Forbidden: everything else. Any other path:
stop and report a NEED.

## End

Report: commits, test runs, the four hand-mutant runs, mutate score, the still's seed/tick and what you saw. END.
