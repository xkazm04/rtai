# n32 melee 01c: enemy rounds, the AFTER and the play take (evidence tail of item 1)

Hard stop: report and END **60 minutes after you start** (check `date +%H:%M` first and write the stop time down).
Commit what you produce as soon as it passes; first commit within 25 minutes.
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md` first; `STANDARDS.md` binds.

## Context
Item 1 of lane melee: "enemy pistol and rifle rounds that look and sound different" (owner). Builder 01a
committed the probe `project/dev/melee_n32/round_probe.tscn` and `tools/melee/round_clips.mjs` and rendered the
BEFORE from `71ef7a745` (`build/n32/01-rounds/before/`, masters `C:\Users\kazda\kiro\gtai-masters\n32\melee\01-rounds\`).
Builder 01b committed the change (pistol = short fat amber slug + pop `shot_cop_pistol`; rifle = long thin
straw tracer + star flash + deeper crack `shot_swat_rifle`). Read both commits (`git log --oneline -6`) first.

## Deliver
0. **Fix the blind crop first** (`tools/melee/round_clips*.mjs`, yours to fix): the before judge could see the
   shooter's sprite at the frame edge in all 10 clips (`build/n32/01-rounds/before/blind/*.png`). Crop so NO
   body pixel of the shooter or Rivet is in frame (rounds in flight only, mid-path), view EVERY contact sheet
   yourself with the Read tool to confirm, re-cut the before clips from the existing raw AVIs
   (`build/n32/01-rounds/before/raw`) and fill the gunner's `look.json` row (use the +30 tick stills). Commit.
1. **Wait first** until `git log --oneline -5` shows builder 01d's commit with "rifle tail" in it (01d runs in
   parallel, ~25 min; it clamps the rifle tracer to the muzzle; do step 0 meanwhile). Then
   `node tools/melee/round_clips.mjs --rev=<that commit sha> --label=after` (same seed, same shooters, same crop as before).
   Check every clip with `ffprobe` (2.0 s, audio stream). Look at `look.json` after vs before: the pistol and
   rifle must now differ (length ratio >= 3, width ratio >= 2 at 32 px/m, measured on frames).
2. **The play take** (the owner's mode): `node tools/gauntlet/play_takes.mjs --seed=<pick one where wave 3 has
   both patrol cops and SWAT firing; say which> --wave=3 --seconds=30 --ppm=32 --left=rev:71ef7a745 --right=HEAD
   --out=C:/Users/kazda/kiro/gtai-masters/n32/melee/01-rounds --name=play_wave3`. This mode is the gauntlet with
   `--pick-view`, wheel controls, tilt 70. **The take must carry sound**: check with `ffprobe` whether
   play_takes' mp4s have an audio stream; if they do not, add audio to its pipeline (Godot Movie Maker writes the
   wav into the .avi; keep it through ffmpeg; the side-by-side gets the RIGHT side's audio, plus a separate
   `play_wave3_left_audio.mp4` with the left's). That tool is foes' (`tools/gauntlet/**`): do NOT edit it — copy
   it to `tools/melee/play_takes_audio.mjs` (your file) and change the copy. Check duration 15-40 s with ffprobe.
3. One 64 px/m still per round kind from HEAD (pistol, rifle; and cannon unchanged) beside the same tick of
   `71ef7a745`, one PNG `C:/Users/kazda/kiro/gtai-masters/n32/melee/01-rounds/rounds_64_before_after.png`
   (labelled "main" / "n32"), via the probe at `--ppm=64` (or `node tools/film/compare.mjs`).
4. `frames.json` in `C:/Users/kazda/kiro/gtai-masters/n32/melee/` (create or upsert; best first; entries
   `{ "file", "title", "ppm", "before", "note" }`, `file` relative to that dir): the play take first, then the
   64 px/m still, then one blind clip pair. Delete scratch renders under masters that it does not reference.
5. Append ONE line to `docs/decisions.md` (only you append in this call):
   `- [2026-11-27] DECISION melee n32 item 1: ...` (the look values and the two cue rows, view and audio only,
   which digests moved: expected none — check with the scenario suite once: `node tools/dev/run.mjs` is not
   needed, run `"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd` through the scenarios
   runner and quote its last line).
6. Commit (stage per path): the new tool copy, decisions line. Never commit build/ or masters.

## Rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock is
  `build/n31/godot.lock` (the tools take it themselves; do not hold it yourself around a tool that takes it;
  for your own direct runs: create exclusively `01c <pid> <HH:MM>`, wait while another tag holds it < 30 min,
  remove only yours; a lock whose pid is dead (`tasklist /FI "PID eq <pid>"`) and older than 10 min may be
  removed). Builder 01d holds the lock around its unit tests for a few minutes: wait, do not race it. Rendering `--rendering-driver d3d12`; windowed `--position 0,1440`. Never kill a process you
  did not start (print its CommandLine first). `mem-budget: waiting` = machine full, wait.
- **Allowlist**: `tools/melee/play_takes_audio*.mjs`, `tools/melee/round_clips*.mjs` (fix-only),
  `project/dev/melee_n32/**` (fix-only), `docs/decisions.md` (one appended line), `tools/debt/baseline.json` (only through
  `node tools/debt/debt.mjs --update --accept-regression="dev_loc for n32 melee 01c"` if the ratchet names your files), `build/n32/**`,
  `C:\Users\kazda\kiro\gtai-masters\n32\melee\**`. Anything else: stop and report a NEED. Forbidden: other
  lanes' files (`features/combat/ai/**`, `features/combat/squad/**`, `tools/gauntlet/**`, `features/souls/**`,
  `boot/prologue/**`, `project/dev/gauntlet/**`), `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`.
- Fix lint and format findings in your own edit and go on. No mutate in this call.

## End with a report
Commits, the play take paths + ffprobe durations + audio yes/no, the seed and wave-3 spawn tick on both sides,
what YOU see in the take (pistol vs rifle rounds, at what moments, in one honest sentence of what a player now
feels), look.json before/after, the scenario line, what you could not do. Then END.
