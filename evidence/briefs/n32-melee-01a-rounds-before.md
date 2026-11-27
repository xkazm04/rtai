# n32 melee 01a: enemy rounds, the BEFORE kit (measure the complaint on main)

Hard stop: report and END by **01:05**. Commit each finished part as soon as its checks pass; first commit by **00:45**.
You are a builder sub-agent in the worktree `C:\Users\kazda\kiro\gtai-wt\n23-street` (branch `n32-melee`, base `71ef7a745` = main).
Read `AGENTS.md` (commands, top rules) first; `STANDARDS.md` binds.

## The owner's complaint
"enemy pistol and rifle rounds that look and sound different". Today `project/features/combat/shot_draw.gd`
draws every small enemy round the same (`enemy_ink(size, casing)`, colours in `features/combat/enemy_round_look.gd`)
and `features/audio/stage_audio.gd` `shot_cue()` gives every enemy gun without a row `shot_cue` the same
`shot_assault_rifle` cue. Since n31 the patrol cop fires a pistol (2-round), SWAT a rifle (3-round), the gunner a
cannon (large, ice blue) (`enemies.json` `weapon`, `features/combat/squad/foe_own_gun.gd`). The only difference
is rhythm. Another builder (01b) changes the look and sound IN THIS TREE while you work: **everything you film
for "before" must come from commit `71ef7a745`, never the live tree** (use the film tools' `--rev=` snapshot, see
`tools/README.md` "Queue films while you edit", or `tools/gauntlet/rev_tree.mjs`; copy your new probe scene into
that snapshot if it is not in the commit).

## What to deliver
A. **Probe scene** `project/dev/melee_n32/round_probe.tscn` + `.gd` (+ `.uid`): a fixed-seed stage (look at
   `project/dev/enemy_ai/`, `project/dev/gunplay/`, `project/dev/melee_n31/` for reusable pieces) where ONE patrol cop,
   ONE SWAT and ONE gunner each fire at Rivet (Rivet invulnerable or a dummy target, standing still) on scripted
   input, one shooter at a time, at a set `--shooter=cop|swat|gunner`, `--ppm=64|32`, tilt 70, 1080p, and the real
   game's FX view and StageAudio (so the rounds are drawn by the real `ShotDraw` and the real cues play).
   Declare its `const KNOWN_FLAGS` and `const RUN_TICKS`. It must run through `node tools/dev/run.mjs` /
   `runGodot` (never a raw Godot). Lint-clean (`node tools/lint/lint.mjs`), typed, files <= 200 LOC, functions <= 40 lines.
B. **A tool** `tools/melee/round_clips.mjs` (+ a small `.test.mjs` for its pure parts): for `--rev=<commit>`
   and `--label=before|after`, renders with Godot Movie Maker (video WITH audio: `--write-movie <file>.avi`
   gives a wav track) through `runGodot`, then ffmpeg:
   - per shooter a 64 px/m take of 6-8 s -> `C:\Users\kazda\kiro\gtai-masters\n32\melee\01-rounds\<label>_64_<shooter>.mp4` (with sound);
   - **10 blind clips** of 2.0 s each, rounds only: cropped so the shooter's body is NOT in frame (only the
     rounds in flight and their muzzle side edge if unavoidable), with sound, named `blind_<label>_<NN>.mp4`
     (NN 01..10, shooter order shuffled with a fixed seed, at least 3 of each of cop/swat, rest gunner), plus
     for each clip a contact sheet `blind_<label>_<NN>.png` (8 frames across the 2 s) and an audio descriptor
     `blind_<label>_<NN>.audio.json` (per report: onset s, duration ms above -30 dB, peak dB, spectral
     centroid Hz via ffmpeg `aspectralstats` or numpy) into `build/n32/01-rounds/<label>/blind/`;
   - the answer key `build/n32/01-rounds/<label>/key.json` (NN -> shooter) in a SEPARATE dir from the clips.
   - a numbers file `build/n32/01-rounds/<label>/look.json`: per shooter, at 32 and 64 px/m, the drawn round's
     length and width in px and its core/rim colours, measured on frames (not from code constants).
   Check every clip with `ffprobe` (duration, an audio stream present) before you call it done.
C. Run B for `--rev=71ef7a745 --label=before`. Commit A+B (stage per path, `git commit -- <paths>`), with the
   probe's `.uid`. Do NOT commit build/ or masters files.

## Rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. One Godot at a time for
  the lane: take the lane lock `build/n32/godot.lock` (create exclusively: one line `01a <pid> <HH:MM>`; if it
  exists and is younger than 30 min, wait and retry every 30 s; remove only your own:
  `grep -q "^01a " build/n32/godot.lock && rm build/n32/godot.lock`). Rendering runs add `--rendering-driver d3d12`;
  any windowed run `--position 0,1440`. Never kill a process you did not start (print its CommandLine first).
- A `mem-budget: waiting` line means the machine is full: wait, it is not a hang.
- **Allowlist** (anything else: stop and report a NEED): `project/dev/melee_n32/**`, `tools/melee/round_clips*.mjs`,
  `build/n32/**`, `C:\Users\kazda\kiro\gtai-masters\n32\melee\01-rounds\**`. Forbidden: everything of the other
  lanes (`features/combat/ai/**`, `features/combat/squad/**`, `features/souls/**`, `boot/prologue/**`,
  `project/dev/gauntlet/**`), `shot_draw.gd`, `enemy_round_look.gd`, `audio_cues.json`, `weapons.json`
  (01b edits those), `docs/decisions.md`, `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no `git stash`, no amend, no rebase, no `reset --hard`, no push. Never `--no-verify`. If the
  pre-commit hook fails on a stale class cache, run a Godot `--import` (through `runGodot`) and commit again.
- Fix lint and format findings in your own edit and go on.
- No mutate in this call.

## End with a report
Files, commits (sha), what you ran (commands + the `tools/lib/dev_verdict.mjs` line), the `look.json` numbers,
the paths of the blind clips/sheets/descriptors and the key, what you could not do. Then END.
