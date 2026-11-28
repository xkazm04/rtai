# Cop 9 at the crosswalk

In seed 12, wave 1, patrol cop 9 breaks on tick **1094** in both recordings. With the shipped retreat it walks for 179 ticks and fires again on **1299**. With the trial it walks for 29 ticks and fires on **1182**. Rivet has **117 fewer simulation ticks (1.95 s)** before that cop's next round.

| Cop 9 | Shipped ×1 | Trial ×0.166667 |
|---|---:|---:|
| Last round before break, tick / frame | 1083 / 932 | 1083 / 932 |
| Morale break, tick / frame | 1094 / 943 | 1094 / 943 |
| Ticks walking in panic | 179 (2.98 s) | 29 (0.48 s) |
| Distance walked along retreat path | 8.67 m | 0.98 m |
| First tick out of panic / frame | 1273 / 1134 | 1123 / 978 |
| First round after retreat, tick / frame | 1299 / 1166 | 1182 / 1037 |
| Ticks from regroup to round | 26 | 59 |

The camera follows the same blue-uniformed cop beside the fallen officer on the crosswalk. The first two columns of the strip show the same last shot and break. In the shipped take the cop crosses several stripes toward the lower pavement before turning back to fire. In the trial it regroups alongside the fallen officer and fires again from the crossing. The last two columns show each arm's own regroup and shot. [Eight labelled frames](take_frames.jpg)

Both recordings start at tick 196 and wave 1 spawns on tick 256. The first 977 source JPEGs matched byte for byte. Frame 978 is the first visible difference, when the trial cop regroups. The event records identify both the fighter and the camera target as 9. Frame numbers start at 1. The table uses recorded event frames because a displayed frame can hold a simulation tick. Distances sum the cop's position changes on each panic tick in a headless replay, including the step into panic. [Take summary and frame-indexed events](../../../../n31/foes/takes/ranged_panic.json)

**Seed selection.** Across the 20 b51 average runs, every seed had patrol-cop morale retreat in wave 1. The largest wave-1-or-2 count was seed 15, wave 2 (667 idle foe-ticks), but that wave already spawns 84 ticks apart across the two arms. The largest wave-1 count, seed 3 (615), had no surviving panicking cop that fired again in that wave. Seed 12 (601) is the next-highest wave-1 count and keeps cop 9 in view through both return shots.

Both sides ran at `17cbe4b6b`, average bot, greedy picks, wheel controls and 32 px/m. The owner clip is `ranged_panic_side.mp4` in the n33 foes masters. FFprobe verified H.264, 1920 × 1080, 60 fps, 1,200 frames and 20.000 s. [Trial and shipping bars](lever.md)
