# n45 ci-green: journal

**Seen.** Run 52306317365 (67676cef0, documents only) is red twice. `tests`: 8719 passed, 0 failed, but the
import before them was cut off at 600 s. `lint`: `godot_stop.break.test.mjs:138` saw a killed grandchild alive.
**Worst thing.** Both are red without a fault in the game: a healthy import on a slow runner, and a test that
looks before the kill has landed. A red mark that means nothing teaches one to ignore it.
**What will be different.** The import has a limit above what a healthy one needs and mostly starts from a
saved one; the test waits for the death and can only be satisfied by a kill. One can tell by the next push.

## Import: slow, not hung, and not grown since the last green run
- The same commit's `import` job finished: 13:39:10 to 13:45:12, files imported evenly to the end, longest
  pause during the reimport 1 s. 2582 imported files in both 67676cef0 and the green e7b52ef32.
- Cold import step in the `import` job, 12 runs from 16 to 22 December, all finished (seconds): 343, 563, 471,
  367, 652, 598, 464, 602, 467, 590, 598, 602. The script load after it, same job: 12, 18, 16, 15, 26, 25, 18,
  25, 19, 25, 24, 25. They rise together: it is the speed of the machine. Six of the 12 were within 10 s of
  the 600 s limit or over it. So it was luck which job drew which runner.
- The red `tests` job was on a slow one: the fuzz test 24.5 s, against 17.8, 17.9 and 22.5 s in the three green
  runs before it.
- The work is texture compression: 866 textures with `compress/high_quality` (BPTC). December added 6 % files.
- Not provable: the killed import's own log was never kept. From now on a red `tests` job keeps it.

## Grandchild: killed, the look was too early
- Linux in Docker (node:24, 4 cores, 8 busy loops), 100 stops: at the moment `runProcess` resolves the grandchild
  is gone 52, zombie 25, still `R` 23 times, each time with SIGKILL pending. All dead within 16.5 ms.
  Without load 0 of 60. `runProcess` resolves on the parent's `close`, which does not wait for the grandchild.
- So `killTree` is right and stays. The old test file failed 23 of 50 runs under that load, the new one 0 of 50.
