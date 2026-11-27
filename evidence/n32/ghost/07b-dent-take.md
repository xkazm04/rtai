# n32 ghost 07b: Dent's path in gauntlet play, scan and take

Scan: HEAD `f41a2ef5a`, scene `res://dev/ghost_n31/ghost_n31_take.tscn --form=dent --bot=average --pick=greedy --controls=wheel --waves=6 --pick-view --fit=relaxed --seed=N --deploys=<json>`, headless, seeds 1-10 (raw `build/n32/s07b/dep-N.json`, not committed).

99 Dent deploys over 10 seeds, 26 with hits > kills (a survivor that gets shoved).

| seed | tick | wave | hits | kills |
|---|---|---|---|---|
| 1 | 4608 | 5 | 2 | 1 |
| 1 | 5354 | 5 | 2 | 1 |
| 1 | 6009 | 6 | 2 | 1 |
| 1 | 6490 | 6 | 6 | 5 |
| 2 | 4957 | 5 | 1 | 0 |
| 2 | 6057 | 6 | 1 | 0 |
| 2 | 6718 | 6 | 3 | 1 |
| 2 | 7254 | 6 | 2 | 0 |
| 3 | 4110 | 5 | 2 | 1 |
| 3 | 4591 | 5 | 2 | 1 |
| 5 | 4145 | 5 | 1 | 0 |
| 5 | 4660 | 5 | 2 | 1 |
| 5 | 5717 | 6 | 2 | 0 |
| 6 | 4284 | 5 | 2 | 1 |
| 6 | 4767 | 5 | 2 | 1 |
| 6 | 6324 | 6 | 3 | 2 |
| 7 | 4307 | 5 | 2 | 1 |
| 7 | 4788 | 5 | 2 | 1 |
| 7 | 6674 | 6 | 2 | 1 |
| 8 | 4490 | 5 | 2 | 1 |
| 9 | 3991 | 5 | 2 | 1 |
| 9 | 4502 | 5 | 2 | 1 |
| 9 | 5017 | 5 | 2 | 1 |
| 9 | 6833 | 6 | 2 | 1 |
| 10 | 4480 | 5 | 2 | 1 |
| 10 | 5700 | 6 | 3 | 2 |

All deploys, most hits first (top 10): s1 t6490 6/5, s9 t2782 5/5, s10 t1388 5/5, s2 t3047 4/4, s4 t3851 4/4, s5 t3048 4/4, s2 t2566 3/3, s2 t3832 3/3, s2 t6718 3/1, s4 t1360 3/3

Finding: survivors appear only from wave 5 on (every deploy in waves 1-4 has hits == kills); the shove shows on the wave 5-6 machines. Chosen for the film: seed 2, tick 6718, wave 6, 3 hits / 1 kill (2 survivors shoved). Window from tick 6598.
