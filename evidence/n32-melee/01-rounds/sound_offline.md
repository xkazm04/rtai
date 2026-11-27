# n32 melee 01h: pistol and rifle sound apart (offline proof)

Model: each take of the bank file, resampled as Godot pitch_scale p does (ffmpeg asetrate=44100*p, aresample=44100, volume=gain dB), at both ends of the cue's jitter (pitch*(1-j), pitch*(1+j)). Length = last sample within -40 dB (1 percent) of the take's own peak. Centroid = magnitude-weighted mean frequency of a node FFT (radix-2, whole take). Scripts: build/n32/01-sound/model.mjs, run.mjs (scratch).

New rows: shot_cop_pistol pitch 1.4 gain -6 jitter 0.05 takes 4; shot_swat_rifle pitch 0.95 gain -2 jitter 0.02 takes 3; shot_gunner_cannon unchanged (0.6, 0, 0.04, 3). Before: pistol 1.0/-3/0.06, rifle 0.9/-3/0.04.

### before

| cue | take | jitter end | pitch | length ms (to -40 dB) | centroid Hz |
|---|---|---|---|---|---|
| shot_cop_pistol | 1 | lo | 0.94 | 403 | 3380 |
| shot_cop_pistol | 1 | hi | 1.06 | 358 | 3809 |
| shot_cop_pistol | 2 | lo | 0.94 | 352 | 3631 |
| shot_cop_pistol | 2 | hi | 1.06 | 313 | 4183 |
| shot_cop_pistol | 3 | lo | 0.94 | 517 | 3604 |
| shot_cop_pistol | 3 | hi | 1.06 | 459 | 4058 |
| shot_cop_pistol | 4 | lo | 0.94 | 354 | 2737 |
| shot_cop_pistol | 4 | hi | 1.06 | 314 | 3085 |
| shot_swat_rifle | 1 | lo | 0.864 | 550 | 2588 |
| shot_swat_rifle | 1 | hi | 0.936 | 508 | 2803 |
| shot_swat_rifle | 2 | lo | 0.864 | 438 | 2300 |
| shot_swat_rifle | 2 | hi | 0.936 | 405 | 2487 |
| shot_swat_rifle | 3 | lo | 0.864 | 586 | 1812 |
| shot_swat_rifle | 3 | hi | 0.936 | 541 | 1961 |
| shot_gunner_cannon | 1 | lo | 0.576 | 826 | 1725 |
| shot_gunner_cannon | 1 | hi | 0.624 | 762 | 1869 |
| shot_gunner_cannon | 2 | lo | 0.576 | 657 | 1524 |
| shot_gunner_cannon | 2 | hi | 0.624 | 607 | 1678 |
| shot_gunner_cannon | 3 | lo | 0.576 | 879 | 1203 |
| shot_gunner_cannon | 3 | hi | 0.624 | 811 | 1302 |

Bars (before):

- pistol max len < rifle min len: 517 vs 405 -> NOT MET
- pistol min centroid > rifle max centroid: 2737 vs 2803 -> NOT MET
- rifle min centroid > cannon max centroid: 1812 vs 1869 -> NOT MET

### after

| cue | take | jitter end | pitch | length ms (to -40 dB) | centroid Hz |
|---|---|---|---|---|---|
| shot_cop_pistol | 1 | lo | 1.33 | 285 | 4675 |
| shot_cop_pistol | 1 | hi | 1.47 | 258 | 4860 |
| shot_cop_pistol | 2 | lo | 1.33 | 249 | 5178 |
| shot_cop_pistol | 2 | hi | 1.47 | 225 | 5514 |
| shot_cop_pistol | 3 | lo | 1.33 | 366 | 5045 |
| shot_cop_pistol | 3 | hi | 1.47 | 331 | 5305 |
| shot_cop_pistol | 4 | lo | 1.33 | 250 | 3838 |
| shot_cop_pistol | 4 | hi | 1.47 | 226 | 4111 |
| shot_swat_rifle | 1 | lo | 0.931 | 511 | 2788 |
| shot_swat_rifle | 1 | hi | 0.969 | 491 | 2902 |
| shot_swat_rifle | 2 | lo | 0.931 | 407 | 2474 |
| shot_swat_rifle | 2 | hi | 0.969 | 391 | 2573 |
| shot_swat_rifle | 3 | lo | 0.931 | 544 | 1950 |
| shot_swat_rifle | 3 | hi | 0.969 | 522 | 2028 |
| shot_gunner_cannon | 1 | lo | 0.576 | 826 | 1725 |
| shot_gunner_cannon | 1 | hi | 0.624 | 762 | 1869 |
| shot_gunner_cannon | 2 | lo | 0.576 | 657 | 1524 |
| shot_gunner_cannon | 2 | hi | 0.624 | 607 | 1678 |
| shot_gunner_cannon | 3 | lo | 0.576 | 879 | 1203 |
| shot_gunner_cannon | 3 | hi | 0.624 | 811 | 1302 |

Bars (after):

- pistol max len < rifle min len: 366 vs 391 -> MET
- pistol min centroid > rifle max centroid: 3838 vs 2902 -> MET
- rifle min centroid > cannon max centroid: 1950 vs 1869 -> MET
