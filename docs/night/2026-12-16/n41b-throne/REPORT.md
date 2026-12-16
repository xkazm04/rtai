# N41b · The King’s throne-car

## Design note and how it plays now

- Now the near rider has a solid step under the boot even when the roof leans away. Watch frame 86, then the wheel arch and the shadow across the pale pavement at frame 166. The two guards at the back still run on the street.
- The upper coach pivots at the sill. The chassis carries the arches, tread and two sliding steps. Each front wheel steers into the turn, each hub rolls according to its own travel, and the deck stays registered with the 2D actors. The car reuses its last image once the King steps down. The road shadow follows the same low frame and high deck.
- This remains a separate experiment. In the regular arena the existing car draws its original shadow, walls and roof. The sole change to the shared draw path calls the optional override before the box shadow. Only the study installs the override. No game rules, default, input, boss timings or stats changed. No work on the separate 3D spike.
- One author from 07:21 to the final visual change at 10:56 Prague, including capture, review and directing the other lanes. This elapsed time includes work beyond art production. The project already owned the source drawings. There is no comparable time log for the original painted car.

## How to view

Run from the integrated checkout. Remove --bot=boss for hand control. Use --view=tilt70 for the high camera. Use arena with the same arguments for the painted control. The original 3D pass is in the n41-int checkout.

```sh
node tools/dev/run.mjs throne_arena --windowed --timeout=180 -- --boss=king --bot=boss --seed=2 --rigs --view=tilt --boss-cam --n41=on --ppm=32
```

All three comparisons use the same local game at 60 fps, ticks 760–1095. First pass left, revision right. The primary and high-angle films use matched 48 px/m captures and a 1.22× crop. The supporting 32 px/m film shows the native camera scale. Original frames, paired probe results, rider traces and measurements are with the local throne masters under build/n41b-masters. All play here was automated.

## Implementation and coverage

Paths updated after [promotion](../VERDICT.md). The recommendation below records the earlier design review.

- `project/features/bosses/king/throne_stage.gd` positions the orthographic film. `project/features/bosses/king/throne_model.gd`, `project/features/bosses/king/throne_panels.gd` and `project/features/bosses/king/throne_ink.gdshader` produce the geometry and finish.
- `project/features/bosses/king/throne_tyres.gd` and `project/features/bosses/king/throne_shadow.gd` track travel and ground contact. The callback is in `project/features/bosses/king/king_car_stack.gd`.
- `project/tests/unit/test_throne_model.gd` and `project/tests/unit/test_throne_tyres.gd` cover geometry, lean, shadows, wheel travel and discontinuities.

## What survived comparison

- **Footing.** Projected the actual step triangles against two hand-marked sole centres on each visible standing leg card. Ten traces across seeds 2, 8, 17, 33 and 41 gave 56,852 marks. The first-pass top missed 21,585. The revised step caught all of them including 140 on the bevel. A later duel exposed 41 misses across 6,472 marks, at the inside heel during the swat and the outside toe during a spin. Shifting the support forward and widening the low slide by 5 cm closed those. Four further 1,800-tick windows with orbit, duel, dodge and parry gave 21,518 marks, 63 on a bevel and none beyond it. This checks alignment of artwork. It does not infer a 3D foot or measure weight.
- **Ink and surface.** Across 360 headings at each pitch, the fraction of perimeter pixels darker than luma 46 at 32 px/m rose from 57.5% and 58.5% to more than 99.9%. Worst individual view in the final eight sets was 99.35%. The extra trim initially made the 48 px/m surface flicker more. Tested five close-view widths and chose a nine-sample filter whose radius varies with screen coverage.
- **Light and movement.** The first hinged deck went from luma 75 to 38 at a sharp lean. Correcting normals for shear removed the dark flash. The revised chassis closed an opening behind the rear fender. The 2,520-frame test of the revised pan, two pitches × seven postures × 180 headings at 64 px/m, had no clipping or missed tyre contacts. A second wheel-well lining did not improve the remaining tiny openings and was discarded. A single projected shadow still had a sharp corner on pale concrete. Three stepped bands read better there.
- **Isolation.** The standard arena matched all 2,824 first-pass JPEGs across seven matched runs with the callback reordered. Another 300 top-down study frames matched. Separate reduced-motion and night-off runs at both pitches matched their gameplay probes. The final 32 and 48 px/m films match all 4,384 sampled rows and the events in their respective first-pass captures. Earlier checks also covered the combo camera and two reaching attacks. Thirty-one focused GUT tests passed.
- **On foot.** In two 4,400-tick duels the King stepped down at ticks 1718 and 1742. At 55° and 70° each parked target returned a single distinct image over 89 and 88 samples, respectively. A separate diagnostic hid all geometry after dismount. The plate stayed visible until a forced refresh at each pitch. The parked wheels stayed still and neither tread remained extended.

### Roof measurements

Mean absolute second difference of a patch registered to the rotating roof, relative to the first pass. Lower is steadier. The detail check uses the Laplacian of the mean registered patch. Measurements use the final print treatment and precede the small underboard adjustment.

| Screen scale | Flicker 55° | Flicker 70° | Detail 55° | Detail 70° |
| --- | ---: | ---: | ---: | ---: |
| 24 px/m | −24.8% | −26.4% | −2.3% | −1.5% |
| 32 px/m | −12.2% | −12.0% | +1.3% | +1.0% |
| 48 px/m | −7.0% | −6.6% | −0.2% | −0.2% |
| 64 px/m | −9.6% | −7.8% | +1.4% | +1.6% |

### Frame cost

D3D12, RTX 4090, 1280 × 720, fixed 60 Hz simulation, vsync off. Eighteen 1,100-tick seed 2 arena runs. The other three workers paused their Godot jobs. The run ledger reported no contention at the boundaries. Ran each view in both orders, then added a third order because the 55° frame time varied. Values are the means of three per-run medians and p99s, the median draw count after 100 frames and the engine’s mean end-of-run video memory estimate. The first mesh is 9fc5c6a58, the revised and painted arenas d1eeac5c2.

| Pitch | Shell | p50 ms | p99 ms | Draw calls | Video MiB |
| --- | --- | ---: | ---: | ---: | ---: |
| 55° | Painted | 9.88 | 15.42 | 610 | 951 |
| 55° | First mesh | 8.20 | 15.09 | 490 | 977 |
| 55° | Revised mesh | 9.66 | 15.42 | 493 | 962 |
| 70° | Painted | 12.39 | 19.46 | 651 | 985 |
| 70° | First mesh | 12.27 | 18.99 | 531 | 1,002 |
| 70° | Revised mesh | 11.59 | 17.84 | 534 | 997 |

The revision saved 117 draw calls versus paint and added three versus the first mesh at both pitches. No settled frame exceeded 33 ms. The revised 55° medians ranged from 8.25 to 12.24 ms. Timing and memory varied enough to withhold a speed claim. In the benchmark all three shells reported the same shutdown issue, with 263 resources in each run.

## Still weak

- The crown and cape can occlude the far rider. Some printed boots touch the bevel rather than the centre of the board. The rear pushers sometimes read as riders hanging beyond the bumper. The 70° view hides much of the wheel detail.
- Registered roof contrast is 1.3–2.2% lower. A tiny cutout at a wheel opening can survive a steep spin. The earlier square shadow is gone, but the translucent bands can show against bright concrete.
- The 640 × 640 film requires its own render target. Shutdown is not clean. Seven original arena runs, seven first-pass studies and nine revised captures all logged a CanvasItem RID, 1,362–1,381 ObjectDB instances, 261 resources and allocator pages at exit. Counts vary with scenario. No script or shader errors in retained takes.

## Calls for the owner

- Keep the 3D car as a separate study? Yes. Retain the painted car for ordinary play and judge the revised turn on the 32 px/m clip before any migration.
