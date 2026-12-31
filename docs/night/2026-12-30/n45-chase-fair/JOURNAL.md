# n45 chase-fair: journal

**What I read** (02:05, `VehiclePursuitRing`, `VehiclePursuitHalt`, the report of chase-bites): a car stops across his nose, one behind his tail, he has 2.7 s. The bots of the count do not know what an aiming officer means, so "two of fourteen got out" says nothing about whether one could.
**What will be different:** a bot that acts within the first second tells how often there is a way out and what shuts it; the places the cars take leave one.
**How to tell:** of the arrests on the seeds of the report and ten new ones, about half can be escaped by who acts at once, none by who sits still.

## First: two small things of they-come
**(a) The road search.** One call, headless, `--n45=on`, seeds 1 and 2, 156 calls, least of three runs each: median 1.4 ms, worst 4.1 ms. Spread over ticks (80 lane cells a tick, one car's search at a time, the old way driven until the new one is there): the dearest tick has median 0.5 ms, worst 0.75 ms. Not one of the 156 ways differs. A search that looks at 450 cells is over in 6 ticks.

**(b) Two cars in a line stop in a line** (`eed5b229a`, brought in). Seeds 16 to 40, `--n45=on`: police cars in each other 0 without it and 0 with it, 98 officers out in both, median 1.6 s in both. Only seed 32 plays differently at all: the case (seed 38 in the report of they-come) does not come up any more since the merges after it. It stays, by the brief's rule; the unit test is what shows it works.
The first form of it hung on five ticks: once the first car stood, the second one's next way went round it into the other lane and stopped at its side, 4.2 m off (the unit test caught it). A hunting car that has stopped near him is now one to stop behind, not one to go round.

## The arrest one could have escaped (02:36)
**What I had expected:** no gap wide enough. **It does not hold.** 25 times officers aimed at his car (`--n45=on`, seeds 1 to 40 the good driver, 1 to 20 the average one), and 24 times there was a way out, almost always without changing gear. A driver who parks well and acts after 0.5 s (good) or 1 s (average) was away 20 times. The five others had a car with a few points of health left, and one touch finished it.
So the "two of fourteen" was the bots' not knowing. The gap is not to be widened: over half get out already.
**What is wrong instead:** the police cars drive into the taxi that stands at the place they want (62 s in 40 chases, any car that is none of theirs), and officers who stand before his bumper are run over.

## Found on the way
- **Shield officers who turn plain** when the fight on foot opens: an ordinary foot officer is look 7 in the street (`SimConst.ART_COP`), which is no look of an officer, so `RigVariant.look_for` picks patrol or riot **by his number**: half of all foot officers in the city carry a shield they do not have. In the fight he is a patrol officer (`RoamCops.archetype`) and drawn as one.

## Six forms of the places (02:50 to 03:05)
- **1 to 3: no place where a car stands.** They seemed to cost arrests; nearly all of the difference was one chase (seed 17), so the count went to thirty chases.
- **5: brake for slow traffic too.** Really cost arrests: 8 chases with a hold became 3 of 20. Taken back.
- **6: brake only for cars that stand, and go round them.** Kept. Other cars hit less, as many holds as before.

## What stops him when there is a way out
**His car's health.** At the moment he is stopped it has about a quarter left (median 26 of 100). There is a gap, he takes it, and a touch on the way ends the car. Damage and health were not mine to change.
**Late is late:** starting after 1.25 s instead of 0.5 s, one of five gets out (seed 30, on film). Sitting still, none of four.

## The hand-over to the fight on foot
Seed 18 plays differently now: he stays in the car at tick 1985, so there is no hand-over to look at there, before or after my change. The officers who vanish for a tenth of a second are therefore **not checked**.
