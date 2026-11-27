# n32 melee 01g: the gunner's heavy bolt must look and sound the heaviest (item 1, blind naming fix)

Hard stop: report and END **at 03:58** (run `date +%H:%M` first). Commit the code by **03:25** (the hook can take
~10 min; never end with a commit in the hook). Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`.
Read `AGENTS.md` first; `STANDARDS.md` binds.

## Why (measured)
Blind test of the AFTER clips (`build/n32/01-rounds/after/blind/`, key `after/key.json`): a judge who saw only the
clips split them into three groups that match the key 10/10 (the pistol and rifle now look different: before, cop vs
SWAT was 0/6), but NAMED 0/10: it took the SWAT rifle's long, loud tracer for the cannon and the gunner's small
ice-blue bolt for the pistol. Cause: since 596ab6dd2 the cop pistol slug (0.45 m, 9/5 px, 64 px/m: 50x21 px) is
BIGGER than the gunner's round (the old size look, 64 px/m: 31x17 px, `look.json`), and the gunner's shot cue is
the shortest and quietest of the three (145-250 ms, about -8 dB; the SWAT burst about 510 ms, -3 dB). The
enemies.json doc calls it "a slow heavy bolt". A player expects the heaviest gun to throw the biggest, loudest round.

## Deliver
1. Find which weapon id the gunner (`robot_gunner`, `project/data/tables/enemies.json`) fires and how its round is
   drawn today (`project/features/combat/shot_draw.gd` `ShotDraw.plan`, `rim()`/`core()` large = ice blue,
   `project/features/combat/enemy_round_look.gd`). Read only; do not change enemies.json (foes' numbers).
2. Give that weapon its own `EnemyRoundLook` look: a fat ice-blue bolt, clearly the biggest of the three at 32 px/m:
   about 0.8 m long, rim about 14 px, core about 8 px, head dot, LARGE_RIM/LARGE_CORE colours (ice blue: colour law,
   never vermilion/teal/red), a muzzle flash bigger than the pistol's puff (reuse PUFF with a larger `flash_m`, or a
   new flash kind if trivial). Numbers are your call inside: length >= 1.6x the pistol slug's, rim >= 1.4x the
   pistol's. One `const` per value. If the gunner's round already has a special path (rocket/bolt art) say so and
   change the narrowest thing.
3. Its own shot cue `shot_gunner_cannon` in `project/data/tables/audio_cues.json` from the EXISTING bank only (no new
   sound files): heavier and longer than the rifle crack: e.g. `rifle_shot` at pitch about 0.6 with a higher volume,
   or a heavier existing sound in the bank (read the table's `sound` values; `nailgun_shot`, `crash`, `car_wreck`
   are there). Route it in `project/features/audio/stage_audio.gd` `shot_cue()` beside the pistol/rifle lines.
   Keep the schema valid (`project/data/schemas/audio_cues.schema.json`).
4. Tests: extend `project/tests/unit/test_enemy_round_look.gd` / `test_shot_draw_plan.gd` (the gunner plan: own_look,
   widths, dot, colours ice blue, length > pistol's) and the cue routing test if one exists (grep `shot_cop_pistol` in
   `project/tests`). `node tools/tests/run_unit.mjs --select=<those tests + any test naming StageAudio or audio_cues>`,
   `node tools/lint/lint.mjs`. Commit (stage per path, `git commit -- <paths>`), message names "gunner bolt".
5. Then the evidence (only after the commit, and only when the lane lock is free: builder 02d renders until ~03:32):
   `node tools/melee/round_clips.mjs --rev=<your commit sha> --label=after2` (read its header; same seed/shooters/crop
   as `after`). Check `look.json` after2: at 32 px/m gunner > pistol in both length and width, rifle the longest and
   thinnest. View every `after2/blind/*.png` sheet with Read (no body pixel, rounds visible). Report the paths.
   Do NOT read `after2/key.json` into your report beyond confirming it exists (the director runs a blind judge on it).

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock `build/n31/godot.lock`:
  round_clips takes it itself (do NOT hold it around the tool). Your unit run: create it exclusively
  `01g <pid> <HH:MM>` when free, remove it in a trap; while another tag holds it (02d), WAIT (poll every 30 s);
  never remove a live lock; a lock whose pid is dead (`tasklist /FI "PID eq <pid>"`) and older than 10 min may be
  removed. Never kill a process you did not start. `mem-budget: waiting` = machine full, wait. Run round_clips in
  the background with an out file and poll it.
- **Allowlist**: `project/features/combat/enemy_round_look.gd`, `project/features/combat/shot_draw.gd`,
  `project/features/audio/stage_audio.gd` (shot_cue only), `project/data/tables/audio_cues.json` (one new row),
  `project/data/schemas/audio_cues.schema.json` (only if strictly needed), `project/tests/unit/test_enemy_round_look.gd`,
  `project/tests/unit/test_shot_draw_plan.gd`, `project/tests/unit/test_shot_draw_look.gd`, a stage-audio cue test
  if one exists, `build/n32/**`. Anything else: stop and report a NEED. Forbidden: `enemies.json`, `weapons.json`
  numbers, `features/combat/ai/**`, `features/combat/squad/**` (foes'), `features/souls/**`, `tools/gauntlet/**`,
  the plasma files (02d), `docs/decisions.md`, `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.
- Typed GDScript, files <= 300 lines, functions <= 40, <= 5 params. Fix lint and format findings in your own edit and go on.

## End with a report
Commit sha; the gunner weapon id and its old/new look values; the cue row; tests + results; after2 look.json numbers
(pistol/rifle/gunner at 32 px/m) and the blind dir path; what is not done. Then END.
