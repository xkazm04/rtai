# n45 strip-race

**Seen:** `test_warm_asks_a_worker_for_every_strip_of_the_carried_gun` forces worker decodes under the headless
renderer, so the next test's main-thread `load()` sometimes hits `Parameter "t" is null` (`weapon_art.gd:258`).
**Worst:** a red unit run that means nothing. **Different after:** no worker decodes headless in either place
found (this test, the King's warm); one could tell by repeating the two tests many times in one engine.

## The two ways
- Wait at the end of the first test for its requests: rejected on paper, not built. Its 14 decodes still race each other (decisions
  2026-11-11 says loader threads race among themselves), so the first test can still raise the error.
- Load everything on the main thread first and hold it: a threaded request for a cached texture is done at once.
  Kept. The test asserts `THREAD_LOAD_LOADED` right after the warm, so a request that reached a worker shows.

## Repro (temporary script, not committed)
A test that extends the strip test, loops (warm test, flat test, collect, clear StreetStrips) N times, run with
`run_unit --select=<it> --test=<it>`. At N=60 the old code was red in 1 of 3 runs; at N=400 in 2 of 2.
