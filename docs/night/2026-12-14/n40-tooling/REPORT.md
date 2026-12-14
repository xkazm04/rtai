# n40 tooling: the play-pass, the soak finished, a close that fits the hour

Opus 5.5, 2026-12-14 00:38-05:10, worktree `n40-tooling`. Nothing of mine is running; the tree is clean.

## Design note in three lines, and where the tooling stands now

1. n39's soak was cut by its own clock, and its "second screen asleep" cause was a guess; tonight's smoke would
   have run n39's arms; the close's smoke did not fit; nobody watched a whole fight for what a player notices.
2. Chosen: the smoke speaks tonight's night and names the screens' state and presentation; the close gets a
   20-minute smoke, a time estimate and `--dirty-ok`; a play-pass (bots play every fight 90 s, a watch in the
   arena tells idle, stuck and quiet, `--spans` names the node behind a stutter, `--recheck-off` tells main's
   from the night's), run four times on the ten merged lanes.
3. Now: the play-pass found a lane's crash in 4 of 5 boss fights (squad, 02:41; fixed by squad at 02:51,
   confirmed by the second pass) that no short smoke reaches; the soak n39 left at 3 of 12 is 12 of 12; the
   close's smoke ran in 14.7 min on the ten merged lanes, and the close estimates ~56 min against the hour.

## What landed (all on `n40-tooling`)

| commit | what the director (and so the player) gets |
|---|---|
| `e7e50d7fd` | the smoke runs tonight's night (`smoke.json` `night`, `{night}` arms: off = `--n39=on --n40=off`, on = `--n40=on`), owners are tonight's lanes; a windowed report opens with the screens' state (Windows Kernel-Power 566) and whether presentation throttled; the soak's limit 480 -> 1200 s |
| `0ec9ba1b8` | the play-pass (`tools/night/play_pass.mjs`, `dev/play_watch/`, flag `--play-watch`), `smoke --quick` as the close's default |
| `971681294` | the soak 12 of 12; the machine's missing audio device (WASAPI, every run with the screens asleep) is no longer the build's error; `--again` judges lines anew |
| `9b76f8d56` | fix of my own red: `play_watch.gd` did not parse (unsafe cast), which broke the arena, gauntlet and survival on this branch for about 25 minutes; `--cases` |
| `a16c403de` | `--recheck-off`; the screens line says whether a screen still holds 0,1440; night tests in three files |
| `09a350752` | `night close --dry-run` ends with the time step by step against the hour |
| `b088415e8` | the roam lane's fight on foot in the smoke and the soak once merged; a scene a tree lacks is left out and named |
| `c15054e31` | the watch reads a boss by its own `BossFight` state; a foe pressed to a wall near Rivet counts as stuck |
| `d3932a2ca` | a stutter is a lane line from 20 frames over 25 ms or one of 100 ms |
| `385fbcc6e` | `--spans`: the nodes behind a stutter's worst frames, sent to the costliest node's lane |
| `10456e55c` | `night close --dirty-ok` |
| `86c69ca0b` | AGENTS.md: the `night close` and play-pass rows; the recheck skips what is the base's already |
| `8e2cc9b06` | the morning page leads a card with the "Now:" item (what plays now), not with what was wrong on main |
| `f059dab0d` | the watch keeps the longest stretch of each kind (how near a fight came) |
| `95f7c67e9` | the close's quick smoke ends with each boss 40 s, the night on (where tonight's crash lived) |
| `b710092f4` | the watch saves every 600 ticks (a run stopped at a script error still leaves it) |
| `062aeddac` | "nothing happening" = no fight (nobody hurt, no tell, swing or shot); walking about does not count |
| `7ef518029` | the page reads a report title's subtitle from its first colon (a time in the title is no verdict) |
| `c350a6b84` | the roam chase in the smoke, the soak and the play-pass; the arena's street scenes report to squad |
| `57b029f70` | README: `--dirty-ok`, the quick smoke, the play-pass (journal and report commits not listed) |
| `199e26831` | an exit leak report is never a new error: the close's smoke would have stopped on five such lines at 05:45 |

Tried and reverted: `night.test.mjs` from a copied template repo (43.4 -> 43.7 s, no gain). Disproved and written
down: "the second screen asleep" as n39's present throttle (below).

## Flags, and one command each

- `--play-watch=<abs json>` (registry row `play_watch`, lane n40-tooling, capture, not sim): dev only, written by
  `PlayWatch` wherever `FightFrames.attach` runs. Nothing in the game changes without it; no other flag.
- `node tools/night/play_pass.mjs --night=n40 --recheck-off --spans --report=<md>` (the lanes merged, throwaway).
- `node tools/night/smoke.mjs --rev=int-n40 --soak --report=<md>`; `... --quick` (the close's).
- `node C:/Users/kazda/kiro/gtai-wt/n40-tooling/tools/night/night.mjs close --night=n40 --since=00:50 --wait=15
  --dirty-ok` (run it with tonight's tooling: the smoke and page steps run the copies beside `close.mjs`).

## Numbers (baseline -> final)

- n39 r4's soak: 3 of 12 fights finished -> **12 of 12 PASS** (int-n40 `--n40=on`, 00:54-01:15).
- The close's smoke: headless on three arms (50 runs, ~15 min, nothing windowed) -> quick, timed at 04:43 on a
  quiet machine on **all ten lanes merged**: merge + Godot import 86 s + 43 headless runs (482 s) + 8 windowed
  (120 s) + 5 bosses x 40 s (146 s) = **880 s, 14.7 min wall**. (At 01:35 on int-n40 under the governor's memory
  waits: 34 min wall for 16 min of runs.)
- That timing run found a close-blocker in my own tool: 5 headless runs "failed" on exit leak lines ("158 resources
  still in use at exit") only the on arm printed; fixed at 04:55 (`compare` never counts exit noise as new), and the
  same logs rejudged: **PASS** on all three passes (43 + 8 + 5 runs, 0 failed).
- `night close --dry-run` (02:31 and 04:40): all ten lanes merge without a person; at 04:40 the wait found 10 of
  10 lanes finished and **every step would run**; estimate **~56 min**, within the hour.
- `night.test.mjs`: 43.4 s in one file -> **23.7 s** as three files side by side (no governor); under the governor
  the files run one at a time and the sum stays ~45 s (about 1300 git processes, 20-75 ms each).
- Play-pass: 4 passes x 14 fights x 90 s + rechecks on the merged lanes (02:33, 03:13, 03:44, 04:22):
  pass 1 **4 of 14 failed** (squad's boss-arena crash), passes 2-4 **14 of 14 ok**. 36 watched fights: 0 foes idle
  in reach (longest 1.7 s), 0 stuck, 1 quiet (the foes lab after its last kind). Gauntlet frames over 25 ms:
  558 / 723 / 268 / 26 (also with the night off each time; the last on a quieter machine).

## The present throttle (n39 r4: one frame in three waited ~245 ms)

Not the screen asleep: Windows' log shows the screens were off for idle 20:39-23:12 on 12-13, i.e. through all of
n39's smoke, and tonight with them off (00:35 on, 5 min to 2.5 h) 3 probes, the soak, the quick smoke, three
play-passes and the trials (about 90 windowed runs) never throttled; a topmost window over the second screen did not either; both
screens stayed on the desktop. `ES_DISPLAY_REQUIRED` does not wake a screen that is off. Not settled: the load of
that hour, or something no log kept. Every windowed report now opens with the screens' state and a presentation
line, so the next one names its conditions. Detail: `gtai-n40/reports/soak.md`.

## Shared edits

- `project/dev/bench/fight_frames.gd`: one hook line, `PlayWatch.attach(parent, args)` (dev code, does nothing
  without `--play-watch`).
- `project/data/tables/launch_flags.json`: the `play_watch` row.
- `docs/decisions.md`: two DECISION lines (play-watch; its quiet rule). `AGENTS.md`: the command table (mine).
- `tools/debt/accepted.jsonl`: `dev_loc` rises for `dev/play_watch` (accepted lines, baseline untouched).

## Digests and gates at the end

- No file a replay hashes changed (the only game-side files are dev-only `dev/play_watch/` and one dev hook line);
  **no digest moved**: `run_scenarios.mjs --changed=int-n40` **36 passed** (04:16 and again at the close, 05:07).
- `run_unit.mjs --changed=int-n40`: **155 passed, 0 failed, 0 skipped** (04:10 and 05:01; earlier `--changed` against main
  picked the whole suite after the flag table moved: 7454 passed, 0 failed at 01:33).
- Tool tests: `run_tools.mjs --all --changed`: 36 files, exit 0 (03:12); the night tests 27 of 27, smoke 26,
  close 8, play-pass 7, page 19 green at their last change.
- `node tools/lint/lint.mjs`: **all 23 checks pass** over 3641 GDScript files (04:58, after the last code commit).

## What the play-pass told the lanes (`gtai-n40/reports/play-pass.md`, one line a lane, four passes)

- squad: `squad_cars.gd:64` stopped 4 of 5 boss fights (night on only); written up at 02:42 with the one-line fix;
  squad fixed it at 02:51 (`1e27938ab`); passes 2-4 clean.
- roam + impact: `deflect_marks.gd:82` "Invalid polygon data" up to 35 times in the roam chase, night on only
  (an older impact line the roam fight now reaches). Open at 04:36.
- Named stutters, all also with the night off: robot rigs per wave, the first soul deploy (souls fixed theirs:
  `4815b587e`), the King's opening (`king_body_view.gd`), the ground FX redraw.
- duel: Servo 43 light frames (worst 32 ms) night-only in pass 2, gone in passes 3-4.

## Takes for the owner (`gtai-masters/n40/tooling/`, text, best first)

1. `00_play_pass_one_line_a_lane.txt`: four play-passes on the merged lanes, one line a lane.
2. `01_soak_12_of_12.txt`: the soak n39 could not finish.
3. `02_gauntlet_stutter_by_node.txt`: the gauntlet's stutter named node by node.
4. `04_watch_positive_control.txt`: the watch fires on dummies and stays quiet on real fights.
5. `03_close_fits_the_hour.txt`: the dry run and the quick smoke's time.

## Calls for the owner

- **The one-frame hitches the play-pass named** (main's, night on or off): a robot wave arriving (40-61 ms,
  3-5 times a gauntlet), the King's opening (`king_body_view.gd` 55-88 ms), the ground FX redraw (26-48 ms); the
  first soul deploy (52-62 ms) is already warmed by souls tonight (`4815b587e`, behind its flag). A player feels each
  as a hitch at the moment it matters. Recommendation: give the rest to a lane on a night with no new feature work
  (pre-build the robot rigs before the wave, as souls did for the deploy; bossart and impact take theirs). `gtai-n40/reports/soak.md` has the table.

## Still weak

- The watch is proven on dummies (the dev arena with no bot: 2 idle in reach, 16 still, 1 quiet; the range: 18
  still) and quiet on real fights (36 fights over four passes, 0 idle, 0 stuck): it has not yet caught a real foe stuck in play, and
  its at-wall flag has only a unit test (no dummy stands against a wall).
- Quest 1, the city drive and the lanes' own scenes have no watch (no arena session in reach of `FightFrames`;
  boot may not name a dev class): errors and spikes only there.
- n39's present throttle: cause still unknown (two candidates ruled out, instrumented for next time).
- `night.test.mjs` under the governor is still ~45 s (sum of three files).
- Frame counts on this machine are a reading, not a measurement: the King's opening stutter read "also off" in
  two passes and "night only" in the third.
- `night close` has still not run a real night end to end (dry runs only).

Next: a foe pinned on a wall as the at-wall positive; quest 1 through a guarded hook; the close run for real at 05:45 and its
times written back into `MINUTES`.
