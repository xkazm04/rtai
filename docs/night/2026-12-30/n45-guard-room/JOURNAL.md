# n45 guard-room: journal

**What I saw.** King's court, seed 7, a close fighter, the camera of play: two guards stand on one spot with four arms between them,
and stay so for seconds. Over 40 fights two guards' drawn bodies shared more than a quarter 12 % of the time, and a guard with his arm
up was covered by a mate 21 to 27 % of the time. **The worst of it:** they all walk the one straight line at Rivet, so they arrive as a
file and lunge to the same place; `separate` only parts the 1.0 m hit circles, while a guard is drawn 1.2 m wide and 1.8 m tall.

**What will be different.** Each has a side of Rivet and a lane on the way. One can tell by the share of ticks two drawn bodies
overlap, and by a reader who points at the raised arm.

**Two ways, same seeds 1 to 40, two bots:**
- *push only* (the drawn bodies push each other off, everybody still walks at Rivet): overlap -52 %, swings -10 %. Lost: a push finds
  its balance inside the heap.
- *sides and lanes*: overlap -68 %, swings -8 % in its first version. Kept.

**What fooled me.**
- The first version looked done on the seeds I chose it on (-68 %) and gave -51 % on unseen ones. The next one gave -72 % / -7 %, and
  -64 % / -16 % on unseen ones. So: all counting on 120 seeds, and one last look at 40 more.
- My measure of "hidden behind King" compared middles instead of feet and said 0 %. It is 6 %, 13 % for a raised arm.
- The lost swings were real: who steps aside is slower towards Rivet, and in a chase that costs the swing. A step aside now comes on
  top of his pace, and who trails on free ground walks a tenth faster. Hurrying up to a mate's back brought the heap back (-29 %).
- A guard with his arm up does not move: his aim is fixed from the first tick (owner's d8). Only while `BossBeat` holds him is it free.
- The blind reader (20 stills) named the striker in 1 of 10 off and 4 of 10 on. It read "arms spread wide" as the threat: a guard who
  has already struck, or a beaten one. Room does not fix a quiet tell. The nearest-guard score first said 3 of 10 off: two of those
  were 180 px from any guard still fighting, so they count as misses.
