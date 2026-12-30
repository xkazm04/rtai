# n45 judge-kit: report

**Before:** some ten commands by hand for each piece that comes back: log, diff, merge-tree, flag table, films side by side, smells by eye, test map in a tree that may be gone.
**Now:** `node tools/night/judge.mjs <lane>` says it on one page of about 30 lines with at most three pictures, in 8 to 13 s.
**And** `--merge --message="..." --busy=<gate file>` puts a clean lane into the base's worktree and runs lint, the near unit files and the scenarios there, with one verdict line.

No player sees any of this.

## Expected, and whether it held
- *Under 60 s a lane:* held, 8 to 13 s with pictures, 3 s without.
- *The test maps can be asked as they are:* did not hold. They read the checkout they lie in, and a cleaned lane has none. The index is now read from the merged tree in git; the rules stay those of `test_map.mjs` and `scenario_map.mjs`. On all three lanes both ways named the same tests (507, 185, 149 unit files; 20, 26, 5 scenarios).
- *"The reached unit files" is a short list:* did not hold. `king-cars` reaches 508, nearly all through `fighter.gd`.

## Where I left the brief
- `--merge` runs the **near** unit files (changed tests, and those that name a changed file or its class; 15, 64 and 15 on the three lanes), not all reached. The verdict line says `STILL DUE: 493 unit files further off`; `--far` runs them. A full suite is never started by it, only named.
- `--merge` refuses without the governor's `env.sh`, and when plain `git merge` would stop; tables that clash only as text are `night.mjs merge`'s work, and the page says so.
- Without `--owns` the brief's **Owns:** line is read, roughly. That gives a LOOK, never a refusal; an explicit `--owns` does refuse.
- New files under `project/tests/` and `project/dev/` count as nobody's.

## Earlier work found and used
`merge/preview.mjs` (merge-tree, tables row by row), `night/collect.mjs` (takes), `night/lib.mjs`, `night/rehearse.mjs` (red checks), `flags/diff.mjs`, `style/check_gd.mjs` (long functions), `tests/reach_index.mjs`, `tests/engines.mjs` (two engines, one after the other), `film/font.mjs`; the quest paths of the run's `nogo.mjs`. `rehearse` answers for a round in minutes; this one is for one lane in seconds.

## Landed
`tools/night/judge.mjs`, `tools/night/judge_lib.mjs`, three test files beside them, a row each in `AGENTS.md` and `tools/README.md`. Taken back: nothing.
Outside my files: two rows in `tools/tests/tool_tiers.json` (the tests with real git repositories are in the slow tier, like the other night tests), one line in `docs/decisions.md`.

## See it
`node tools/night/judge.mjs king-cars --base=213b34a60`; samples in `C:/Users/kazda/kiro/gtai-masters/n45/judge-kit/`.

## Proof
- The three lanes against `213b34a60`: output below. `stop-turn` is inside that commit, so it is judged against the first parent of its merge.
- A lane with a live worktree (`draw-order`): 3 s without pictures, CLEAN.
- `--merge` for real, on two throwaway branches in my own worktree (deleted since): merged, lint green, 11 unit tests green, 1 scenario green, 2 min 31 s. `int-n45` was not touched.
- Found by the tests and mended: the last picture of a film with few frames a second was asked for after its end; the unit run waited 8 s behind the lint for nothing.

## State
- Lint: all 23 checks pass. Tool tests: fast tier 234 files, slow tier 26 files, exit 0 (3 quarantined ones do not run, as before).
- Judge tests: 11 + 3 + 3 pass. No game code changed, so of the unit files and scenarios only those of the trial merge ran (`test_king_cars_n45`, `test_crowd_readback`, `react_line`).

## Found, not mine
- `project/features/bosses/kronk/kronk_cult_edge.gd:76` (cult-apart): `assert(sheet.decompress() == OK)`. A release build drops the call. Harmless today, because `cultist_parts.png` is imported uncompressed; it breaks the pale edge the day that import setting changes. Mend: call it before the assert.
- The same with `connect()` in `project/dev/car_manners/yield_film.gd:35` and `project/dev/car_manners/yield_probe.gd:57`, `:58`: dev files, not in a release.

## The owner
Nothing to decide.

## Still weak
- "Work inside assert" goes by the names of the calls: a harmless call with an unusual name is reported, and a harmful one called `get_...` is not.
- Changed numbers are found in data tables only, not in constants in scripts.
- Pairs are found by name; a take that holds both sides in one file is listed as "one side only".
- Prose in an **Owns:** line (`block-men`) cannot be judged; then the page says so.

## Output on the three lanes

```
n45-king-cars (8d7c8e322), against 213b34a60 (213b34a60)
1. 3 commit(s), 15 file(s), +579 -8
  b6cb487c6 n45(king-cars): the report
  52bf80ca1 n45(king-cars): one blow a contact, then he pushes; a car wedged at the kerb no longer swings about
  d5821f6ea n45(king-cars): King's car knocks a parked car out of its way, behind --king-cars-n45
  project/features/bosses/: 5 file(s), +198 -2
  project/dev/boss_beat/: 3 file(s), +165 -6
  project/tests/unit/: 2 file(s), +102 -0
  docs/night/2026-12-30/: 2 file(s), +92 -0
  project/data/tables/: 1 file(s), +18 -0
  tools/debt/: 1 file(s), +3 -0
  docs/: 1 file(s), +1 -0
  merges into 213b34a60: cleanly
  worktree: none (only what is committed is judged); REPORT.md: committed
  outside what it owns (read from the brief, roughly): 1
    project/dev/boss_beat/blow_lab.gd
  switch --king-cars-n45: row present
  --king-cars-n45: experiment, default off, sim true (new row)
2. off left, on right
  build/judge/n45-king-cars/film_king_s1.jpg: king_s1_off.mp4 | king_s1_on.mp4
  build/judge/n45-king-cars/stills.jpg: stills: king_s1_tick1010
  one side only: kerb_s5_on.mp4
3. smells: none
4. tests it reaches (not run)
  unit files near it: 15
    node tools/tests/run_unit.mjs --select=test_boss_mind,test_boss_bar_clear,test_boss_room,test_flag_registry,test_gauntlet_boss,test_king_cars_n45,test_kronk_poise,test_kronk_press,test_k
  all the map reaches: 508; the command is in build/judge/n45-king-cars/commands.txt
  scenarios: 20
    node tools/tests/run_scenarios.mjs --only=arena_squad,city_replay,corpse_horde,ghost_attacks,gunplay_fight,moves_fuzz,moves_replay,prologue_checkpoint,quest1_dent,quest1_kerf,quest1_ohm,
judge: n45-king-cars: LOOK: 1 file(s) outside the brief; 2 picture(s); page build/judge/n45-king-cars/judge.txt
```

```
n45-stop-turn (c4c4a5204), already in 213b34a60 by 213b34a60: judged against its first parent 9b10f71b4
1. 2 commit(s), 23 file(s), +736 -3
  c4c4a5204 n45(stop-turn): the report: 50 body flips in ten fights are now none, the fights themselves are the same
  ab4f95080 n45(stop-turn): Rivet stops on his feet and turns a strafe round without flipping, behind --stop-turn-n45
  project/dev/rivet_motion/: 10 file(s), +268 -0
  project/tests/unit/: 2 file(s), +127 -0
  project/features/characters/: 5 file(s), +122 -3
  tools/art/: 1 file(s), +113 -0
  docs/night/2026-12-30/: 2 file(s), +86 -0
  project/data/tables/: 1 file(s), +18 -0
  docs/: 1 file(s), +1 -0
  tools/debt/: 1 file(s), +1 -0
  merges into 9b10f71b4: cleanly
  worktree: none (only what is committed is judged); REPORT.md: committed
  outside what it owns (read from the brief, roughly): 3
    project/features/characters/rivet_stop.gd
    project/features/characters/rivet_stop.gd.uid
    tools/art/rivet_stops.py
  switch --stop-turn-n45: row present
  --stop-turn-n45: experiment, default off, sim false (new row)
2. off left, on right
  build/judge/n45-stop-turn/film_fight_pistol_8s.jpg: fight_pistol_before_8s.mp4 | fight_pistol_after_8s.mp4
  build/judge/n45-stop-turn/stills.jpg: stills: pistol_stop, bare_stop
  one side only: stops_off_on.mp4
3. smells: none
4. tests it reaches (not run)
  unit files near it: 64
    node tools/tests/run_unit.mjs --select=test_arsenal_audit,test_carry_warm,test_cast_flags,test_claw_hold,test_flag_registry,test_guard_view,test_launch_args,test_move_cells,test_plasma_w
  all the map reaches: 149; the command is in build/judge/n45-stop-turn/commands.txt
  scenarios: 5
    node tools/tests/run_scenarios.mjs --only=city_replay,gunplay_fight,moves_replay,react_line,replay_60s
judge: n45-stop-turn: LOOK: 3 file(s) outside the brief; 2 picture(s); page build/judge/n45-stop-turn/judge.txt
```

```
n45-block-men (2328c8c5a), against 213b34a60 (213b34a60)
1. 2 commit(s), 24 file(s), +902 -4
  2328c8c5a n45(block-men): the report: no officer at a roadblock idles any more in thirty chases, and it costs Rivet no more health
  f0341c79a n45(block-men): officers at a roadblock get out behind their cars, aim, fire, leap aside and run after Rivet, off by default
  project/dev/block_men/: 8 file(s), +314 -0
  project/features/police/: 7 file(s), +283 -0
  project/tests/unit/: 2 file(s), +154 -0
  docs/night/2026-12-30/: 2 file(s), +115 -0
  project/data/tables/: 1 file(s), +18 -0
  project/boot/: 2 file(s), +12 -4
  tools/debt/: 1 file(s), +5 -0
  docs/: 1 file(s), +1 -0
  merges into 213b34a60: cleanly
  worktree: none (only what is committed is judged); REPORT.md: committed
  outside what it owns: not judged (no --owns, and no brief whose **Owns:** line names a path)
  switch --block-men-n45: row present
  --block-men-n45: experiment, default off, sim true (new row)
2. off left, on right
  build/judge/n45-block-men/film_city_s5.jpg: city_s5_off.mp4 | city_s5_on.mp4
  build/judge/n45-block-men/stills.jpg: stills: city_s5_still, city_s5_sheet
3. smells: none
4. tests it reaches (not run)
  unit files near it: 15
    node tools/tests/run_unit.mjs --select=test_block_men_n45,test_chase_clean_n45,test_city_cop_sees,test_city_cordon,test_city_dispatch,test_city_feed_rows,test_city_heat,test_flag_registr
  all the map reaches: 185; the command is in build/judge/n45-block-men/commands.txt
  scenarios: 26
    node tools/tests/run_scenarios.mjs --only=autosave_input,car_knocks_rivet,city_replay,gunplay_fight,handheld_focus_pause,moves_fuzz,moves_replay,moves_street,quest1_city_cover,quest1_den
judge: n45-block-men: CLEAN; 2 picture(s); page build/judge/n45-block-men/judge.txt
```
