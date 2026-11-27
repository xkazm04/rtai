# Brief b3 (n32 foes item 2, part 2): why ranged cops still walk to cover (diagnose, then one lever)

Builder sub-agent in `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`). Launched 01:32. First commit (part A) by 01:57. Hard stop 02:20: commit what passes, report and END (never end with an uncommitted change or a commit sitting in the pre-commit hook; budget ~10 min for the hook). `git commit -- <paths>`, never amend/rebase/stash/`add -A`. `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` in every Godot shell; every Godot run under the lane lock `build/n31/godot.lock` (`build/n32/b2-locked.mjs`, tag b3; never delete a lock that is not yours).

## What we know
- Baseline main (`evidence/n32/foes/base-main/baseline.md`, average, 20 seeds): of ranged foe-ticks with a clear line inside attack_m (waves 1-4), TRAVEL 37.3 %; of TRAVEL, cover walks 37.7 % (78.8 % of them > 3 m), panic 27.8 %, Rivet inside danger_m 24.6 %.
- `321a8364e` added `SquadCoverHold` (`--foe-cover=sticky`): a token-less cop keeps its spot until panic / token / near / far / lost. With it on (10 of 20 seeds, `build/n32/sticky-flag-avg`): cover-walk share 36.2 %, long walks 75.6 %, idle 42.5 %. **It barely moved.** Seed-3 smoke: hold ends far 58, token 36, panic 15, near 1, lost 0; re-picks 0.18 per cop-second.

## Part A (measure, no product change): where do the cover walks come from
Add to the read-only probe (`project/dev/foes_n31/cover_repicks.gd` / `waiting_cause.gd`, your files) per cover walk (a TRAVEL stretch whose cause is cover/cover_short): its start reason (first take after spawn, after a hold end `far`/`token`/`panic`/`near`/`lost`, after a peek return, legacy clock re-pick), its length in m and ticks, and whether it walked toward or away from Rivet. Run seed 3 and seed 7, average, waves 1-4, `--game-flag=--foe-cover=sticky` and legacy (4 runs). Table in `evidence/n32/foes/walks/walks.md`: walk-ticks by start reason, median length. Commit.

## Part B (one lever, by the numbers of part A)
Pick the lever that removes the biggest walk-tick bucket, behind the same `cover_hold` switch (sticky only, legacy bit for bit), e.g.: `far` with a margin or measured against the spot's distance to Rivet at take time; a re-pick that prefers a spot within attack_m of Rivet AND near the cop; token return to the old spot only when it is close. Unit test the lever; `node tools/tests/run_unit.mjs --select=test_squad_cover_hold,test_arena_squad,test_foe_squad_map,test_squad_budget,test_squad_burst`; lint clean in your files. Re-run part A's 4 runs and report the bucket before / after. Commit.

## Director's read of the code (verify)
- `squad_mind.gd` `_plan`: `seek_cover` re-draws `draw < cover_bias` per 12-tick slot, so a cop out of a hold can flip between strafe (FIGHT) and a fresh cover walk every plan; after a `far` end it picks `best_cover` among boxes within 8 m of ITSELF, which may again be outside attack_m of Rivet or behind it -> another long walk.
- The token holder's `_hide` return (`_return_until`, BLIND_LIMIT 6 s) is also motion COVER: check whether those returns are counted as cover walks.
- A lever that leaves a cop strafing/standing with a line (FIGHT) instead of walking > 3 m is worth more than one that only lengthens holds. Keep every lever one data value or const in `squad_cover_hold.gd`.

## Allowlist
`project/features/combat/squad/squad_mind.gd`, `squad_cover_hold.gd`, `project/features/combat/ai/enemy_senses.gd`, `project/dev/foes_n31/**`, `project/tests/unit/test_squad_cover_hold.gd`, `evidence/n32/foes/walks/**`, `build/n32/**`. Anything else: stop and report a NEED. Do not change enemies.json (the default stays legacy), `project/dev/gauntlet/**`, `docs/decisions.md` (the director writes it), other worktrees.

## Report
Files, commits, the part A table, the lever and its before/after bucket, what you could not do. END.
