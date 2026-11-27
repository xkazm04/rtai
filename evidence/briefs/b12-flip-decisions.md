# Brief b12 (n32 foes, session 5): the item 3 flip + the two decisions lines (commit by 06:00)

Builder sub-agent in `C:\Users\kazda\kiro\gtai-wt\n23-prologue` (branch `n32-foes`). `git commit -- <paths>`; never amend/rebase/stash/`add -A`/`reset --hard`. Godot: `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/foes GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`; lane lock `build/n31/godot.lock` (tag `b12` + your pid, exclusive; wait while another tag holds it; never delete another's). Fix lint/format findings in your own edit. **Hard rule: start the code commit by 05:52 (the hook takes ~10 min), it must be in by 06:00.** Never end with a commit in the hook.

## Part 1: the flip (only if the launch prompt says FLIP)
In `project/data/tables/enemies.json` the default fire preset (setting B; b10 found the default reads 0.75 / pistol 1.5 / rifle 1.5, and a `hot` preset with the same values: read `project/features/combat/ai/enemy_roster.gd` + `squad_fire_flags.gd` to see which key the production roster reads when no `--foe-fire` is given; change THAT one, and `hot` too only if `hot` is documented as "setting B" and is what the default resolves to) -> `max_shooters_share` 0.9, `own_weapon_damage` pistol 1.2, rifle 1.2 (the launch prompt has the final numbers). Cannon and `calm` unchanged. Tests that pin 0.75 / 1.5 for the default (grep `project/tests/` for `0.75`, `1.5`, `max_shooters_share`, `own_weapon_damage`): update with a comment. `node tools/tests/run_unit.mjs --changed` must be green; lint.

## Part 2: docs/decisions.md (append-only, two lines, dated 2026-11-27; you are the only writer)
1. The b9 melee line, verbatim from the launch prompt.
2. If FLIP: the shooters line from the launch prompt. Else: nothing for shooters.

## Allowlist
`project/data/tables/enemies.json` (squad fire presets only), tests under `project/tests/unit/` that pin those values, `docs/decisions.md`, `evidence/n32/foes/shooters.md` (append the final row + verdict). Any other path: stop, report a NEED. Forbidden: JOURNAL.md, REPORT.md, other lanes' files.

## Report
Commit hashes, the values before/after, tests, what you skipped. END.
