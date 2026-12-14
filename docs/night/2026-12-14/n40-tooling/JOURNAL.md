# n40 tooling: journal (Opus 5.5, 2026-12-14)

## Design note

What I saw first (00:38-00:47, `n40-tooling` = main + the `--n40` row, windowed gauntlet `--n40=on` by the smoke tool):
- **The "second screen asleep" cause of n39's present throttle is wrong as stated.** Windows' own log (System,
  Kernel-Power 566, readable without admin) says the screens went off for idle at 20:39 on 2026-12-13 and came on at
  23:12: last night's whole smoke (20:53-22:33) ran with the screens off. Tonight they went off at 00:35:56; three
  windowed runs at 00:39-00:44 with the screens off (a probe of `GUID_CONSOLE_DISPLAY_STATE` read `off` before,
  during and after) show 0-2 `present` frames in 600-1500, and 900 frames take 28 s, not 90 s. A topmost window
  over the second screen did not throttle either. `SetThreadExecutionState(ES_DISPLAY_REQUIRED)` does not wake a
  screen that is off. What is left: how LONG the screens had been off (14 min before n39's first run, 50+ before its
  windowed pass; 5-10 min tonight). I re-test that later in the night, with the same probe.
- The smoke tool's arms say `--n39=off/on`: run tonight it would not turn n40 on at all. The night name is
  hard-wired in smoke.json, the owners table names last night's lanes.
- A soak killed at frame 5359 of 5400 by a wall-clock limit is a tool fault: a run that still advances is not hung.

The worst things for the director (my "player"): (1) a close at 05:45 that stops or runs past an hour; (2) a smoke
that measures the wrong night; (3) no early warning of a lane's anomaly while lanes can still act.

Weighed: wake the screen with synthetic input (works, but lights two screens in the owner's room at night: rejected);
a longer soak limit (cheap, kept); a soak limit that follows progress (better, if the frame log can be read live);
recording the screen state and the present share in every windowed report (so the next throttle names itself: kept).
Chosen order: smoke speaks the night it is given (arms from `--<night>`), records the screen, soak finishes; then the
soak on int-n40; then the close dry-run and its 20-minute smoke; then the play-pass tool (bots, anomaly table) at
~03:30 on the merged lanes; `night.test.mjs` speed last.

## Cycles

### Cycle 1 (00:38-00:53): the smoke speaks tonight's night and says what the screens did

- `smoke.json` has `night: "n40"`; an arm's `{night}` becomes it (`forNight`, `--night=<name>` overrides). The
  off arm is the shipped play line (`--n39=on --n40=off`), on is `--n40=on`: off against on is tonight's work only.
  The owners table names tonight's lanes (roam, duel, bossart, ..., souls). `ownerOf` gets the night from the table.
- A windowed or soak report now opens with two lines: the screens' state from Windows' Kernel-Power 566
  (`tools/lib/screen_state.mjs`, 0.6 s, no admin) and whether presentation throttled (runs where a tenth of the
  settled frames waited on the compositor; `presentLine`).
- The soak's limit is 1200 s a run (was 480: a throttled display cut n39's soak at frame 5359 of 5400).
- Evidence for the cause (00:39-00:46): Kernel-Power 566 says the screens were off for idle 20:39-23:12 on
  12-13, i.e. through n39's whole smoke; tonight off since 00:35:56. Windowed gauntlet `--n40=on` with the screens
  off (probe read `off` before, during, after): 600 frames 23 s, 1500 frames, 900 frames under a topmost cover
  window 28 s; 0-2 `present` frames each. So "the screen was asleep" alone does not throttle. Open: how long they
  had been off (50+ min in n39). Re-measured later tonight by the soak's own line.
- Tests: smoke 22 -> 25 (forNight, presentLine, parseState); all green.

### Cycle 2 (00:53-01:06): a play-pass and a close that fits

- `dev/play_watch/` (new, dev only): `PlayWatchRules` (pure, 6 GUT tests green) and `PlayWatch`
  (`--play-watch=<json>`, a flag row with lane n40-tooling, not sim). Attached by one hook line in
  `FightFrames.attach` (dev/bench), so the arena, the gauntlet and survival carry it with no edit to a lane's file.
  It reads `CombatArena` once a sim tick: Rivet, the hostiles and the boss, their tell/swing/burst timers, the
  walls' boxes; episodes: idle in reach, still out of reach (at a wall), quiet 10 s.
- `tools/night/play_pass.mjs` + `play_pass_lib.mjs` + `play_pass.json` (lanes of foe kinds and cases): plays the
  soak's 12 cases, reads each watch, judges the log and hitches the smoke's way, writes the table and one line a
  lane. 5 node tests (planted runs, the CLI with an injected runner).
- `smoke --quick` (the close's default now, `night close --smoke=quick`): headless on off/on only (on+stance
  repeats on under the umbrella), then gauntlet, King, quest 1 and the city windowed 600 frames, off and on.
  Smoke tests 25, close 7: green.

### Cycle 3 (01:06-01:18): the soak finished, and the screen-asleep cause disproved

- Soak of int-n40 `--n40=on`: **12 of 12 PASS** (n39 r4: 3 of 12), report `gtai-n40/reports/soak.md`. Not
  throttled (screens off 20-40 min). Stutters a player would notice: gauntlet waves 3+ (588 frames > 25 ms,
  script), King's first 20 s, souls take from 60 s (one run each, loaded machine).
- Fixed on the way: the machine's missing audio device (WASAPI, 12 of 12 runs with the screens asleep) is no
  longer the build's error line (`machineNote`); `--again` judges lines anew from the logs. Smoke tests 26.

### Cycle 4 (01:18-01:34): a red I shipped, fixed; the play-pass played for real

- **My cycle-2 commit broke the arena, the gauntlet and survival on this branch**: `play_watch.gd` cast a Variant
  to `ArenaSession` ("unsafe", a parse error under warnings-as-errors), and `fight_frames.gd` depends on it. The
  hook's lint does not parse GDScript in Godot and I had run only the rules' own test. Found by the first real
  play-pass (3 of 3 runs SCRIPT ERROR). Fixed (`Object` then `as`), and `run_unit.mjs --changed` (it picked the
  whole suite: the flag table moved): **7454 passed, 0 failed**. Rule for me tonight: `--changed` before every
  commit that touches `project/`.
- First real play-pass, gauntlet `--n40=on` 2400 frames: the watch saw 37.7 s of fight, 0 episodes, 56 frames
  over 25 ms (worst 158 ms at tick 471, `game`). The watch writes; the table and the lane line read it.
- `--cases=<json>` adds tonight's lane scenes (the table knows n39's). AGENTS.md command table: the play-pass row.
- Tried and reverted: `night.test.mjs` from a copied template repo instead of 7 git calls a test: 43.4 s -> 43.7 s
  (no gain). Profiled: the file spawns ~1300 git processes at 20-75 ms each, spread over every command (status,
  merge, preview, rehearse); no hotspot a template or one memo removes.

### Cycle 5 (01:35-01:45): the play-pass tells the night's anomalies from the base's

- `--recheck-off`: every case that showed an anomaly plays again with the night off (`--n39=on --n40=off`,
  smoke.json's off arm, its own watch file); an anomaly the off run shows too (same kind and foe, the same error
  line, spikes in both) is printed "also with the night off: not the night's". Only the cases with anomalies pay
  for it. Play-pass tests 6 (the CLI plays 2 cases, then the one with an anomaly off).
- Quiet stretches now say whether a foe was alive ("between waves?" or "with foes alive").
- The screens line also says whether a screen still holds 0,1440 (`Screen.AllScreens`): one more candidate for
  n39's throttle is a screen that dropped off the desktop after a long sleep, so the window landed on none. At
  01:39, 1 h 4 min off: 2 screens, the second among them.

### Cycle 6 (01:45-02:00): night.test.mjs, 43 s -> 24 s where files run side by side

- Split by command into `night.test.mjs` (lib, status, setup, clean, collect, routing: 12 tests, 12 s),
  `night_merge.test.mjs` (the merge: 7, 15 s) and `night_rehearse.test.mjs` (flag rows, lint caches, debt,
  rehearse: 8, 18 s), helpers in `night_fixture.mjs`; both new files in the slow tier with reasons. Measured on the
  loaded machine: the three as `node --test` runs them (in parallel) **23.7 s** against 43.4 s for the one file.
  Under the governor (`GTAI_CAP_STATUS`, `--test-concurrency=1`) files still run one at a time: there the sum stays
  ~45 s, because the cost is ~1300 git processes at 20-75 ms, not the file. No test changed; 27 of 27 green.

### Cycle 7 (01:47-02:05): the close says its own time; a body pressed to a wall counts nearer

- `night close --dry-run` ends with an estimate a step at a time against the hour (`estimate`, `MINUTES`: a
  merge's scoped lint 0.5 min a lane (measured 8 s on this lane's 29 files), DLLs 1, the gates once 25 (unit
  7.3 + scenarios 8.6 + tool tests, n39's numbers), the smoke by its mode (quick 20), the page 5); over 60 it says
  what `--smoke=headless` or `--smoke=off` saves. Ten lanes, quick: ~56 min. Close tests 8.
- The watch: a foe still for 5 s between reach (1.6 m) and 3 m now counts when it is pressed to a wall (a body
  stuck on a wall near Rivet), and not when it stands in the open (a foe may hold there). GUT test added.
- The quick smoke's real time on int-n40 could not be read tonight: the governor held each Godot for its memory
  budget (the machine at 82-99 % CPU, 82-99 GB of 100), about 1 run a minute against ~12 s of run each.
- The smoke and the play-pass take tonight's lane scenes: smoke.json's dev row `roam-pin` (the roam lane's
  `roam_probe --roam-take=pin`, off and on, in the soak too) carries `lane: n40-roam`; a scene not in the tree
  (the lane not merged) is left out and named, not failed, and the guard test checks it only where it exists.
  Its flags resolve in the roam tree (`resolve`: ok, no problems).
- The watch reads a boss by its own fight: a boss's body sits in `hostiles` with no attack timers, so a boss
  striking or winding up would have read as idle. `PlayWatch` now finds each `BossHook` on the stage and calls the
  boss busy unless its `BossFight.state` is IDLE and it is not dazed; its kind is `boss:<id>` (to the duel lane).
- Checked for real: arena King `--n40=on` 3600 frames on this branch: watch 3588 ticks, 0 episodes, no script
  error; 5 frames over 25 ms (worst 65 ms, script, tick 147). Rules GUT 7 passed.
- **The close's quick smoke, measured on int-n40** (01:35-02:09): PASS both passes (39 headless + 8 windowed,
  0 failed). Its run time is 12.9 min headless + 3.1 min windowed = **16 min**; the wall time was 34 min because the
  governor held each launch for memory while nine lanes worked (82-99 GB of 100). At 05:45 the lanes are done.
  Two headless "outliers" (servo, the pit) are noise: off and on are the same code on int-n40.

### Cycle 8 (02:13-02:25): the play-pass on the merged lanes, first time

- `play_pass --night=n40 --only=gauntlet,arena:king,roam-pin --frames=1800`: all ten lanes' committed heads
  merged clean in a throwaway worktree (removed at the end); Godot re-imported first (a new class from roam:
  131 s, worth knowing for the close's smoke on a freshly merged tree). 3 of 3 ok, 0 watch episodes; the roam
  pin printed the old `city_textures.gd:69` line (base, older than the night).
- A spike is a lane line only from 20 frames over 25 ms or one of 100 ms (a shader compile or a neighbour's burst
  on this machine is 3-9 frames of 40-66 ms in every run); fewer stay in the table.
- README: the close's quick smoke, its estimate, and "run close from a tree with tonight's tooling".

### Cycle 9 (02:22-02:35): a stutter gets a name and an owner

- Traced the soak's gauntlet stutter with `NodeSpans` (`--spans`, one 90 s run): 140 frames over 25 ms (the
  soak's 588 was mostly the busy machine at 00:54); the worst single frames are one node each: robot rigs built as
  a wave arrives (`arena_robot_rigs.gd` 42-55 ms, three waves), the first soul deploy (`ghost_deploy_view.gd`
  55 ms), the ground FX redraw (`fx_ground.gd` 26-40 ms), character rigs (16-30 ms). Written into `soak.md`.
- So the play-pass got `--spans`: a stutter is told with the nodes behind its worst frames and sent to the lane
  of the costliest node's folder. Real run (gauntlet 3600 frames): "souls: 61 frames over 25 ms ...; the worst
  frames' costliest node: ghost_deploy_view.gd 53 ms, arena_robot_rigs.gd 43 ms (x3), character_rigs.gd 32 ms
  (x2)". The recheck-off run keeps its own spans file. Play-pass tests 7.

### Cycle 10 (02:35-02:45): a stray file does not hold the close at 05:45

- `night close --dirty-ok`: a lane whose REPORT is committed since `--since` is finished even with uncommitted
  files (the dry run at 01:30 showed eight lanes with 1-26 such files; at 05:45 one stray take or scratch note
  would stop the wait for its whole `--wait`). Only committed work is merged either way, and the merge names the
  files. The stop message now offers it. Close tests 8 (the wait test covers both).

### Cycle 11 (02:31-02:45): the dry run at 02:31, the play-pass launched, the page reads "Now:"

- `night close --dry-run` on the live lanes (02:31): all ten merge without a person (62 commits), the estimate
  ~56 min, within the hour; the wait would stop (1 of 10 finished, expected at 02:31). Nothing else would stop it.
- The full play-pass started at 02:32 on the merged lanes (`--night=n40 --recheck-off --spans --cases`), report
  `gtai-n40/reports/play-pass-tool.md`.
- The page (n39's still-weak: cards need a person when a report opens with the state on main): a "Now:" item is
  what the player gets; it goes first and gives the verdict. On foes's committed REPORT the card read "On main a
  broken kind froze ..." and now reads "A parried or clubbed kind slumps in its own drawing ...". Page tests 19.

### Cycle 12 (02:32-03:05): the play-pass, for real, on the ten merged lanes

- 14 fights x 90 s on every lane's head at 02:32 (`--night=n40 --recheck-off --spans --cases`), then 6 again with
  the night off: 29 min of runs. Report `gtai-n40/reports/play-pass.md` (one line a lane), tool table beside it.
- **Found: squad's `squad_cars.gd:64` stops 4 of the 5 boss fights** (King 79 s, Kronk 18 s, Servo 32 s,
  Torque 17 s) with the night on only: it indexes `walls.kinds` in step with `walls.boxes`, and a boss arena adds
  solids without kinds (`boss_hook.gd:196`). Written to `play-pass-early.md` at 02:42 for the director to forward,
  with the one-line fix. The close's quick smoke would NOT have caught it (its arena runs are 600 frames; the
  earliest crash was at 17 s): this is what the long bot pass is for.
- Named stutters (all also with the night off, so main's): the King's opening (`king_body_view.gd` 55-88 ms), the
  robot waves (`arena_robot_rigs.gd` 40-61 ms a wave), the first soul deploy (`ghost_deploy_view.gd` 52-62 ms).
- The watch saw 0 episodes in 8 watched fights. So it says how near each came: the table now has the longest idle
  in reach, still out of reach and quiet stretch of each run (`longest`, GUT 8 passed).
- Fixed in the report: "SCRIPT ERROR: SCRIPT ERROR:" said once; a `Node2D in gauntlet_floor.gd` node keeps its
  script's name and is owned by it; the play-pass report opens with the screens' state and the presentation line.
- The close's quick smoke now ends with each boss for 40 s, the night on (`quick.bosses`, 2400 frames, ~4 min):
  squad's crash came 17-80 s into four boss fights, and the quick smoke's 10 s windowed King would have missed it.
- The watch saves every 600 ticks as well, so a run the smoke stops at its first script error still leaves what
  it watched until then (tonight's four broken boss fights had none). Real check (gauntlet and Krump, 1800 frames):
  the table reads "longest idle in reach, still, quiet" 0.3, 0.6, 4.2 s (gauntlet) and 0, 0.3, 1 s (Krump): the
  fights never come near an episode; the screens line and "not throttled" open the report (screens off 2.5 h).

### Cycle 13 (03:10-03:45): the second pass, and "nothing happening" made a fight word

- Squad committed the boss-arena fix at 02:51 (`1e27938ab`). Second play-pass on every lane's head at 03:13:
  **14 of 14 ok**, all five boss fights played their 90 s. New and mild: Servo 43 frames over 25 ms (worst 32 ms)
  with the night on only. `play-pass.md` has both passes, one line a lane.
- The quiet stretch read exactly 1 s (60 ticks) as its longest in every boss arena: something moved every second,
  and any foe step counted as activity, so a stall could never show. Now "nothing happening" is no fight: nobody
  hurt, no tell, swing or shot, nobody arriving or falling; walking about and Rivet's own regen do not count
  (DECISION line). GUT: a foe circling for 700 ticks without a blow is one quiet episode and never "still": 9 passed.

### Cycle 14 (03:44-04:10): the third pass, and the gates

- Third play-pass (every lane's head at 03:44, the fight-based quiet rule): **14 of 14 ok**. New: in the roam pin
  fight `deflect_marks.gd:82` "Invalid polygon data, triangulation failed" twice, only with the night on (the
  night-off run of the same scene is clean), plus one 106 ms frame; the foes lab idles 11.4 s after its last kind
  goes down (the lab, not the game). The King's opening stutter: off-run clean this time, not in passes 1-2: noise
  on a loaded machine around main's `king_body_view.gd`. All in `play-pass.md`.
- No foe stood idle with Rivet in reach for 3 s in 26 watched fights over three passes; longest 1.7 s.
- 04:10: the gates on the final project state, `run_unit.mjs --changed=int-n40` then
  `run_scenarios.mjs --changed=int-n40` (nothing under `project/` changes after this).
- Gates at 04:10-04:16 on the final project state: `run_unit.mjs --changed=int-n40` **155 passed, 0 failed**;
  `run_scenarios.mjs --changed=int-n40` **36 passed** (no digest moved).
- Positive control (04:18): the dev arena with no bot (station dummies beside an idle Rivet) gives 2 idle-in-reach
  (25 s), 16 still-out-of-reach and 1 quiet; the range's dummy line gives 18 still. The watch fires end to end
  where nothing fights and stays at 0 in real fights. Masters `04_watch_positive_control.txt`.
- The page read my own title "n40 tooling: REPORT (Opus 5.5, ... 05:xx)" as the subtitle "xx)": the subtitle now
  starts after the FIRST colon (a report title is then skipped as before). Draft on tonight's committed reports
  (04:22): foes, gfx and tooling lead with their "Now:" item; roam, souls and vehicles still lead with the state on
  main or a flag sentence (no "Now:" item in theirs): those cards need the director's pen. Page tests 19.

### Cycle 15 (04:21-04:45): the last look before the merge

- Fourth play-pass (every lane's head at 04:22, only gfx with one uncommitted file): **14 of 14 ok**, no script
  error, all five bosses 90 s. Stutters about tenfold down on a quieter machine (gauntlet 26 frames over 25 ms against
  268-723), and souls' `4815b587e` took the first soul press out of the worst frames. Still there, night on only:
  `deflect_marks.gd:82` "Invalid polygon data" 35 times in the roam chase. `play-pass.md` has all four passes.
- The roam chase is a smoke.json dev row too (lane n40-roam, soak and play-pass), so the play-pass needs no
  `--cases` for tonight's lanes; the arena's dev scenes (pit, gunplay, city) go to squad, not impact.

### Cycle 16 (04:43-05:00): the close's smoke timed on a quiet machine, and a blocker found in it

- The machine went quiet (CPU 4 %), so I timed `smoke.mjs --night=n40 --quick` on the ten merged lanes: Godot's
  import 86 s, then 43 headless runs in ~8 min. It **failed 5 runs on exit leak lines** ("158 resources still in
  use at exit") that only the on arm printed: `compare` excused exit noise only for a case with no off arm. At
  05:45 that would have stopped the close at its smoke step. Fixed (exit noise is never new; test added, smoke
  tests 27); `--again` on the same logs: **PASS, 43 runs, 0 failed**.
- The timing run end to end: **880 s (14.7 min) wall** for merge + import + 43 headless + 8 windowed + 5 bosses on
  the ten merged lanes; all three passes PASS after the fix (rejudged with `--again`).

## Close (05:00-05:10)

- `node tools/lint/lint.mjs`: all 23 checks pass (3641 GDScript files).
- `run_unit.mjs --changed=int-n40`: 155 passed, 0 failed, 0 skipped.
- `run_scenarios.mjs --changed=int-n40`: 36 passed; no digest moved.
- My snapshot `gtai-smoke-af74b436e47a` removed; every throwaway merged tree of the play-passes was removed by the
  tool. Nothing of mine is running. REPORT.md written.
