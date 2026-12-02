# CL-16 escape probe: before (both flags off) | after (--heat-ladder=on --heat-zone=on)

Median over seeds 1-5; seconds to heat 0 (capped runs count as 180 s), re-sightings while fleeing, most cops engaged.

| Script | Level | Seconds to 0, before | after | Re-sightings, before | after | Cops engaged, before | after |
|---|---|---|---|---|---|---|---|
| hide | 1 | 25.0 | 40.0 | 0 | 0 | 3 | 3 |
| hide | 2 | 50.0 | 100.0 | 0 | 0 | 4 | 4 |
| hide | 3 | 75.0 | 180.0 | 0 | 0 | 6 | 6 |
| walk | 1 | 45.1 | 37.6 | 2 | 2 | 3 | 3 |
| walk | 2 | 71.2 | 59.3 | 2 | 2 | 4 | 4 |
| walk | 3 | 101.0 (1 capped) | 91.6 | 4 | 3 | 6 | 6 |
| drive | 1 | 60.3 (1 capped) | 13.1 | 4 | 1 | 3 | 3 |
| drive | 2 | 180.0 (4 capped) | 67.4 (1 capped) | 22 | 5 | 4 | 4 |
| drive | 3 | 180.0 (5 capped) | 146.0 (2 capped) | 22 | 11 | 6 | 6 |
| dash | 1 | 70.7 | 21.3 | 8 | 4 | 3 | 3 |
| dash | 2 | 142.4 | 90.8 | 10 | 8 | 4 | 4 |
| dash | 3 | 178.6 (2 capped) | 154.1 | 11 | 11 | 6 | 6 |

## Bars

- MISS: hide cools >= 2x slower than drive, heat 2 (after)
- MISS: hide cools >= 2x slower than drive, heat 3 (after)
- MISS: drive from heat 3 reaches 0 in <= 60 s (after)
- MISS: re-sightings while fleeing not lower (walk+drive, all levels)
