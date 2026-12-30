# n45 frame-cost: journal

**Seen first (04:40, seed 7, average bot, waves 1 to 3, windowed 1080p, machine 68-79 % busy).** Span probe, share of
script time per drawn frame: people's drawing (`street_cast` `_draw`) 14 %, papers, steam and pigeons (`street_air` `_draw`)
14 %, contact shadows (`rig_cast_shadows` `_draw`) 11 %. Beside them the sim's own step, outside that probe.
**Worst:** the first four seconds of wave 2 (ticks 1575 to 1810): 26.8 ms a frame against 14 around it, half of it redraws,
1006 draw calls against 600. Every contact shadow is eight 20-point polygons, built point by point in script and cut into
triangles anew, for every body and every bystander, every tick.
**What will be different:** the same picture from shapes cut once. One can tell by the work counts of a frame, by script
time on one tape with the old and the new files in turn, and by equal pictures at fixed ticks.
