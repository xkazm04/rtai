# Brief b9 (n32 foes item 4, the lever): a sidestep a person can react to is safe

Builder sub-agent in `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`). Times in the launch prompt (part 1 committed by launch + 25 min, hard stop launch + 50 min). `git commit -- <paths>`, never amend/rebase/stash/`add -A`/`reset --hard`. Every Godot shell: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; one Godot at a time under `build/n31/godot.lock` (create exclusively with your tag and pid; never delete a lock that is not yours). Fix lint and format findings in your own edit and go on. Never end with uncommitted work or a commit in the pre-commit hook (~10 min).

## The owner
"Enemy melee: a sidestep out of a drawn baton or claw swing is safe (narrow the lock)."

## What b6 found (7de57ad70, `evidence/n32/foes/melee/before.json`, `after.md`, `narrow20_info.md`)
- b6 added `hit_arc_deg` (baton 124, claw 70) and `EnemyWeapon.strikes(aim, to, body_r)`: body circle vs the sector. At the drawn arcs it changed nothing: 0 unfair hits before and after, sidestep hits 14/36 (riot) and 17/51 (thug) unchanged, straight-on 100 %.
- Per trial (director's breakdown of before.json, sidestep at 3 m/s): **riot_cop baton (tell 33 ticks, reach 1.6)**: sidesteps started 0..12 ticks after the tell start miss, **15 ticks (0.25 s) and later hit** (angle 28 -> 4 deg, centre distance 2.17 -> 1.92 m, the limit is reach + body 2.2 m). At 5 m/s from 24 ticks, at 6.75 m/s from 27. **robot_thug claw (tell 48, reach 2.0, lunge)**: at 3 m/s from 27 ticks (0.45 s) on, at 5 m/s from 36, at 6.75 from 39.
- So in the lab the hits are NOT outside the drawn sector: they are hits on a Rivet who started his step 0.25 s+ into a 0.55 s baton tell, whose centre is still only 0.75-0.9 m off the line at the strike, and whose body circle (r 0.6) still covers the line. The body-circle sector makes any narrowing weak (20 deg full only takes 14 -> 10).
- A person reacts to a drawn tell in about 0.25 s. Today a walk-speed (3 m/s) sidestep started at that moment out of a baton jab is hit. That is the complaint.

## Part 1 (the rule; commit 1)
Replace the angle test of the strike (only where `hit_arc_deg` is set: baton, claw; absent keeps the legacy test bit for bit) with the drawn weapon's own volume against Rivet's body: a capsule along the locked aim from the striker to the drawn tip (`reach_m`), half-width `hit_half_width_m` (new optional per-weapon field, data value; schema), hit when Rivet's body circle overlaps it. Baton: the drawn jab (the fist cell is about 0.2 m wide at 32 px/m: measure it from the rig strike clip b6 used, `evidence/n32/foes/melee/riot_strike_pose.json`), claw: half of the drawn claw sweep's lateral extent at the strike frame (b6's `thug_claw_arc.json`: edge 34.7 deg at p70 at reach 2.0). Keep `hit_arc_deg` only if you still need it; drop it from the data if not (one rule, not two). Bars (lab, `tools/gauntlet/foe_sidestep.mjs`, the same trials as b6): a 3 m/s sidestep started <= 15 ticks after the tell start misses for **both** foes; straight-on and standing hits 100 % kept; late sidesteps (the last 6 ticks of the tell) still hit. Report the table per delay x speed (before | after) like the breakdown above. Unit tests in `test_foe_melee_arc.gd` (straight-on hit; a body 0.05 m outside the capsule is missed; absent field = legacy, grid). `run_unit.mjs --changed`, lint. DECISION text in your report (weapon, before rule, after rule + numbers): the director writes `docs/decisions.md`.

## Part 2 (land the probe; commit 2)
b6 left `project/dev/foes_n32/` uncommitted (4 probe .gd + .uid): the pre-commit debt ratchet refuses a 7th lane dev dir. Move the probe into the existing `project/dev/foes_n31/` (rename paths in `tools/gauntlet/foe_sidestep.mjs`) so no new dir is needed, or accept with `node tools/debt/debt.mjs --update --accept-regression="n32 foes sidestep probe"` and commit `tools/debt/baseline.json`. Prefer the move.

## Part 3 (the take, if time)
64 px/m, Rivet stepping out of a riot cop's baton and a thug's claw at 0.25 s after the tell, main | HEAD side by side, to `C:\Users\kazda\kiro\gtai-masters\n32\foes\melee_dodge64*.mp4` (the probe scene windowed through `tools/dev/run.mjs`, frames encoded with the `tools/film/` encoders; ffprobe the length, 10-40 s).

## Allowlist
`project/features/combat/ai/enemy_weapon.gd`, `project/features/combat/squad/foe_attacks.gd`, `project/data/tables/enemies.json` (baton/claw weapon rows only), `project/data/schemas/enemies.schema.json`, `project/tests/unit/test_foe_melee_arc.gd`, `project/dev/foes_n31/**` and `project/dev/foes_n32/**` (the probe only), `tools/gauntlet/foe_sidestep*.mjs`, `tools/debt/baseline.json` (through the tool), `evidence/n32/foes/melee/**`, `build/n32/**`, `C:\Users\kazda\kiro\gtai-masters\n32\foes\`. Forbidden: Rivet's hurt radius, every player melee value, art, `tools/melee/**`, `project/dev/melee_n31/**`, `docs/decisions.md`, other worktrees. Digests that move: list them, do not re-pin.

## Report
Files, commits, the per-delay table before | after, tests, digests that moved, the DECISION text, what you could not do. END.
