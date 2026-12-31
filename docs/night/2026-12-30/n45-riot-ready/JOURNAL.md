# n45 riot-ready: journal

- **Seen (chase seed 2, window, one run of the old code, 06:23):** ticks 1566 to 1572 and 1585 to 1592, 12 to 29 ms a frame where 7 to 8 is usual. The worst: 25 and 26 ms (riot), 29 ms (SWAT).
- **Why:** nothing is read on the drawing thread. `FightWarm` asks the loader's threads for all of a kind's kill sheets in the frame it first sees him stand, about twenty at once, some 200 MB unpacked a kind.
  While they unpack side by side, everything else in the frame (scripts, flush, draw) runs two to three times slower.
- **What will be different:** the sheets are read from wanted level 3 on, when such a crew becomes possible, and one after the other, never two at once. When he then comes, all is there.
- **How one tells:** no frame over 18 ms at those ticks, and none new where the sheets are read now (from tick 62 on).
- **06:26, first run of the new code:** worst frame when they come 10.6 ms (was 29.2), hashes equal, the reading itself (39 sheets, ticks 60 to 172) never over 12.1 ms.
- **The route map** spent its time asking for 5776 cells one by one. Read by the row it takes 1.1 to 1.9 ms instead of 3.3 to 6.1, and is the same map, so it is not laid in parts.
- **06:42, three pairs on seed 2 and three on seed 7:** no long frame left at either arrival. 28 of 28 stills equal.
- **`--n45=on`:** he stays in his car on both seeds, so the reading was seen there and the arrival was not.
