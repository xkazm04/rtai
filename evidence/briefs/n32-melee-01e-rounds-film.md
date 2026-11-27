# n32 melee 01e: enemy rounds, the AFTER clips and the play take with sound (evidence tail of item 1)

Hard stop: report and END **45 minutes after you start** (run `date +%H:%M` first, write the stop time down).
First commit (if you have anything to commit) within 25 minutes. You are the ONLY Godot-heavy user in this lane
while you run (another builder, 01f, edits code only and runs one short unit test near its end under the lane lock).
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md` first; `STANDARDS.md` binds.

## Context
Owner: "enemy pistol and rifle rounds that look and sound different". Done already (read `git log --oneline -12`):
596ab6dd2 (pistol = short fat amber slug + pop cue `shot_cop_pistol`; rifle = long thin straw tracer + star flash +
deeper crack `shot_swat_rifle`), d256cf28a (rifle tail clamped to the muzzle), 3a99b8c4b + 0e857b2f4 (probe
`project/dev/melee_n32/round_probe.tscn`, `tools/melee/round_clips.mjs`, shooter-free crop, before rendered under
`build/n32/01-rounds/before/`), 3c216d727 (`tools/melee/play_takes_audio.mjs` = foes' play_takes + Movie Maker
sound, `round_clips --keep`; play_takes_audio was NEVER run yet). The after is partial: `build/n32/01-rounds/after/cop`
rendered, swat and gunner not. Use rev `d256cf28a` for the after (the last product change to rounds).

## Deliver, in this order (stop at the hard stop wherever you are, and report)
1. `node tools/melee/round_clips.mjs --rev=d256cf28a --label=after --keep` (read the header for the exact flags
   first). Then check every after clip with `ffprobe` (2.0 s, audio stream present), view EVERY after blind
   contact sheet with the Read tool (no shooter/Rivet body pixel in frame; rounds visible), and read `look.json`
   after vs before: bars pistol vs rifle drawn length ratio >= 3 and width ratio >= 2 at 32 px/m. Write them down.
2. **The play take** with sound: `node tools/melee/play_takes_audio.mjs --seed=4 --wave=3 --seconds=30 --ppm=32
   --left=rev:71ef7a745 --right=rev:d256cf28a --out=C:/Users/kazda/kiro/gtai-masters/n32/melee/01-rounds
   --name=play_wave3` (seed 4 = 3 patrol cops + 3 SWAT in wave 3 by the gauntlet composer; report the wave-3 spawn
   tick on both sides from its summary). This is its first run: if it fails, fix the copy (`tools/melee/play_takes_audio.mjs`
   is yours) and re-run; commit the fix. `ffprobe` every output: duration 15-40 s, `_side.mp4` and `_right.mp4`
   carry an audio stream, `_left_audio.mp4` too. Extract 4 frames from `_side.mp4` at moments where rounds fly
   (ffmpeg `-ss`), look at them with Read, and say honestly whether a pistol slug and a rifle tracer are both
   visible and tell apart at 32 px/m in real play.
3. One PNG `C:/Users/kazda/kiro/gtai-masters/n32/melee/01-rounds/rounds_64_before_after.png`: 64 px/m, same tick,
   pistol / rifle / cannon from the before (71ef7a745) above the after (d256cf28a), labelled "main" / "n32"
   (from the probe's 64 px/m stills that round_clips writes, or `tools/film/compare.mjs`; ffmpeg vstack + drawtext is fine).
4. `C:/Users/kazda/kiro/gtai-masters/n32/melee/frames.json` (create/upsert; best first; entries
   `{ "file", "title", "ppm", "before", "note" }`, `file` relative to that dir): play_wave3_side first, the 64 px/m
   PNG, then the before_64 clips. Delete scratch renders under masters that it does not reference.
5. Append ONE line to `docs/decisions.md` (only you append in this call):
   `- [2026-11-27] DECISION melee n32 item 1: ...` (pistol slug 0.45 m 9/5 px amber #e08a1e rim on #ffe6a8 + puff,
   cue shot_cop_pistol = bank pistol_shot; rifle tracer 1.5 m 4/2 px straw #d8b45a on #fff4d6, star flash, cue
   shot_swat_rifle = rifle_shot pitch 0.9, tail clamped to the muzzle; cannon unchanged ice blue; view and audio only,
   no digest moved (596ab6dd2's scenario run: 68 pass)). Commit it (stage per path).

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every tool run. The tools take the lane lock
  `build/n31/godot.lock` themselves (do NOT hold it around them). Your own direct Godot runs (if any): create the
  lock exclusively `01e <pid> <HH:MM>`, remove it in a trap. A lock whose pid is dead (`tasklist /FI "PID eq <pid>"`)
  and older than 10 min may be removed. Windowed runs `--position 0,1440`, rendering `--rendering-driver d3d12`.
  Never kill a process you did not start. `mem-budget: waiting` = machine full, wait. Long tool runs: run them in
  the background with an out file and poll it, so a stall does not eat your hour.
- **Allowlist**: `tools/melee/play_takes_audio*.mjs`, `tools/melee/round_clips*.mjs` (fix-only),
  `project/dev/melee_n32/round_probe*` (fix-only), `docs/decisions.md` (one appended line), `tools/debt/baseline.json`
  (only via `node tools/debt/debt.mjs --update --accept-regression="dev_loc for n32 melee 01e"` if the ratchet names
  your files), `build/n32/**`, `C:\Users\kazda\kiro\gtai-masters\n32\melee\**`. Anything else: stop and report a NEED.
  Forbidden: `project/features/**` (builder 01f edits `shot_draw.gd`), other lanes' files (`features/combat/ai/**`,
  `features/combat/squad/**`, `tools/gauntlet/**`, `features/souls/**`, `boot/prologue/**`, `project/dev/gauntlet/**`),
  `JOURNAL.md`, `REPORT.md`.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. Use
  `git commit -- <paths>` (another builder commits in this tree too). No mutate. Fix lint and format findings in
  your own edit and go on.

## End with a report
Commits; the after clip list with ffprobe durations and audio yes/no; look.json before/after numbers vs the bars;
play take paths + ffprobe durations + audio yes/no; wave-3 spawn tick on both sides; what YOU see in the 4 frames
(one honest sentence of what a player now notices); what you could not do. Then END.
