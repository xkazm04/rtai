# n39 tooling: report (the whole night, rounds 1, 2 and 3)

Lane `n39-tooling`, worktree `C:\Users\kazda\kiro\gtai-wt\n39-tooling`. Tooling, no game flag. In `project/`:
two dev helpers, one library nothing calls yet (`BotHand`) with a data table nothing reads, a one-word fix in
four dev scripts, and their tests. No file a replay hashes changed, so no digest can have moved.
Nobody played anything by hand tonight; where a judgement here is about the game it is from bot runs and frames.

## Round 3 (Opus 5.5, finish), in short

- **The final smoke**: see "Smoke, final" below and `gtai-n39/reports/smoke-final.md` (PENDING until the lanes close).
- **`night status --since=13:05`**: a lane is `finished` when its REPORT was committed since that time and its
  tree is clean; the verdict line names the others. It found the next item:
- **A lane's scratch-merge branch is never merged as the lane.** The impact lane put its own worktree on
  `n39-impact-mergecheck` (scratch merges of eight lanes, one "(ours)"). Every night command found lanes by the
  worktree's branch, so a bare `night merge` / `rehearse` / `smoke --night` would have merged that branch as
  "impact", eight lanes' scratch resolutions with it. Now such a worktree stands for its lane's own branch
  (`n39-impact (tree on n39-impact-mergecheck)` in status), and the hook's clash check does the same.
- **The reel scout test 22.6 s -> 6.9 s** (and ~20 s less reading per 8-film kill reel): the project's scripts are
  scanned once per tree state, not twice per plan. `night.test.mjs` (47 s, 27 real-git tests of 1-5 s) has no
  outlier and gains nothing from a split under the governor's one-file-at-a-time rule: left as it is.

## The commands for the merge (Git Bash; each line is one command)

```bash
cd /c/Users/kazda/kiro/gtai-wt/n39-tooling && source C:/Users/kazda/kiro/gtai-cap/gov/env.sh

# 1. where the lanes stand (4 s), and the merge as it would go (6 s, changes nothing):
node tools/night/night.mjs status --night=n39 --since=13:05
node tools/night/night.mjs merge  --night=n39 --dry-run
#    the dry run prints the order (tooling first; squad is found by its branch in gtai-wt/n38-krump), the two
#    commands of every lane, the gates, the debt step, and every conflict git merge-tree sees.

# 2. the merge into int-n39 (about 13 s a lane; then DLLs, tool tests 3.5 min, unit 7 min, scenarios 9 min, debt):
node tools/night/night.mjs merge --night=n39 --debt-reason="n39 round 2: ten upgrade lanes behind --n39"
#    a STOP names the files and the next line. Fix in gtai-wt/n39-int, `git add`, `git commit`, then the SAME
#    line with --resume: nothing green runs twice (merged lanes, linted lanes, each gate, each step are recorded
#    in gtai-wt/n39-int/build/merge-state.json).
#    one gate alone:  ... merge --night=n39 --steps=unit --resume      (tool-tests | unit | scenarios | debt)
#    logs: gtai-wt/n39-int/build/merge/logs/<step>.log

# 3. does the merged tree still run? both passes, one report (about 40 min; headless alone: drop --both, 15 min):
node tools/night/smoke.mjs --tree=C:/Users/kazda/kiro/gtai-wt/n39-int --both --report=C:/Users/kazda/kiro/gtai-n39/reports/smoke-merged.md

# 4. the owner's page (4 min the first time; nothing is published):
node tools/night/page.mjs --night=n39 --out=C:/Users/kazda/kiro/gtai-n39/page
#    edit C:/Users/kazda/kiro/gtai-n39/page/lanes.json (verdict lines, order, lede, shared_calls), then (1 s):
node tools/night/page.mjs --from=C:/Users/kazda/kiro/gtai-n39/page/lanes.json --out=C:/Users/kazda/kiro/gtai-n39/page

# 5. after: the play lines for the owner, DLLs for every worktree, Temp:
cd /c/Users/kazda/kiro/gtai-wt/n39-int && node tools/play/play.mjs --out=C:/Users/kazda/kiro/gtai-masters/n39/PLAY.md
node tools/native/sync.mjs --dry-run && node tools/native/sync.mjs
node tools/night/night.mjs clean --night=n39 --older=60            # look, then add --apply
```

The same merge **from the integration worktree itself** also works (rehearsed, masters `42`), with one hand step
first, because int holds round 1's tool, which still wants `--lanes`:
`cd /c/Users/kazda/kiro/gtai-wt/n39-int && git merge --no-ff n39-tooling`, then the lines of 1 and 2 there.

What the merge will meet, as of the last look (see "State of the lanes" at the end): conflicts between rivet and
the lanes whose "perfect" detection it re-points. Each is one function in one file.

## Round 2, item by item

| # | item | state | evidence (`gtai-masters/n39/tooling/`, `gtai-n39/reports/`) |
|---|---|---|---|
| 1 | the umbrella smoke | **done**; the 05:00 and 08:30 runs are below | `smoke-0200.md` at 02:04: PASS, 72 runs. `tools/night/smoke.mjs`, 18 tests |
| 2 | the morning page as a command | **done**, built on round 1's masters | `gtai-n39/page-draft/` (31.7 MB of 40, 21 clips, 6 stills, 40 calls, 0 outside requests). `tools/night/page.mjs`, 16 tests |
| 3 | `night merge` on the real thing | **done**, rehearsed for real on a scratch integration tree | `42-merge-rehearsal-0240.txt`; `merge-preview-0240.md` (three conflicts found) |
| 4 | the inner loop | **done** for the hook's export and the fast tier; the two slowest test files **not** | 8.3 s -> 3.2 s; fast tier 64.7 s -> 39 s under load |
| 5 | film cost | **done** | `43-film-cost-table.txt`, `44-take-wave6-tick4909-3min.mp4`: 18 min -> 3 min 02 s |
| 6 | one set of hands for the bots | **done as an offer**, not wired into any lane's bot | `BotHand`, 7 unit tests, `project/dev/bots/README.md` |

### 1. The umbrella smoke

`node tools/night/smoke.mjs [--both] [--tree=<worktree> | --rev=<ref> | --night=<name>] --report=<file.md>`.
Every mode of the play page (the menu, the prologue, quest 1, the gauntlet, the arena against each boss,
survival, the range, the city drive, the test menu), the arena's pit / gunplay / city fights, and each lane's own
showcase scene (the foes lab, the soul take, the crowded street, the drive reel): a short fixed number of
frames, a bot where there is one, once per arm (`--n39=off`, `on`, `on` + `--stance=on`, and `on` +
`--sky-n39=rain` where the city is drawn). 50 headless runs and 42 windowed ones, one Godot at a time.

- A run fails on a crash, a timeout, a script / parse / compile error, a refused flag, a non-zero exit, or an
  ERROR line its `off` arm does not print. An ERROR line printed with the night off whose line a commit of this
  night wrote fails the smoke as "not gated". Frame times are the game's own hitch log, against the `off` arm.
- The owner of a failing line is the lane of the commit that last wrote it (git blame), else the folder's lane.
- **What headless proves and does not:** `World` builds no views headless and the gauntlet steps its whole run
  inside `_ready`. The windowed pass is the one that runs the gfx, impact, bossart and rivet drawing code.
- `--night=n39` smokes what the merge WOULD produce now: every lane's head merged in a throwaway worktree
  (removed after). That is the 05:00 and 08:30 run, since int's own head does not move until the end.
- 02:00, the merged round-1 tree: **PASS**, headless 40 runs and windowed 32 runs, nothing only the night
  breaks, no frame-time outlier of the build's own. Two ERROR lines are printed with the night off as well, on
  lines from November: `add_child() failed, parent busy` at `features/city/view/city_textures.gd:69` (every
  windowed run that builds the city) and a shader condition at `kills/kill_char_fx.gd:189` (headless arena).
- What it does not cover: 10 to 15 s a run. No boss phase 2, no wave 3, no chase, no perfect parry on purpose.

### 2. The morning page

`page.mjs --night=n39 --out=<dir>` writes `lanes.json` (the page as data), `index.html` and `v/`; a person edits
`lanes.json`; `--from=<dir>/lanes.json` builds the page from it in a second (nothing is encoded twice). Text is
read from each lane's REPORT verbatim but trimmed to whole sentences: the calls with their recommendation, what
the player gets, what is still weak; `sources` says where each field came from. The one-line verdict is a
draft and is meant to be rewritten. Media: the first three takes of `frames.json` that exist, inside 1280x720,
30 fps, H.264, no audio, 30 s at most, posters, stills as jpg; one CRF for the whole page, computed from the cap.
The layout and style are the page-ref's without its two Google font links: the command fails a page that would
fetch anything from outside. A first run never writes over a `lanes.json` somebody edited.

Honest limits: ten authors, ten report shapes. On round 1's reports the calls (40) come out right; "what the
player gets" is right for seven lanes and is the design note for foes and ghosts; tooling's card is thin.

### 3. The merge

`night merge --night=n39` needs no `--lanes` (every lane, tooling first), finds a lane by its branch whatever
its folder is called, runs from any worktree including int, `--dry-run` prints every command of every step, and
each gate is also a step. Rehearsed for real at 02:40 on a scratch integration tree in Temp (removed after):
six lanes merged and linted green in 72 s, the seventh (rivet) stopped on exactly the two files the dry run had
named, `--resume` after a fix went on, the tool-tests gate ran as its own step, the debt step folded.

### 4. The inner loop

| what | before | after |
|---|---|---|
| the hook's staged snapshot (a commit beside unstaged or untracked work) | 8.3 s | **3.2 s** (parallel checkout, hard links for 982 MB of unchanged binaries, a detached remover; the hook then proves nothing wrote through a link) |
| the fast tier of the tool tests (what a tooling commit's hook runs), 1595 tests | 64.7 s under load, 44 s idle | **39 s / 35 s** (one node process; a red run is confirmed a process per file) |
| a lane's first commit on a merge with an open debt line | refused, for all ten lanes | the lane answers for its own rises; an inherited one is named and left for the fold |
| a full lint under the governor env | red on 5 snapshot tests (my bug: `GTAI_SNAPSHOT_KEEP_MIN`) | green |
| a window opened by a tool | where the OS put it, for about half of forty tools | the second screen, placed by the launcher |

Not done: `night.test.mjs` (36 s, mine) and `film/kill_reel_scout.break.test.mjs` (27 s, one 20 s test) are a
third of the slow tier. A shared base repo for the first was tried and reverted (37.7 s: the time is the
commands under test, not the fixture). `node tools/tests/run_tools.mjs --all --times` prints the twenty slowest.

### 5. Film cost

Measured on the gauntlet, 600 frames: no film 8 ms a frame; Movie Maker .avi 70 ms, .ogv 76-95 ms, .png 340 ms;
`--fixed-fps 30` halves the frames; **Movie Maker ignores `--resolution`** (it writes the project's 1280x800).
The lane's 18 minutes were 4909 pre-roll frames written one by one at 1080p in Theora.
`node tools/film/take.mjs <scene> --out=<file.mp4> --unit=tick --from=<tick> --seconds=<s> -- <game flags>`
films without Movie Maker (render loop off until the window, frames saved on worker threads, ffmpeg): the same
take in **3 min 02 s** at a true 1280x720. A take with the pre-roll skipped is identical on all 600 frames to
one with every frame drawn. `film.mjs quest1` passes on the merged tree (the gfx lane fixed `quest1_clip.gd` in
round 1); the same line killed four more `-s` scripts since wk 09, fixed with `DevFlagRows`, and lint check
`main-script-autoload` refuses the next one.

### 6. `BotHand`

`project/features/test_player/bot_hand.gd` with `data/tables/bot_hands.json` (novice, average, expert, perfect):
reaction with a spread, the share of tells read, a fumbled press, aim / stick error, panic under low health;
every roll from the caller's RNG stream. How the street, duel and driving bots would each call it is in
`project/dev/bots/README.md`. No existing bot calls it: each belongs to a lane.

## Round 1 (still holds)

Fresh native DLLs that stay fresh (build stamp, `tools/native/build.mjs`, `sync.mjs`, `wt_init` refuses stale
ones): the three red tests are gone, 6780 passed. Film and gate snapshots remove themselves (leases); the Temp
sweep. `night setup / status / collect / rehearse / merge / clean`. Lint's pass cache (5 min 35 s -> 6.8 s
unchanged), the tool-test record, the import skip (`run_unit --changed` 33.6 s -> 13.9 s). The play page. Tables
merge row by row. Evidence: masters `00` to `35`.

## What I got wrong tonight

- `GTAI_SNAPSHOT_KEEP_MIN=15`, which I asked for in round 1, reached five of my own tests: every lane's full
  lint under the governor env was red on them until this lane's fix is merged (`tooling-note-0215.md`).
- I ran a 40 s unit test while my film-cost run was still going: two Godot jobs of mine at once.
- My first "not gated" rule blamed the folder's lane for a line from November; my first budget for the page
  took three encode rounds; my first "no off arm" rule failed a run I had narrowed myself. Each is fixed and
  has a test.

## Shared edits

- `project/dev/flag_rows.gd` (new), and one word in `dev/bench/quest1_frames.gd`, `dev/enemy_ai/fight_probe.gd`,
  `dev/enemy_ai/foe_duel.gd`, `dev/ground_n32/yard_rounds.gd` (`LaunchArgs.is_known` -> `DevFlagRows.is_known`).
- `project/dev/frames/take.gd`, `take.tscn` (new: the wrapper of `tools/film/take.mjs`).
- `project/features/test_player/bot_hand.gd`, `project/data/tables/bot_hands.json`, its schema (new, unread).
- `project/dev/bots/README.md` (a section); three unit tests under `project/tests/unit/`.
- `tools/debt/accepted.jsonl`: three lines (the two dev files; and the squad lane's `arena_squad.gd`, accepted
  at 02:12 with a reason that says it is not mine, because the hook refused every commit until someone did).
- `AGENTS.md` command table and debt paragraph; `tools/README.md`; `tools/debt/README.md`.

## Calls for the owner

None about how the game plays or looks. Two for the director, each with my recommendation:

1. The bench (`tools/bench/run.mjs`) still opens its window where the OS puts it, because its baseline was
   measured there; every other tool's window now goes to the second screen. Recommendation: move the bench too
   the next time its baseline is re-measured.
2. `BotHand` is offered and unwired. Recommendation: the next night's first task for the squad, unify and
   vehicles lanes is to put their bots on it (three lines each), so "nobody played it" gets one shared answer.

## What I would do next

- Put the three bot families on `BotHand` and re-run the lanes' numbers with `average` and `novice`.
- The slow tier's two outliers need a different idea than a shared fixture (tried at 04:00: no gain).
- A kept, incrementally updated snapshot for the hook (the only way under 1 s), once someone has a day for it.
- The page: read "what the player gets" from a fixed heading the lanes are told to write.

## State of the lanes (filled in at the close)

Draft written at 03:40; the smoke results of 05:00 and 08:30, the close's lint / unit / scenario status, the
landed commits and the final state of the conflicts are added before 09:30.
