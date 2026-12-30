# n45 strip-race: report

**Before:** `test_a_flat_view_fetches_no_strip` went red now and then with `Parameter "t" is null`, because the test
before it had 14 strips decoding on worker threads under the headless renderer.
**Now:** no worker decodes there, and the strip test also goes red when the warm misses any shipped gatling strip.
It found two that were missing.

**Expected:** your reading (worker decodes beside the next test's `load()`). It held: same error, same line
(`weapon_art.gd:258`). Waiting at the end of the test would not have been enough, because the workers also race
each other.

**Earlier work used:** `docs/decisions.md` 2026-11-11 `render/texture-threads` (the cause, `TextureThreads`, the
rejected rerun), commit `c3f80513d`, and n45 whole-body's report, which met this failure today.

## What landed
- `test_rivet_strip_warm`: all the warm will ask for is loaded on the main thread first, so each threaded request is
  answered from the cache. The test asserts `THREAD_LOAD_LOADED` right after the warm. The expected strips now come
  from the files on disk, not from the warm's own list.
- `KingWarm.start` (**game line**): asks `TextureThreads.allowed()`. It was the one threaded request with no headless
  guard. A real renderer behaves as before. New test in `test_king_warm`.
- `RivetStripWarm` (**game lines, no switch**): also warms `_left_fire.png` and `_left_fire_noflash.png`. A long gun
  firing to the left draws them, and they loaded on the main thread at first use. Load timing only, no pixel changes.
  It is its own commit (`e57e5250f`); taking it back turns the strip test red.
- Nothing taken back.

**Other places looked at:** only the strip test sets `TextureThreads.override`. `CarryWarm`, `FirstKillWarm`,
`WarmArts`, `CityTextures` and `StreetStrips` already ask `allowed()`. `test_art_variants` makes one threaded
request and blocks on it at once; left as it is.

**See it:** `node tools/tests/run_unit.mjs --select=test_rivet_strip_warm,test_king_warm`

## Measured
The repro was a temporary test (not committed; the journal says how): the two tests looped N times in one engine.

| | N=60 | N=400 |
|---|---|---|
| Old test | red 1 of 3 runs | red 2 of 2 runs (12 error lines each) |
| New test | green 1 of 1 | green 2 of 2 (800 repeats, 0 errors) |

Broken on purpose: without the armed-run line of the warm list the strip test is red and names
`rivet_run8_eq_gatling.png`; without the King guard its test is red (54 requests headless).

## Checks
- Lint: all 23 checks pass.
- Unit, `--changed=int-n45` in three parts: 190 + 191 + 204 = 585 passed, 0 failed, 0 skipped.
- Scenarios, `--changed=int-n45`: 5 passed.

**Outside my files:** `project/features/characters/rivet_strip_warm.gd`, `project/features/bosses/king/king_warm.gd`,
`project/tests/unit/test_king_warm.gd`, one line in `docs/decisions.md`.

**Takes:** none. Nothing on screen changes.

**Found, not mine:** no player fault. `run_scenarios --changed` calls a modified, present test file a "deleted test".

**For the owner:** nothing.

**Still weak**
- The hitch the two added strips remove was not timed in a windowed fight; it is read from the code.
- The new test reads only the gatling's files. The warm list is shared by all guns, so a missing name pattern shows,
  but a gun with a pattern the gatling lacks (thrust, windup, left strike) does not.
- I did not check whether any existing headless test reached the King's warm before the guard.
