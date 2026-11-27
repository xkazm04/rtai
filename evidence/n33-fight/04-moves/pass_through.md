# Drawn weapon overlap in the first three gauntlet waves

Measured product commit `46f2690aeab023275e826c019274e786c20dd01f`. **40 of 239 swings (16.7%)** put the claw inside a living enemy's body circle without that enemy receiving any contact or reaction during the swing. **18** of those swings overlapped the missed enemy during the simulation's cutting ticks. The zero pass-through bar fails.

All ten seeds cleared all three waves. With average bot, random picks, wheel controls and the live pick view, every melee swing used the claw. The sample supports a claw result only.

| Weapon · 46f2690ae | Swings | Swings with no event within ±3 ticks | Distinct overlap ticks without event ±3 | Swings with target untouched all swing | Damaging hits with gap >0.5 m | Blocks with gap >0.5 m |
|---|---:|---:|---:|---:|---:|---:|
| Claw | 239 | 58 | 328 | 40 | 3 / 219 | 3 / 28 |
| Katana | 0 | — | — | — | — | — |
| Electro baton | 0 | — | — | — | — | — |
| Plasma sword | 0 | — | — | — | — | — |
| Chainsaw | 0 | — | — | — | — | — |

The 58 swings include 18 additional swings where the contacted enemy overlapped the drawn claw again more than three ticks away from its earlier or later event. Of the 328 unmatched overlap ticks, **190** involved an enemy that stayed untouched throughout its swing. Restricting the geometry check itself to nominal claw contact ±3 (swing start +1 through +7) gives **19 swings / 40 ticks**. Restricting it to actual simulation cut ticks gives **28 swings / 53 ticks**, including **18 swings / 28 ticks** with a wholly untouched enemy. Requiring one full 32 px/m world pixel of penetration still gives 53 swings with an unmatched tick and 36 with an untouched enemy.

| Seed · 46f2690ae | Swings | Swings with unmatched overlap ±3 | Untouched-enemy swings | Unmatched ticks |
|---|---:|---:|---:|---:|
| 1 | 7 | 1 | 1 | 5 |
| 2 | 32 | 12 | 9 | 98 |
| 3 | 30 | 6 | 5 | 22 |
| 4 | 28 | 5 | 2 | 32 |
| 5 | 7 | 3 | 3 | 4 |
| 6 | 31 | 9 | 5 | 66 |
| 7 | 25 | 6 | 4 | 26 |
| 8 | 19 | 3 | 2 | 5 |
| 9 | 29 | 6 | 4 | 27 |
| 10 | 31 | 7 | 5 | 43 |

## Deepest overlaps

Each row is the deepest unmatched overlap of a distinct swing, ranked by penetration inside the enemy's circle. All five reach within one source pixel of the centre, so their numerical ordering is sensitive to the raster sample. The angle is the enemy centre's angular distance beyond the nearest edge of the simulation's hit arc. All five below occur during recovery. The arc tick identifies the nearest tick on which the simulation actually tested a cut. Two enemies blocked earlier in their swing.

| Seed · 46f2690ae | Swing start | Overlap tick | Weapon | Enemy (ID) | Centre distance (m) | Penetration (m) | Off arc | Arc tick | Same-target event in swing |
|---:|---:|---:|---|---|---:|---:|---:|---:|---|
| 6 | 2986 | 3007 | claw | riot cop (36) | 0.830 | 0.4494 | 43.4° | 2995 | block, 2990 |
| 3 | 717 | 740 | claw | patrol cop (3) | 1.134 | 0.4490 | 59.9° | 726 | none |
| 2 | 727 | 744 | claw | patrol cop (13) | 1.140 | 0.4478 | 61.8° | 736 | none |
| 7 | 2806 | 2824 | claw | patrol cop (35) | 1.154 | 0.4476 | 67.6° | 2815 | none |
| 10 | 2363 | 2376 | claw | riot cop (38) | 1.157 | 0.4476 | 57.4° | 2372 | block, 2367 |

For the stricter group of five where the enemy received no event anywhere in the swing, the three untouched patrol cops above lead. Seed 9 tick 2088 follows (patrol cop 19, 1.126 m, 75.5° off arc), then seed 2 tick 2536 (riot cop 36, 1.304 m, 74.3°). The deepest wholly unanswered overlap **during a tested cut** was seed 3 tick 2102, claw against riot cop 29 at 1.929 m, 33.8° outside the arc, penetrating 0.444 m.

## Contacts with a visible gap

The gap is measured on the event tick, from the nearest drawn weapon pixel or arc to the edge of the body circle at the signal position. Each damaging hit here was a kill.

| Seed · 46f2690ae | Tick | Weapon | Enemy (ID) | Event | Gap (m) |
|---:|---:|---|---|---|---:|
| 2 | 2492 | claw | riot cop (36) | block | 0.952 |
| 2 | 2493 | claw | riot cop (28) | block | 1.417 |
| 2 | 2518 | claw | riot cop (35) | kill | 1.028 |
| 2 | 2520 | claw | riot cop (28) | kill | 1.319 |
| 3 | 2104 | claw | patrol cop (35) | kill | 0.946 |
| 9 | 3230 | claw | riot cop (35) | block | 0.647 |

## Measurement and reproduction

The headless probe instantiated `res://dev/gauntlet/gauntlet.tscn` ten times sequentially in one process. Its observer uses the scene's own live pick-view setup and physics callback, including the last-kill hold and bot pick timing. Seeds 1–10 used `--bot=average --pick=random --controls=wheel --waves=3 --pick-view`, tilt70 at 32 px/m and fixed 60 fps. Stage tick is the timestamp throughout. Hit-stop and menu frames sharing a stage tick count once. The sample covers 83, 85 and 71 swings in waves 1, 2 and 3 respectively.

- **Drawn geometry.** After posing, record the visible card's actual texture, frame, mirror and world transform. For a strike cell, isolate its striking pincer using the per-cell source-art outline and retain native pixels with alpha ≥64/255. All 24 claw-grid outlines were checked against the pictures. A baton briefly remained visible during a wheel transition in a claw swing. Its two observed cells have their own masks. Neutral gait, facing and roll cells have no strike geometry. The live crescent uses the swipe view's recorded radius, origin, oldest and newest angles, 16 subdivisions, sinusoidal taper and 2 px rim. The probe also records visible held-blade endpoints and the smear view's own bands when present. The sim's hit cone supplies only the reported angle. [Cell outlines](cell_masks.json) · [Geometry calculation](score_geometry.py)
- **Body and events.** Compare with each living fighter's runtime combat radius at its position plus `ShotLift.up_m()`, the view's body-hit height. Camera pitch compresses both in the same way. The raw trace includes living neighbours within 8 m and all signalled contact positions, including kills. Count a tick once when any overlapped target lacks a matching same-swing, same-target event within three ticks either way. Wounds, shield blocks, direct contacts, kills, reaction signals and newly struck targets are observed. Multiple signals for one enemy on one tick count once. The reverse check uses the stored position from the direct hit, kill or block before the body is moved. All 247 distinct event groups had a sampled frame. [Per-swing results](pass_through.json)
- **Precision.** The body is a circle and the weapon sample uses painted pixel centres. These are geometry counts before scene occlusion. Near-edge classifications depend on hand placement at the wrist and the alpha cutoff. The 1 px sensitivity check above measures how many findings survive a larger margin. A blank angle in the raw results means that swing supplied no eligible sim arc.

Run the same dev entry as the phase probe with the five play flags above, absolute `--out` and full `--commit`. The probe writes one raw file per seed. Run `python score_streets.py` in this directory with NumPy, Pillow and Shapely installed to score the archived raw traces. [Scoring script](score_streets.py) · [Raw seed files](raw)

Both ten-seed runs returned 0 with a fresh tenth-seed result and zero script errors. The final run logged the headless kill-shader diagnostic and retained objects and resources at shutdown. Each archived swing has consecutive stage ticks, and every recorded event has a matching pose frame.
