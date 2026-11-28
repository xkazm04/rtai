# Why the SWAT runs gain little bearing

The old goal was a median 20.4 m from the mover, and its fixed street offset often sent the mover along Rivet’s approach line or back to a spot it already occupied: the median leg covered 3.41 m in 0.75 s for only 7.3° of bearing, with 25 danger cancellations and 17 arrivals (median 3.9 m from launch to goal). Round 3 raised the mover’s speed from 3.40 to 5.44 m/s without increasing the required angular travel, and on the six matched historical track seeds the median continuous moving-flank period after release fell from 1.7 to 0.9 s, while over ten seeds launches fell from 67 to 63 and flank share fell from 6,768/38,932 (17.38%) to 4,017/35,757 (11.23%).

## Ten-seed cause run

Fresh six-signature default at `208e3ab20`, average bot, seeds 1–10, ten-wave cap, greedy picks and wheel controls. A revision snapshot under `build/` recorded each call to `start_run`, the shared leg and both live positions after every simulation tick, plus the branch that cleared the run. All ten gameplay result files matched the [ordinary six-signature results](../flip/on6/runs/) byte for byte. The historical speed comparison above uses the [round-2 tracks](on2/runs/) available in both rounds (seeds 3, 4, 7, 8, 9 and 10) and the [round-3 tracks](on3/runs/) at six-tick resolution. It counts successive flank samples starting at the first sample after each recorded launch, including a zero when that first sample was already outside flank. The two sets of seeds follow different fights after the speed changes.

The 89 fresh legs start on the tick the gait launched the mover. A lower-ID holder has already fired when the mover steps. For a higher-ID holder the gait anticipates the round due later in the same tick. Duration counts active ticks at 60 Hz. Ground distance sums the mover’s individual steps, starting at its pre-step launch position. Bearing is the absolute shortest angle from its launch position to its final position about Rivet’s position at launch. The recent-shot counter’s 44-tick windows can cover just part of a leg.

Endings: danger 25, holder unavailable 23, arrival 17, timeout 9, partner death 9, mover death 6. Arrival means within 1 m of the saved goal, and timeout means the 150-tick deadline elapsed. The shared decision also releases either member inside the 4 m danger radius and checks whether the holder can still cover (range, sight and availability). Death marks the last active tick of that pair.

| Seed | Wave | Launch tick | Mover | Holder | Duration (s) | Ground (m) | Bearing (°) | End |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| 1 | 3 | 2090 | 31 | 30 | 1.567 | 8.51 | 9.5 | danger |
| 1 | 4 | 2769 | 40 | 39 | 1.000 | 4.38 | 6.4 | danger |
| 1 | 7 | 5614 | 68 | 72 | 2.150 | 9.89 | 13.7 | holder unavailable |
| 1 | 7 | 5749 | 72 | 68 | 0.250 | 1.03 | 0.4 | danger |
| 2 | 4 | 2888 | 44 | 43 | 2.500 | 9.85 | 4.2 | timeout |
| 2 | 4 | 3151 | 44 | 43 | 2.133 | 11.60 | 72.1 | arrival |
| 2 | 4 | 3281 | 44 | 43 | 0.900 | 4.90 | 0.9 | holder unavailable |
| 3 | 3 | 2042 | 32 | 31 | 1.700 | 5.86 | 13.1 | mover death |
| 3 | 3 | 2056 | 30 | 28 | 1.567 | 6.18 | 7.2 | holder unavailable |
| 3 | 3 | 2216 | 31 | 28 | 0.333 | 1.81 | 1.7 | holder unavailable |
| 3 | 3 | 2335 | 28 | 31 | 1.667 | 9.66 | 11.9 | mover death |
| 3 | 7 | 6599 | 69 | 72 | 2.500 | 13.60 | 83.6 | timeout |
| 3 | 7 | 6764 | 72 | 69 | 0.633 | 2.98 | 12.9 | arrival |
| 3 | 7 | 6971 | 72 | 69 | 0.117 | 0.63 | 0.6 | arrival |
| 3 | 7 | 7011 | 69 | 72 | 1.267 | 6.89 | 34.6 | partner death |
| 4 | 3 | 2860 | 33 | 30 | 2.500 | 3.56 | 1.6 | timeout |
| 4 | 3 | 3120 | 33 | 30 | 1.167 | 5.89 | 47.6 | danger |
| 4 | 3 | 3251 | 30 | 33 | 1.150 | 5.88 | 39.5 | danger |
| 4 | 4 | 4105 | 45 | 40 | 0.617 | 1.25 | 1.3 | holder unavailable |
| 4 | 4 | 4268 | 45 | 40 | 0.167 | 0.69 | 0.5 | holder unavailable |
| 4 | 4 | 4335 | 45 | 40 | 0.367 | 1.33 | 3.4 | danger |
| 4 | 4 | 4500 | 45 | 40 | 0.650 | 2.23 | 2.5 | danger |
| 4 | 4 | 4642 | 45 | 40 | 0.417 | 2.26 | 17.2 | danger |
| 4 | 8 | 12974 | 80 | 83 | 0.567 | 2.96 | 1.3 | holder unavailable |
| 4 | 8 | 13021 | 83 | 80 | 2.500 | 13.48 | 16.1 | timeout |
| 4 | 8 | 13269 | 80 | 83 | 2.500 | 12.47 | 35.7 | timeout |
| 4 | 8 | 13529 | 83 | 80 | 2.500 | 13.60 | 111.9 | timeout |
| 4 | 8 | 13789 | 80 | 83 | 1.183 | 6.26 | 11.2 | arrival |
| 4 | 8 | 13970 | 83 | 80 | 0.233 | 1.27 | 3.7 | arrival |
| 4 | 8 | 14043 | 80 | 83 | 0.667 | 3.17 | 12.9 | arrival |
| 4 | 8 | 14083 | 83 | 80 | 0.983 | 5.35 | 18.4 | arrival |
| 4 | 8 | 14268 | 83 | 80 | 0.850 | 4.62 | 21.5 | arrival |
| 4 | 8 | 14340 | 80 | 83 | 0.517 | 2.79 | 12.3 | arrival |
| 4 | 8 | 14450 | 83 | 80 | 0.533 | 2.90 | 6.2 | arrival |
| 4 | 8 | 14581 | 80 | 83 | 0.417 | 2.26 | 9.6 | arrival |
| 4 | 8 | 14704 | 83 | 80 | 0.350 | 1.90 | 7.2 | arrival |
| 4 | 8 | 14830 | 80 | 83 | 0.500 | 2.72 | 10.3 | holder unavailable |
| 5 | 3 | 2779 | 28 | 29 | 0.150 | 0.81 | 0.1 | holder unavailable |
| 5 | 3 | 2838 | 28 | 29 | 0.117 | 0.58 | 1.4 | holder unavailable |
| 5 | 3 | 3194 | 29 | 28 | 0.017 | 0.09 | 0.5 | danger |
| 5 | 3 | 3238 | 29 | 28 | 0.283 | 1.54 | 5.6 | holder unavailable |
| 5 | 6 | 8625 | 59 | 67 | 0.750 | 3.91 | 1.4 | holder unavailable |
| 5 | 6 | 8808 | 67 | 59 | 0.750 | 4.08 | 7.7 | holder unavailable |
| 5 | 7 | 9632 | 74 | 72 | 0.417 | 2.25 | 1.3 | partner death |
| 5 | 7 | 9746 | 78 | 74 | 2.500 | 9.82 | 14.5 | timeout |
| 5 | 7 | 10006 | 74 | 78 | 1.933 | 9.77 | 82.7 | holder unavailable |
| 5 | 9 | 12711 | 106 | 103 | 1.050 | 5.67 | 1.2 | danger |
| 5 | 9 | 12841 | 106 | 103 | 0.167 | 0.91 | 8.8 | partner death |
| 5 | 10 | 14263 | 115 | 113 | 0.750 | 3.50 | 0.8 | mover death |
| 6 | 3 | 3095 | 30 | 33 | 2.500 | 10.34 | 9.4 | timeout |
| 6 | 3 | 3249 | 33 | 30 | 0.533 | 2.82 | 5.0 | partner death |
| 6 | 4 | 4448 | 51 | 47 | 0.200 | 0.96 | 6.5 | holder unavailable |
| 6 | 4 | 4474 | 47 | 51 | 0.467 | 2.52 | 32.9 | danger |
| 6 | 4 | 4520 | 51 | 47 | 0.483 | 1.86 | 1.3 | danger |
| 6 | 4 | 4659 | 51 | 47 | 0.500 | 2.06 | 17.2 | danger |
| 7 | 3 | 2274 | 32 | 29 | 1.783 | 8.74 | 10.2 | danger |
| 7 | 3 | 2305 | 36 | 37 | 1.783 | 5.92 | 7.3 | holder unavailable |
| 7 | 3 | 2404 | 38 | 29 | 0.250 | 1.36 | 0.2 | holder unavailable |
| 7 | 3 | 2435 | 29 | 38 | 1.450 | 7.46 | 16.7 | danger |
| 7 | 3 | 2468 | 36 | 37 | 1.083 | 5.14 | 19.8 | danger |
| 7 | 3 | 2585 | 29 | 38 | 0.633 | 3.45 | 43.9 | danger |
| 7 | 3 | 2728 | 36 | 37 | 0.067 | 0.36 | 0.4 | danger |
| 7 | 3 | 2791 | 38 | 29 | 0.083 | 0.40 | 4.1 | holder unavailable |
| 7 | 3 | 2808 | 37 | 36 | 1.317 | 7.16 | 7.3 | partner death |
| 7 | 3 | 2823 | 29 | 38 | 1.983 | 10.79 | 61.7 | arrival |
| 7 | 3 | 2953 | 29 | 38 | 0.050 | 0.27 | 0.6 | arrival |
| 7 | 3 | 2960 | 29 | 38 | 0.050 | 0.27 | 0.7 | arrival |
| 7 | 3 | 2967 | 29 | 38 | 0.133 | 0.73 | 2.8 | partner death |
| 7 | 5 | 5254 | 54 | 55 | 0.317 | 1.21 | 1.3 | danger |
| 8 | 3 | 2560 | 29 | 34 | 0.800 | 4.21 | 5.0 | holder unavailable |
| 8 | 3 | 2727 | 34 | 29 | 0.717 | 2.61 | 5.2 | danger |
| 8 | 4 | 3236 | 44 | 41 | 1.217 | 6.54 | 10.1 | partner death |
| 8 | 4 | 3253 | 45 | 48 | 1.567 | 7.77 | 3.7 | partner death |
| 8 | 4 | 3358 | 44 | 50 | 0.150 | 0.81 | 9.3 | danger |
| 8 | 4 | 3488 | 45 | 50 | 0.133 | 0.59 | 6.1 | danger |
| 8 | 4 | 3624 | 45 | 50 | 0.217 | 1.18 | 7.8 | mover death |
| 8 | 8 | 9364 | 80 | 85 | 1.267 | 3.04 | 4.4 | holder unavailable |
| 8 | 8 | 9557 | 80 | 85 | 1.950 | 10.22 | 16.1 | danger |
| 9 | 4 | 4185 | 47 | 46 | 0.950 | 1.24 | 2.6 | holder unavailable |
| 9 | 4 | 4201 | 45 | 40 | 0.633 | 3.41 | 1.5 | holder unavailable |
| 9 | 4 | 4297 | 46 | 47 | 1.100 | 5.78 | 35.1 | danger |
| 9 | 4 | 4317 | 40 | 45 | 0.500 | 2.72 | 20.0 | mover death |
| 9 | 4 | 4429 | 46 | 47 | 2.350 | 12.78 | 91.2 | arrival |
| 9 | 4 | 4606 | 46 | 47 | 0.450 | 2.45 | 1.4 | danger |
| 9 | 5 | 5378 | 54 | 53 | 0.383 | 1.20 | 2.6 | mover death |
| 9 | 7 | 8232 | 77 | 74 | 2.500 | 8.98 | 16.8 | timeout |
| 9 | 7 | 8603 | 80 | 77 | 0.817 | 4.44 | 21.6 | arrival |
| 10 | 4 | 3106 | 48 | 50 | 1.067 | 5.07 | 3.6 | partner death |
| 10 | 4 | 3122 | 46 | 40 | 0.917 | 4.99 | 20.8 | holder unavailable |

## How close the pairs stand

The median separation between the midpoints of two simultaneously living, reciprocally linked pairs was **5.42 m** across 1,390 pair-to-pair tick observations. Each unordered pair of midpoints contributes once per tick, including stationary ticks. Only the following seed/waves contained two such pairs.

| Seed | Wave | Observations | Median centroid distance (m) |
| ---: | ---: | ---: | ---: |
| 3 | 3 | 161 | 5.62 |
| 7 | 3 | 631 | 5.94 |
| 8 | 4 | 173 | 6.90 |
| 9 | 4 | 178 | 3.73 |
| 10 | 4 | 247 | 3.64 |
