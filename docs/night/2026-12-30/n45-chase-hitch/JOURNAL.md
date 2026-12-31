# n45 chase-hitch: journal

**03:00, what was known.** `n45-first-poses`: 747 and 970 ms at tick 1741 of chase seed 2, both in the third pair, in none of the other six runs. `n45-first-hitch`: 2.4 s and 1.9 s in one King run, all of it
waiting to present with the graphics card idle; over the day a frame over 100 ms in 5 of 45 runs, never twice at one tick. Both took it for the machine, neither could prove it.

**The worst thing about it:** nobody could say what ran in such a frame. **What will be different, and how one can tell:** `tools/perf/long_frames.mjs` says for every long frame its phase, its cause
and the files read in it, and which ticks come again in another round. If one comes again it is mended; if none does, that is the result.

**03:07, the freeze is not the game's.** Three window rounds of chase seed 2 and one each of seeds 1, 3 and 5: no frame over 100 ms, none over 40. Tick 1741 takes 9 ms and reads nothing.

**What does come again, every time:** tick 1557 of seed 2, 36 to 39 ms, with nothing read from disk. His car has blown up, he stands on foot, and the first officers open the fight.

**03:08, a wrong guess.** I took it for the squad's tables, parsed as the fight opens, and made the squad at the load. The step still took 40 ms: the squad costs 0.1. Taken back. Then I timed the parts first.

**03:10, the cause.** `StageCells` and `VaultCity` each generate a 128 m chunk of the city anew when he first stands in it or a fight opens round it, though the city holds that chunk already. Borrowed instead:
the sim's step falls from 44 to 14 ms, hashes equal.

**03:20, three pairs in a window, old and new in turn:** 38, 36, 36 ms before; 19, 19, 18 now.

**03:36, last look.** 40 of 40 stills of the drive are equal, old against new. Fourteen officers killed in a fight on foot: no frame over 37 ms. Units and 20 scenarios pass.
