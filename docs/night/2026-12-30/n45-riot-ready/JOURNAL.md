# n45 riot-ready: journal

- **Seen (chase seed 2, window, one run of the old code, 06:23):** ticks 1566 to 1572 and 1585 to 1592, 12 to 29 ms a frame where 7 to 8 is usual. The worst: 25 and 26 ms (riot), 29 ms (SWAT).
- **Why:** nothing is read on the drawing thread. `FightWarm` asks the loader's threads for all of a kind's kill sheets in the frame it first sees him stand, about twenty at once, some 200 MB unpacked a kind.
  While they unpack side by side, everything else in the frame (scripts, flush, draw) runs two to three times slower.
- **What will be different:** the sheets are read from wanted level 3 on, when such a crew becomes possible, and one after the other, never two at once. When he then comes, all is there.
- **How one tells:** no frame over 18 ms at those ticks, and none new where the sheets are read now (from tick 62 on).
