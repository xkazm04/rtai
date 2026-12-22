# n43 run: journal

## Design note (00:45)

**What I saw.** `gauntlet --seed=3 --bot=expert --waves=10` headless, and a 14 s windowed take from wave 1's
last kills through the cards into wave 2 (seed 3, `--pick-view`). Ten waves: 13, 14, 12, 13, 4, 12, 13, 13, 12
and 6 bodies, 14 to 56 s each. Every one is the same sentence: walk east, the seam shuts, kill everyone, a hand
of three cards, walk east. Nothing the player does between waves changes what comes next.

**Worst three things a player notices**
1. No decision about the road. The next block, its police and its pay are drawn for you and never announced.
2. One goal. "Kill all of them" ends every wave, so the last ten seconds are always hunting the last man round a taxi.
3. The hand is luck. 3 of 32 cards; you cannot play towards a weapon run or a ghost run.

**The plan.** The run becomes acts of five waves drawn as a small map (three lanes, boss at the end) that you
can see ahead on. After a cleared wave and its card you pick the next block from the two or three your lane
reaches. Each block says what it is: place, who is there, what is asked, what it pays, how risky.
Goals: clear it; beat the clock; cut the call (a caller at the back brings more until he falls); hold the
block for a time; silence the guns. When a goal is met before everybody is dead, the rest break and run off
the street, so a goal visibly ends the fight. Pay steers the next hand (weapons, ghosts, chassis, a second card)
or is scrap.

**Two rival approaches to the choice**
- A, the map screen: modal like the card hand, the next block is laid after the choice.
- B, walk it: signs over the lanes of the far seam, you choose by the lane you cross in. No modal, no extra input.

**Prediction.** By morning two policies on one seed (safest lane, loudest lane) give runs that differ in at
least 6 of 10 blocks, in rosters and in the hand they end with; waves that end by goal end at least 20 % sooner
after the goal than a clear of the same roster; the bot finishes every goal on 8 seeds. How to tell: the run
result's `route` rows, per wave seconds and kills, stills of the map screen.

## Cycle 1 (00:50 to 01:45): the map, the goals, the pay

**Built.** `features/gauntlet/route/`: table, map, column, roster, goal, orders (posts, runners), live wave,
waves, street, purse. The composer lends its budget, prices and unlocks; the draw takes one asked reward.
Merged `n43-hunt` (dfadd2812); the road is a `ChoiceTape` decision like a card, and a run with a map replays.

**Bots, seeds 1 to 6, average and expert, first version.** All five goals finish without a script error. What
the numbers said, and what changed:

| seen | cause | change |
|---|---|---|
| hold ended before its time in 19 of 20 (nobody left) | a fixed roster | the block fills up while its clock runs, 25 s |
| caller fell 1.9 to 6 s into the wave | he stood in the line of fire when Rivet walked in | he walks in with the second group and two guards: 24 s |
| a second card almost every wave (19 picks in 10 waves, main 11) | the purse paid for every wave | scrap comes from the road alone |
| the clock was beaten 19 of 22 times at 30 s | too long | 22 s |
| most blocks were "clear" | goals drawn by pairs with crowds | goal first, then a crowd that fits |

**A bug in the tape** (hunt's file, shared edit): a bot's card opens the road and the road is taken inside the
card's handler, so the tape noted road before card and playback refused it. The entry is noted first now.
