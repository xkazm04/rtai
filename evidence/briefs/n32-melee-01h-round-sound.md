# n32 melee 01h: the cop pistol and the SWAT rifle SOUND different (existing bank, cue rows only)

Hard stop: report and END **30 minutes after you start** (run `date +%H:%M` first, write the stop time down).
Commit by minute 22 at the latest (pre-commit hook ~10 min; never end with a commit in the hook).
Worktree `C:\Users\kazda\kiro\gtai-wt\n23-street`, branch `n32-melee`. Read `AGENTS.md`; `STANDARDS.md` binds.
Another builder (02f) holds the lane's Godot for stills: you are CODE-ONLY plus ffmpeg, except one short unit run.

## The complaint, measured
Owner: "enemy pistol and rifle rounds that look and sound different". The look is done (blind judge 10/10 on
`build/n32/01-rounds/after2/`). The sound is not: a blind judge listening to the after2 clips could not tell the
pistol from the rifle: shot events overlap in length (205-555 ms) and spectral centroid (2.2-3.4 kHz); only the
gunner's cannon skews low (1.1-2.0 kHz). Today (`project/data/tables/audio_cues.json`):
`shot_cop_pistol` = pistol_shot pitch 1.0 gain -3 jitter 0.06 takes 4; `shot_swat_rifle` = rifle_shot pitch 0.9
gain -3 jitter 0.04 takes 3; `shot_gunner_cannon` = rifle_shot pitch 0.6 gain 0 (keep the cannon as is).
Routing: `StageAudio.shot_cue` (`project/features/audio/stage_audio.gd:~95`). Files: `project/assets/audio/sfx/`
(`pistol_shot_01..04.wav`, `rifle_shot_01..03.wav`, `nailgun_shot_*` = Gloria's, not an enemy's).

## Deliver
1. Read how StageAudio plays a cue (pitch_scale, volume_db, takes = which `_0N` files, jitter) so your offline model
   is exact: Godot `pitch_scale` p resamples (speed and pitch together, length / p). Model a played take with ffmpeg:
   `-af asetrate=<sr*p>,aresample=<sr>,volume=<gain>dB`.
2. Pick new values for the PISTOL and the RIFLE rows only (pitch, gain_db, pitch_jitter, takes) from the existing
   bank, so the two separate on BOTH axes: the pistol a light short snap (e.g. pistol_shot pitch ~1.25-1.4, gain -6),
   the rifle a heavier longer crack (e.g. rifle_shot pitch ~0.85-0.95, gain -2..-3); the cannon stays the heaviest
   (pitch 0.6, gain 0) — the rifle must stay clearly above it in centroid. Your call inside these bounds; one
   reason per value in the row's `doc`.
3. Offline proof `evidence/n32-melee/01-rounds/sound_offline.md`: for every take of each of the three cues at the
   extremes of its jitter (pitch*(1-j), pitch*(1+j)), the modelled length (to -40 dB) and spectral centroid
   (ffmpeg `aspectralstats` mean centroid, or a small node FFT on the wav: say which). Bars: pistol max length <
   rifle min length, and pistol min centroid > rifle max centroid > cannon max centroid (no overlap on either axis).
   Write the before rows too (today's values) so the table shows the overlap you removed.
4. Tests: if any unit test pins these rows (`grep -rn "shot_cop_pistol\|shot_swat_rifle" project/tests`), update it
   to the new values; add a test that asserts the ordering (pistol pitch > rifle pitch > cannon pitch, pistol gain <
   rifle gain) so a later edit cannot collapse them. Run
   `node tools/tests/run_unit.mjs --select=<those test basenames>` (it takes the lane Godot briefly: if
   `build/n31/godot.lock` is held by `02f`, WAIT for it) and `node tools/lint/lint.mjs`.
5. Commit (stage per path; `git commit -m "n32 melee 01h: pistol and rifle cues apart ..." -- <paths>`). Do NOT
   render clips; the director runs `tools/melee/round_clips.mjs` afterwards.

## Rules
- `export GODOT_BIN=C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe` and
  `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Never kill a process you did
  not start. Lane lock: never remove a live one.
- **Allowlist**: `project/data/tables/audio_cues.json` (rows `shot_cop_pistol`, `shot_swat_rifle` only),
  `project/tests/unit/test_enemy_round_look.gd` or a new `project/tests/unit/test_enemy_shot_cues.gd` (+ its `.uid`
  from a Godot import, or the one `run_unit` writes), `evidence/n32-melee/01-rounds/sound_offline.md`,
  `build/n32/01-sound/**` (scratch). Anything else: stop and report a NEED. No new sound files, no voices.
  Forbidden: other lanes' files, `docs/decisions.md`, `JOURNAL.md`, `REPORT.md`, every `rivet_*` / `melee_*` file
  (02f works there), `enemies.json`, cadence or damage values.
- No `git add -A/./-u`, no stash, no amend, no rebase, no reset --hard, no push, never `--no-verify`. No mutate.
- Fix lint and format findings in your own edit and go on.

## End with a report
Commit sha, the new rows, the offline table (before and after, bars met or not), tests run, what is not done. Then END.
