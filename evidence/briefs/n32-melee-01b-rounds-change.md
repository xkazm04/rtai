# n32 melee 01b: enemy pistol and rifle rounds that look and sound different (the change)

Hard stop: report and END by **01:20**. First commit (the look, tests green) by **00:55**; the sound commit by **01:10**.
You are a builder sub-agent in the worktree `C:\Users\kazda\kiro\gtai-wt\n23-street` (branch `n32-melee`).
Read `AGENTS.md` first; `STANDARDS.md` binds. Another builder (01a) films the BEFORE from a snapshot of
`71ef7a745` at the same time and may hold the lane Godot lock; it does not edit your files.

## The owner (verbatim)
"enemy pistol and rifle rounds that look and sound different". A player under fire must tell, from the
round alone (its streak and its report), whether a patrol cop's pistol or a SWAT rifle is shooting at him.

## What is there (verified by the director)
- `FoeAttacks.equip_round` sets `shot.weapon = w.id` -> `&"pistol"` (patrol cop, 2-round burst), `&"rifle"`
  (SWAT, 3-round), `&"cannon"` (gunner, `shot.size = large`); `shot.spec` is null for these, `from_rivet` false.
  The shared street rifle (`GuardBrain.trigger`, when `own_weapons` is off) carries another id: check it.
- `project/features/combat/shot_draw.gd` `core()/rim()/enemy_ink(size, casing)` pick colour by size only;
  `bare()`/`tracer()` draw every enemy round as the same 9/4 px streak; `flash(..., hostile)` the same muzzle
  polygon colour `EnemyRoundLook.MUZZLE`. Colours: `project/features/combat/enemy_round_look.gd`.
  Find where the streak length (tail) and the muzzle flash shape/size are chosen (`gun_fx_art.gd`,
  `features/fx/noir/muzzle_flash.gd`, `fx_view.gd`) and any casing/brass drawing; tests `tests/unit/test_shot_draw.gd`.
- `project/features/audio/stage_audio.gd` `shot_cue(s)`: no spec cue -> `&"shot_assault_rifle"` (sound `rifle_shot`).
  `project/data/tables/audio_cues.json` already has sound `pistol_shot` (used by the riot cue `shot`). Test
  `tests/unit/test_weapon_shot_cues.gd`.

## The change (director's DECISION on look; colour law binds)
Colour law: red is blood only, cops blue, vermilion only danger/objectives/Rivet's collar, teal only souls,
amber = fire/heat/electric, ice blue = enemy LARGE rounds only. So the cop rounds stay warm, never vermilion,
never teal, never ice blue.
1. **Pistol round** (`weapon == &"pistol"`, not from Rivet): a SHORT, FAT slug: streak about 0.45 m long,
   rim 9 px / core 5 px at 32 px/m (scale as today's code scales), a round head dot, today's amber rim
   `#e08a1e` with the cream core `#ffe6a8`; a small round muzzle puff (about 0.25 m); no casing streak.
2. **Rifle round** (`weapon == &"rifle"`): a LONG, THIN tracer: streak about 1.5 m, rim 4 px / core 2 px,
   no head dot (a pointed head), a paler straw-white core `#fff4d6` on a straw rim `#d8b45a`; a long
   three-pointed (star) muzzle flash about 0.55 m forward; a brass casing flick at the muzzle side per round
   if a casing drawing already exists for Rivet's guns (reuse it, do not invent a new system).
3. Every other enemy round (cannon, rocket, turret, war cannon, shotgun, the shared street rifle) draws
   exactly as today (size look).
   Put the per-weapon look values in `EnemyRoundLook` as typed constants or a small typed lookup
   (`EnemyRoundLook.for_weapon(id) -> ` a look with length_m, rim_px, core_px, head_dot, colours, flash kind),
   keep `shot_draw.gd` under 200 lines (split a helper file if needed; it is yours).
4. **Sound**: new cue rows in `audio_cues.json` (sorted keys, schema-valid; copy the `shot_assault_rifle`
   row's shape): `shot_cop_pistol` -> sound `pistol_shot`, pitch 1.0, gain -3, pitch_jitter 0.06, cooldown 2;
   `shot_swat_rifle` -> sound `rifle_shot`, pitch 0.9, gain -3, pitch_jitter 0.04, cooldown 2 (a deeper,
   heavier crack than the pistol's pop). `StageAudio.shot_cue`: a non-Rivet round with weapon `pistol` ->
   `shot_cop_pistol`, `rifle` -> `shot_swat_rifle`, before the default. No new sound files, no voices.
   Keep `shot_assault_rifle` as the default for everything else.
5. Tests (GUT, `tests/unit/`): the pistol and rifle looks differ (length ratio >= 3, width ratio >= 2), neither
   colour is vermilion/teal/ice-blue (check hue against `Ink`/`EnemyRoundLook.LARGE_*` constants), other weapons
   keep today's look; `shot_cue` returns the two new ids for those weapons and `shot_assault_rifle` for the
   rest. Existing tests that pin the old shared look: update them deliberately and say which in the commit.
6. This is view + audio only: **no sim digest may move**. Run `node tools/tests/run_unit.mjs --changed` and the
   scenario suite once at the end (`"$GODOT_BIN" --headless --path project -s res://tests/run_scenarios.gd`
   through `node tools/dev/run.mjs` or the scenarios runner); if a digest moves, stop and report why.
7. Before each commit: `node tools/lint/lint.mjs` and `node tools/gate/quick.mjs` (budget ~12 min for the
   pre-commit hook on this shared machine). Then the look check: render ONE 64 px/m still of a pistol round and a
   rifle round in flight from HEAD with `node tools/film/film.mjs` (`--rev=HEAD`) or 01a's probe
   `project/dev/melee_n32/round_probe.tscn` if it is committed by then; save to
   `build/n32/01-rounds/after/look_64.png` and say in your report what it shows (lengths in px measured on the frame).
8. After the look commit: `node tools/mutate/mutate.mjs --file=project/features/combat/shot_draw.gd --max=20
   --lines=<your changed lines> --tests=test_shot_draw` (time budget 15 min; skip if past 01:05) and quote
   killed/(killed+survived).

## Rules
- `export APPDATA=C:/Users/kazda/kiro/gtai-n32/appdata/melee` before every Godot run. Lane lock
  `build/n32/godot.lock` around every Godot run (create exclusively, one line `01b <pid> <HH:MM>`; if another
  tag holds it and it is younger than 30 min, wait and retry every 30 s; remove only your own:
  `grep -q "^01b " build/n32/godot.lock && rm build/n32/godot.lock`). The test runner and film tools launch
  Godot: hold the lock for their whole run. Rendering: `--rendering-driver d3d12`; windowed `--position 0,1440`.
  Never kill a process you did not start.
- **Allowlist** (anything else: stop and report a NEED): `project/features/combat/shot_draw.gd`,
  `project/features/combat/enemy_round_look.gd`, a new helper beside them, `project/features/combat/weapons/gun_fx_art.gd`,
  `project/features/fx/noir/muzzle_flash.gd`, `project/features/audio/stage_audio.gd`,
  `project/data/tables/audio_cues.json`, their tests under `project/tests/unit/`, `build/n32/**`.
  Forbidden: `features/combat/ai/**`, `features/combat/squad/**` (foes'), `features/souls/**`, `boot/prologue/**`,
  `project/dev/gauntlet/**`, `enemies.json`, damage/cadence numbers of any weapon, `project/dev/melee_n32/**`
  and `tools/melee/round_clips*` (01a's), `docs/decisions.md`, `JOURNAL.md`, `REPORT.md`.
- Stage per path, `git commit -- <paths>`, commit `.uid` with new `.gd`. No `git add -A/./-u`, no stash, no amend,
  no rebase, no reset --hard, no push, never `--no-verify`. Stale class cache in the hook: run a Godot `--import`
  through `runGodot` and commit again.
- Fix lint and format findings in your own edit and go on.

## End with a report
Files, commits (sha), commands + results (unit, scenarios, lint, mutate score), the measured 64 px/m lengths,
what you could not do. Then END.
