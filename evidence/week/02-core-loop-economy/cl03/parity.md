# CL-03 take parity (average, greedy, wheel, --waves=6)

| Seed | Arm | Result SHA-256 (12) | Same as headless | Outcome | Picks |
|---|---|---|---|---|---|
| 1 | headless | 27719d0f13ab | yes | died wave 5 (stomp) | 5 |
| 1 | view-default | fa7e975c4b26 | no | died wave 5 (stomp) | 5 |
| 1 | view-hold0 | 27719d0f13ab | yes | died wave 5 (stomp) | 5 |
| 2 | headless | 2f12b08f0794 | yes | alive at wave 6 | 7 |
| 2 | view-default | 6eafabd777a2 | no | died wave 5 (stomp) | 4 |
| 2 | view-hold0 | 2f12b08f0794 | yes | alive at wave 6 | 7 |
| 3 | headless | 4dffddd39e64 | yes | died wave 5 (stomp) | 4 |
| 3 | view-default | ab1cb5e582f7 | no | died wave 5 (rocket) | 4 |
| 3 | view-hold0 | 4dffddd39e64 | yes | died wave 5 (stomp) | 4 |

Hold 0 equals headless on 3 of 3 seeds. The default hold (-1) changes the bytes on 3 of 3 and the fate on 1 of 3 (seed 2: alive at the wave-6 limit headless, killed by the stomp at wave 5 under the hold); seed 3 dies on the same wave to a different killer (rocket instead of stomp).

