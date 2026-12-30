# n45 block-men: journal

**Where a roadblock's officers get their orders:** they are posted by `CityCordon.stood` (`project/features/police/city_cordon.gd`), called from
`CityRoadblock.step`, which `CityHeat._step` calls each tick. After that nobody at the block commands them: the city's sim moves them like any constable
(`sim_cops.gd` / `native/sim_core/src/people.cpp`; not mine), and `CitySimPolice._fill` lends the six nearest to the last-seen point to the chase.

Quest 1 mounts the same `CityHeat` with `quest_meter` set (`CityHeat.mount_quest`); the switch is read only where `quest_meter == null`.

- 19:26 start. The switch's row was missing from `launch_flags.json` (the brief says it exists); added it.
- 19:28 read, before any count: an officer is posted with no order at all (flags 0), so he should do what a free constable does: stroll along his
  pavement at 1.4 m/s. If the chase borrows him he runs at Rivet, and inside 7 m he stands still and fires every 0.8 to 2.4 s (`_engaged`).
- 19:40 the counting probe (`project/dev/block_men/`) stands in the queue of the load gate; the first try had a type error of mine.
- 19:45 **the first count, ten chases (seeds 1 to 10), before any change:** 14 passages, 31 officers. All 31 have Rivet in sight, 13 never face, aim or
  fire. They do not stand (the still misled): they stroll away along the pavement with their backs to him, one within 0.6 m of his car; one is run over
  walking on. The guess holds, the cause is the missing order.
- **The worst thing:** a roadblock with nobody at it. **What will be different:** while Rivet drives, the officers wait in the two cruisers; 1.5 s before he
  arrives one gets out of each on the far side, holds his pistol at him, fires, leaps out of his car's way and runs after him. One can tell by the count:
  officers who neither face, aim nor fire go to none, and nobody is run over on a straight line without having leapt.
- Rejected on paper: giving the officers on the pavement the engaged order from the start. The sim sends an engaged officer to the last-seen point at a run,
  so he leaves the block at once, and on the road, in front of the car. Holding him with orders every tick makes him tremble by 6 cm a tick.
- 19:48 first form (in the cruisers, out on the far side, aim, fire): nobody idle any more on seeds 1 to 10. Five officers still run over.
- 20:01 the leap covers every officer near his car, and keeps its side: two men had jittered between left and right until the car had them.
- 20:04 on film they stayed at the block when he left (the heat's sight ends at 10 m): they get strides after him by order.
- 20:14 split into `BlockMen` and `BlockSteps`; seed 10 has the same hash before and after the split.
- 20:20 the tally left out the health of a car wrecked at a block; mended, the seven seeds played again, same hashes. From here only proof.
