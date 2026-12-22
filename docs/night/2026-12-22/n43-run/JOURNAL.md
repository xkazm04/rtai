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

## Cycle 2 (01:45 to 02:20): two roads, one seed

`safe` against `loud`, seeds 1 to 8, average and expert, 10 waves: of 58 blocks both walked and could choose,
56 differ in place, crowd, goal or pay; 5 of 10 cards or fewer are shared. Depth reached stays where main is
(average 7.3 main, 6.9 safe, 7.1 loud; expert 8.6, 7.9, 7.3).

- Worst: a quiet road paid nothing worth having (10 scrap buys nothing), so safe bots met the boss at wave 5
  with stat cards only and 8 of 16 died there. Now 20, 30 and 45: a re-roll, a re-roll and a half, a card.
- Bots treated a caller as one more cop. They now see who the goal is about (`pull`) and stop chasing runners.
- The rout took up to 12 s because a snapper or a winch walks: everybody runs at 5.4 m/s or more now.

## Cycle 3 (02:20 to 03:20): goals that hold up, a rout that leaves

- Caller waves cost bots 8 hp where a clear costs 26: half a roster at a time and it ran out. A caller now brings
  group after group until he falls (the card says so), and is heard: the street's `squad_call` whoop at him.
- The goal slip was a 390 px plate over the whole fight. It calls out at the start and when the goal is met or
  missed (2 s), then shrinks to the sign and what is left.
- Half the routs ran to the 7 s give-up. Three causes, each found from the runner's log line: he re-chose his
  side every tick (turned back when Rivet passed), the end of his road was inside the picture, and with no path
  search left he followed the old route back into the fight. Now one exit, chosen once. 88 let go in 48 runs before
  (b5), 1 in 2 runs after; the full count is in cycle 4.
- Bots no longer chase runners.

Batch b5 (`safe`, `loud`, `random`, seeds 1 to 8, average and expert, 10 waves, 48 runs): every goal finished by
both profiles, no script error, no freeze. Scenarios `--changed`: 66 passed, no digest moved.

## 03:40: merged n43-hunters (director's request)

`features/combat/combat_arena.gd`: hunt's `settle.write_state` and hunters' `SquadMemory.write` both stay in
`write_state`, at the places those lanes' own tips have them. n43-conductor came with it. 67 unit tests over the road, the tape, the squad memory
and the conductor pass on the merged tree.

## Cycle 4 (03:20 to 04:00): past the first act map, all ten flags on

`random` road, seeds 21 and 22, average and expert, `--n43=on`, Rivet kept at 1 hp or more so the run goes on: all
four runs reach wave 22 with every goal cleared, no script error, no freeze. 6 runners
let go in 88 waves; b5, before the fix, had 88 in 379 waves (different seeds, so a rough comparison).
Run-end card: "Road: 2 of 4 goals met" and the loudest block won. Card words 22 to 24 px instead of 19 to 21.

Merged n43-hunt again (its replay line moved): `combat_arena.gd` keeps hunt's place for `settle` and hunters'
`SquadMemory` after the duel.

## Cycle 5 (04:05 to 04:35): what the film and the numbers showed

Film: caller wave, seed 3, loud, expert, tick 1640, 20 s.
- Worst: nobody could tell who the caller was. His pointer and his call arcs were drawn with 32 px a metre while
  the fight draws at 48, so they stood a third of the street away, off the picture. They go through the view's own
  transform now, and so does the arrow at the edge. A test holds the pointer over the man.
- "Scrap 20" ran out of the status panel: it moved to the health row, where there is room.
- On the cards one wide officer shrank alone: all of a card's figures share one scale now.
- With `--gauntlet-boss` the goal slip sat on the boss's bar: it stays away there.

Numbers: does the risk on a card tell the truth? Least squares over 423 blocks (b5, all, long; wave, bot and road
taken out), hp lost against a caller block: hold +16, guns +22, quick +23, clear +28. The table rated them 2, 2, 1, 0.
- 70 % of a caller's men are there at once instead of half: clear costs +12 now, not +28 (b6, 293 blocks, +-4).
- Ratings follow the measure at about 10 hp a point: caller 0, hold, clear and quick 1, guns 3; riot line and
  rifle team 0, machine crew and double shift 2.

## Cycle 6 (04:41 to 04:55): the director's notes on the screen and the caller

Cards and map: pay and risk stand on a paper label of their own (the hatching ran through the marks); the map's
numbers are solid keys like the cards'; a number on any card is who stands there on the way in, and the crowd line
adds "more coming" where a goal brings groups; "Short shift" and the rest became plain words ("Fewer police",
"Mostly SWAT rifles", "From both ends").
Caller, readable from his body: always a patrol officer; at his post he holds the first drawing of the strike sheet
(a fist with a black handle beside his face, where the others aim); he carries a pale radio pack with a whip antenna
and a pennant over every head. One hook in `characters/riot_attack_card.gd`: a strike clip with a wind-up over 60 s
is a held pose.
Reach: he stops 13 m from Rivet, not at the far end, and calls every 7 s, not 5.

| caller waves, bots | before (b6, n 79) | after (b7, first 38) |
|---|---|---|
| he falls after: median, 90 %, longest | 10.0, 19.4, 45.9 s | 10.9, 16.7, 26.8 s |
| groups he brings, bodies in the wave | 1.9, 16.7 | 1.2, 13.2 |

The risk on a card now rises with the cost: 13, 17, 24, 37, 49 hp for risk 0 to 4 (b7, 158 blocks; only 3 at risk 5).

## The rival approaches, side by side (05:08)

Same seed (3), same bot, films of the first choice. **A, the map screen, stays; B, walk through a sign, goes.**
- B has no pause and no extra key: the signs hang over the road and the lane you cross in is your choice.
- But three signs of 100 px pass in about a second, half the width of the picture; nothing shows what a way leads
  to, so there is no plan to make; and running to dodge the last man already chooses.
- A costs one more press per wave and gives the act in one look: who, what, pay, risk, and where it can lead.
B was a throwaway commit (3d83fbb48), nothing of it is in the tree.

Hunt's rounds 1 and 2 (03:55 and 04:42): 50 runs over mixed waves, roads included, nothing for this lane to fix;
every run with a road replays bit for bit.

## Cycle 7 (05:00 to 05:15, committed 07:15): a caller who really stops to call

First film of the kit (seed 3, wave 2): pack, antenna and pennant find him without the pointer, but he never held the
radio. A trace said why: his post was a fixed spot chosen as he came in, Rivet moved on, and the spot was behind
Rivet or in the next block, so he walked through the fight and never stood. He has a distance now, no spot: he stops
12 m from Rivet, his two guards at 10, and follows only when Rivet is 3.5 m farther. Tall cover as a hideout is gone
with the spot. 05:15 to 07:12 lost: the tool call hung, nothing ran.

## Closing (07:38 to 07:55)

Unit gate red for one reason: conductor's beat gauge does not parse beside hunt's `_arrange(args)`. Renamed the
gauge's helper (`c9bf1a44e`), guard green. Scenarios 67 of 67 in three runs, lint green, takes replaced, report written.

One batch on the final code (seeds 1 to 4, 16 runs, two pieces under 4 minutes): quiet mean wave 6.9, scrap 70, 5 of 8
end at the first boss; loud 8.5, 54, 0 of 8. Same end waves and scrap as b7 on those seeds. The roads pay in different things.
