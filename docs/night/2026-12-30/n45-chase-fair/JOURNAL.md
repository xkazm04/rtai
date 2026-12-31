# n45 chase-fair: journal

**What I read** (02:05, `VehiclePursuitRing`, `VehiclePursuitHalt`, the report of chase-bites): a car stops across his nose, one behind his tail, he has 2.7 s. The bots of the count do not know what an aiming officer means, so "two of fourteen got out" says nothing about whether one could.
**What will be different:** a bot that acts within the first second tells how often there is a way out and what shuts it; the places the cars take leave one.
**How to tell:** of the arrests on the seeds of the report and ten new ones, about half can be escaped by who acts at once, none by who sits still.

## First: two small things of they-come
**(a) The road search.** One call, headless, `--n45=on`, seeds 1 and 2, 156 calls, least of three runs each: median 1.4 ms, worst 4.1 ms. Spread over ticks (80 lane cells a tick, one car's search at a time, the old way driven until the new one is there): the dearest tick has median 0.5 ms, worst 0.75 ms. Not one of the 156 ways differs. A search that looks at 450 cells is over in 6 ticks.

**(b) Two cars in a line stop in a line** (`eed5b229a`, brought in). Seeds 16 to 40, `--n45=on`: police cars in each other 0 without it and 0 with it, 98 officers out in both, median 1.6 s in both. Only seed 32 plays differently at all: the case (seed 38 in the report of they-come) does not come up any more since the merges after it. It stays, by the brief's rule; the unit test is what shows it works.
