# n32 ghost call 01: ghost kills play their own deaths in the gauntlet (measure + Dent row)

Worktree: `C:\Users\kazda\kiro\gtai-wt\n25-yard` (branch `n32-ghost`, HEAD = main `71ef7a745`).
Launched 00:15. **First commit by 00:45. Hard stop 01:15: commit what passes, write your report
to `evidence/n32/ghost/01-report.md`, and END.** Never end with an uncommitted change or with a
commit still sitting in the pre-commit hook (budget ~12 min for the hook).

## Goal (owner, verbatim): "Ghost kills play their own deaths in the gauntlet"

What is already true on main (verify, do not redo): `GauntletSession.open_street` installs a
`BrutalityHook` (melee n31 03p3; `--kill-feed=off` restores generic deaths) and
`project/tests/integration/test_gauntlet_ghost_kill_feed.gd` pins: Tonnage dump `stomp` ->
`tonnage_crush`, `stomp_wave` -> no row (thrown standard death, by design), `deploy_ohm` ->
`ohm_shock`, `deploy_kerf` -> `kerf_split`. **Dent's deploy kills** (`deploy_dent`, kind `shot`,
`project/features/souls/ghost_deploy_strike.gd` `_hit`) have no row in
`project/data/tables/signature_kills.json`, so they fall as a generic bullet death.

## Steps

0. `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/ghost` and
   `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe`
   in every shell. Lane Godot lock: before ANY Godot launch (incl. tests, check.mjs, dev/run.mjs,
   mutate), create `build/n32/godot.lock` exclusively (`set -C; echo "01 $$" > build/n32/godot.lock`),
   wait (poll 20 s) while another tag holds it, delete it right after the run. Another builder
   (tag 02, Kerf view) shares this worktree and that lock. First run one `--import`
   (`"$GODOT_BIN" --headless --path project --import`, under the lock).
1. **Before number** (on the current tree = main, before you change anything): a headless
   measure under `project/dev/ghost_n32/` (new folder, yours) reusing the n31 play tool
   (`project/dev/ghost_n31/ghost_n31_play.gd`, `ghost_measure.gd`, the shipped bot
   `res://features/gauntlet/bot/gauntlet_bot.gd`) that runs **10 gauntlet seeds** (1-10, waves
   1-6 or a tick cap that keeps the whole batch under ~8 min; one Godot process for all seeds) with
   all four ghosts deployable (as the n31 tool grants forms) and records **every kill**: killer
   weapon, kind, and the signature row the street's `session.kills_hook.kills.killed` played
   (or `generic` when none). Output `evidence/n32/ghost/01-kill-styles-main.json` + a `.md` table:
   per ghost (tonnage stomp / stomp_wave, ohm, kerf, dent) kills and % drawn generic; per Rivet
   weapon kills per row. Run it through `node tools/dev/run.mjs` (declare `const KNOWN_FLAGS`).
2. **Add a `deploy_dent` row** to `signature_kills.json` (ghost rows are ours; touch no other
   row): a **shove kill, not a gib**: the body is rammed and thrown back along the lane and lands
   flat (pick the existing style that reads as a blunt shove/throw - read `kill_styles.gd` and the
   rows with `style` values to choose; no new style code unless no row style fits; never `cut`,
   `gib`, `split`). Colour law: no red except blood on a human, teal only for the soul's own edge
   (`edge: soul` like ohm's row), never vermilion. Doc string like the other ghost rows. Schema must
   still validate. If Dent's kill matching needs `also_weapons: ["deploy_dent"]` on an existing
   row instead, prefer a new row id `dent_shove`. Add an assertion for Dent to
   `test_gauntlet_ghost_kill_feed.gd` (`_kill(&"deploy_dent")` -> the new row).
3. **After number**: same 10 seeds on your commit -> `01-kill-styles-head.json/.md`.
   Bars: **0 ghost kills drawn generic** except Tonnage `stomp_wave` (report it separately as
   "thrown, by design"); **Rivet's own weapon kills: same counts per row on the same seeds**
   (if a digest of the run moves because Dent's row draws from the `brutality` RNG stream, say so
   and check whether Rivet's counts still match; if not, explain the cause precisely).
4. `docs/decisions.md`: append ONE line (you own this file until your commit; stage only your
   line's file per path): `- [2026-11-27] DECISION ghost n32 01: ...` with the before/after table
   numbers and the row choice.
5. Checks before each commit: `node tools/lint/lint.mjs`, `node tools/tests/run_unit.mjs --changed`
   (under the lock), `node tools/achievements/gen.mjs --check` if lint asks. Fix lint and format
   findings in your own edit and go on. Then
   `node tools/mutate/mutate.mjs --file=<your dev measure .gd is not needed>`: skip mutate (data
   row + dev tool only), say so in the report.

Commits (staged per path, `git commit -- <paths>`; end messages with
`Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`): (a) the measure tool + main numbers,
(b) the Dent row + test + head numbers + decisions line.

## Owned files (allowlist; any other path: stop and report a NEED)
- `project/dev/ghost_n32/**` (new), `evidence/n32/ghost/01-*`
- `project/data/tables/signature_kills.json` **ghost rows only** (deploy_* / the new dent row)
- `project/tests/integration/test_gauntlet_ghost_kill_feed.gd`
- `docs/decisions.md` (append one line)
- `project/boot/launch_args.gd` KNOWN_FLAGS only if a new flag is truly needed (avoid it).

Forbidden: everything else, in particular other rows of `signature_kills.json`, `kill_*.gd` code,
`project/dev/gauntlet/**`, `project/features/combat/ai|squad/**`, `shot_draw.gd`, prologue files,
`project/features/souls/kerf_*` (builder 02 is there). No `git stash`, `add -A/./-u`, amend,
rebase, `reset --hard`. Typed GDScript, files <= 200 lines (300 hard), functions <= 40 lines,
<= 5 params, `Log` not `print`, no global rng. Commit `.uid` files with new `.gd`.

## Report (evidence/n32/ghost/01-report.md)
Files, commits (sha), commands run with their last lines, the before/after table, what you could
not do. Then END.
