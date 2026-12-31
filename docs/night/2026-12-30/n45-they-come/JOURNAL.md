# n45 they-come: journal

**What I saw** (00:03, chases read twice a second, normal launch): in seed 5 he gets out at 21 s, wanted 3. The one car that hunts him stands 55 m off with its handbrake on until the end, 31 s later. A second police car passes him at 8 m with 17 m/s and stops 42 m further on. The first officer is near after 13.5 s, and he came on foot.
**The worst of it:** a police car that sees him, or knows where he is, does nothing. It cannot be answered and it cannot be understood.
**What will be different:** the car drives on by the road, brakes about 10 m short of him, and the officers get out there. One that passes and sees him stops.
**How to tell:** hunting cars that stand more than 40 m off; seconds until an officer is within 15 m; police cars that drive past.

## First count (seeds 1 to 30, normal launch, the 40 s after)
off        wanted all n 30 | near15 med 2.8 never 8 >10s 12 | fight med 7.6 never 9 | idle mean 2.8 >5s 5 | cars far-standing 5 139s | passers 10 | hp 66 down 17 heatoff 8 | pairs 3 55.0s wall 93.8 crew 77 sent 0
off        wanted 1 n 9 | near15 med 40 never 8 >10s 9 | fight med 40 never 8 | idle mean 9.1 >5s 5 | cars far-standing 0 0s | passers 1 | hp 5 down 0 heatoff 8 | pairs 0 0.0s wall 0.0 crew 0 sent 0
off        wanted 2 n 8 | near15 med 2 never 0 >10s 1 | fight med 5.4 never 0 | idle mean 0.1 >5s 0 | cars far-standing 1 40s | passers 6 | hp 92 down 5 heatoff 0 | pairs 0 0.0s wall 40.0 crew 20 sent 0
off        wanted 3 n 13 | near15 med 0.4 never 0 >10s 2 | fight med 2.7 never 1 | idle mean 0.0 >5s 0 | cars far-standing 4 99s | passers 3 | hp 92 down 12 heatoff 0 | pairs 3 55.0s wall 53.8 crew 57 sent 0

## What went wrong on the way
- The first form took in every passing police car while the pack had room: 119 officers got out in thirty chases, 77 before. Now one stops only while no crew is with him.
- A car that already stood 24 m off in plain sight set out again, hit something, and its officers came five seconds later than before. A car that slow and that near stays, as today.
- The crew's one second of standing began again when he left his car. It goes on counting now.
- Two cars that came in a line stopped in each other (seed 38, all switches on). A rule that the second brakes for the first cured it (`eed5b229a`), but it was not counted on all seeds in time and went back.

## Whose the passing car is
Chase seed 5, wanted 2: a police car of the city's own street traffic, not one of the hunters. It passes him at 8 m (centre to centre) with 17 m/s. The hunting car stands 67 m off, wedged: with the switch on it pushes at 0.1 m/s and gets nowhere, because only `--cruiser-loose-n45` lets a car back out. So in a normal launch it is the passing car that comes, not the hunter.
