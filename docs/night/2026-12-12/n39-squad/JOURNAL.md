# n39 squad: JOURNAL

Lane: group tactics for the existing street enemies and the police. Flag `--squad-tactics=on`
(also on under `--n39=on`; an explicit `=off` wins). Worktree `gtai-wt/n38-krump`, branch `n39-squad`.

## Design note (22:30)

What the base does (gauntlet, bot `average`, seeds 39 / 7 / 2026, five waves, gauge
`project/dev/n39_squad/squad_gauge.tscn`, film `build/n39/takes/base_s39`):

- The wave comes down one end of a 12.5 m wide street as ONE clump: eight cops inside one 45 degree
  sector, three metres across. In the film Rivet faces a queue; nobody is ever beside or behind him.
  Gauge: with three or more foes near, they stand on both sides of him 5-10 % of the time
  (`surround_share`), 2.6-2.9 of 8 sectors covered.
- A third of the wave's rounds are fired THROUGH A MATE'S BACK (17-36 % `rounds_through_mate_share`;
  the shooter has a mate in its line 18-27 % of its armed ticks). Rounds only hit Rivet, so it costs
  them nothing and reads as a firing squad shooting its own front row.
- Nobody answers a parry: after a deflect 19-40 % of the foes that saw it change anything within
  half a second, the same as with no event at all (control 41 %). A dash gets a small lift (42-65 %).
- Standing idle in sight is NOT the street's problem: 9-11 % of foe-ticks (1 s streaks 2-5 %); n31-n34
  already worked on waiting. Sight is almost never lost in the open street (no `los_break` in 15 waves),
  so "freeze when sight is lost" belongs to the city guards and the police, not to the gauntlet.

Approaches weighed. (a) A full attack-token rewrite: rejected, the token scheme exists (EnemySquad) and
n34 decided 90 % of the gunmen may fire. (b) Formation shapes per wave composition (line, wedge):
looks scripted, breaks when Rivet moves. (c) Slots: one bearing round Rivet per member, spread over the
bearings the street leaves open, order-preserving so nobody crosses a mate. Chosen: it is the one
mechanism that fixes the queue AND most blocked lanes (two members never share a bearing), it is cheap
(16 clear_line probes per 12 ticks) and deterministic (no rng). Signature kinds (wall, pair, peek, plant,
shift) keep their own moves: they are 36 % of foe-ticks and were tuned on other nights.

Order: 1 slots + runners (the surround), 2 lanes (no round through a mate), 3 the answer to a parry,
4 hurt / outnumbered regroup, 5 police as a unit along the heat ladder.

## Baseline (gauge, base, five waves)

| seed | idle | idle 1 s streak | arcs of 8 | surround | lane blocked | rounds through mate | parry answered | control |
|---|---|---|---|---|---|---|---|---|
| 39 | 0.098 | 0.021 | 2.80 | 0.098 | 0.271 | 0.356 | 0.321 | 0.414 |
| 7 | 0.107 | 0.046 | 2.88 | 0.076 | 0.176 | 0.233 | 0.398 | 0.432 |
| 2026 | 0.086 | 0.024 | 2.61 | 0.053 | 0.216 | 0.171 | 0.194 | 0.413 |

Pooled over seeds 39 / 2026 / 11 (the iteration set; the table above is per seed):

| run | idle | idle 1 s streak | arcs of 8 | surround | lane blocked | rounds through mate | rounds | parry answered | dash | control |
|---|---|---|---|---|---|---|---|---|---|---|
| base | 0.089 | 0.024 | 2.65 | 0.077 | 0.247 | 0.266 | 586 | 0.25 | 0.54 | 0.41 |

## Cycle 1 (22:05-22:40): slots, runners, lanes

Cause verified in code: every strafing member orbits Rivet with `EnemyBrain.strafe` on its own
`strafe_sign` (id parity), nothing spreads them, and `ArenaSquad._ranged` never looks at who stands on
the line. The `flank` branch of `SquadMind._plan` never ran in 15 base waves (motion histogram: 0 flank
ticks): the kinds with `flanks` all have a signature that returns first.

Built (all behind `--squad-tactics`, new files `squad_tactics.gd`, `squad_slots.gd`, `squad_lanes.gd`):
- SquadSlots: every member that sees Rivet inside 13 m gets a bearing; 16 probes 3 m round him say which
  bearings are open (in the street, clear line); the members, in their order round him, take evenly spread
  open bearings at the rotation with the least walking. `SquadMind.velocity` strafes to the slot instead of
  orbiting, then weaves 0.3 rad about it. The thug's token-less circle (FoeSigCharge) waits at its slot too.
- Runners: a gunman more than 0.6 rad from its slot becomes a runner (a third of the wave at most, the
  farthest first, it stays one until 0.3 rad): `SquadMind._plan` sends it on FLANK motion to a waypoint
  0.8 rad round the arc, so the existing route map, TRAVEL gait and gun-low run carry it past Rivet.
- SquadLanes: a strafing gunman with a mate's body on its line holds the round and sidesteps away from
  the mate. First version held every kind: the planted / peeking signature kinds cannot step aside, they
  stood silent behind a mate (idle 0.089 -> 0.123, rounds 586 -> 542). Narrowed to members that strafe.

What the film shows (`build/n39/takes/*/sheet.png`, seed 39, wave 3, same ticks): base, the eight cops
stay north-east of Rivet for the whole wave; on, one cop is west of him 4.5 s in and from 8 s there are
cops west, south and east. The runners are easy to read (gun low, running the kerb) and shootable.

| run (seeds 39/2026/11) | idle | idle 1 s streak | arcs of 8 | surround | lane blocked | rounds through mate | rounds |
|---|---|---|---|---|---|---|---|
| base | 0.089 | 0.024 | 2.65 | 0.077 | 0.247 | 0.266 | 586 |
| c1 slots + runners + lanes (all kinds held) | 0.123 | 0.034 | 3.06 | 0.187 | 0.198 | 0.052 | 542 |
| c1b lanes hold strafers only (kept) | 0.094 | 0.019 | 3.22 | 0.253 | 0.195 | 0.099 | 574 |

Honest: surround is still only a quarter of the group time. The signature kinds (36 % of foe-ticks)
ignore slots, and a five-wave run spends most of its seconds with the wave still arriving.
Tests: `tests/unit/test_squad_tactics.gd` (14). Flag off: the squad has no tactics object.

## Cycle 2 (22:40-23:05): the answer to a parry

Worst thing after c1: nobody answers a parry. Gauge (new counter, base, seeds 39/2026/11): 78 deflects,
and in the 0.8 s after them the members inside the still-raised guard's arc fired 50 more rounds into
it. Cause in code: nothing in the squad reads `PlayerGuard`; `_ranged` fires whenever it has a token and
a sight line.

Built `squad_parry.gd` (SquadParry): the tick `guard.deflects` or `guard.melee_blocks` rises, a hold of
48 ticks opens for as long as the guard stays up. Members inside the guard's arc (120 degrees + a pad) are
wary: gunmen hold fire (`SquadTactics.may_fire`) and walk round Rivet out of the arc, toward their slot
when they have one, else by the nearer edge; a baton starts no new swing (`FoeAttacks.swing`) and the
charging thug circles out (`FoeSigCharge`). Members outside the arc carry on, so the shield has to turn or
drop. The hold ends by itself: holding the guard up forever does not silence the front for good.

| run (seeds 39/2026/11) | deflects | rounds into the guard within 0.8 s | parry answered (share of watchers that change) | control | Rivet hp lost | rounds per 100 armed ticks |
|---|---|---|---|---|---|---|
| base | 78 | 50 | 0.25 | 0.41 | 329 | 1.45 |
| c2 | 68 | 2 | 0.38 | 0.41 | 299 | 1.15 |

Honest: the wave's fire rate is down a fifth against base (runners carry the gun low, wary members hold),
Rivet's hp loss about the same (-9 %, inside the seed noise). Not filmed on its own: the bot's deflects are
scattered through the run; the final side-by-side has them. Three seeds are noisy (surround moved 0.25 ->
0.13 between two runs of the same slots code); the final table uses eight.
Tests: `tests/unit/test_squad_parry.gd` (4).

## Cycle 3 (23:05-23:35): the city police as a unit

Measured the base first (`tools/police/police_run.mjs`, heat 3 forced, Rivet on the probe's scripted
route for 90 s, four seeds; `--backend=ref` because this slot's native DLL is older than the probe: the
native run dies on `flow_stats()[FS_BODY_STOPS]`). Base: a cop sees Rivet 7-10 % of the chase, a police
car is within 15 m 7 % of it, the one roadblock stands in 4 of 4 car runs but only 3 of 4 foot runs and
then 12 s in. My own probe (`project/dev/n39_squad/cordon_probe.tscn`: the same episode stepped tick by
tick) adds what the brief asked about, does the block cut the road he is on:

| run (3 seeds x 90 s) | mode | roadblocks set | roadblocks Rivet ran into | cars sent | seen % | police car within 15 m % | rounds fired |
|---|---|---|---|---|---|---|---|
| base | car (2 runs, one crashed at exit) | 2 | 2 | 6 | 5.7 | 6.0 | 16 |
| base | foot | 2 | 0 | 9 | 9.0 | 7.4 | 35 |
| cordon | car | 12 | 12 | 9 | 12.8 | 20.2 | 64 |
| cordon | foot | 12 | 8 | 9 | 13.0 | 15.5 | 44 |

Causes, verified in `city_roadblock.gd` / `city_dispatch.gd`:
- ONE block an episode (`placed > 0` returns for good): after the first turn the roadblock is scenery.
- The junction is looked for along a line through Rivet himself. On foot he is on the sidewalk, off the
  8 m road tiles, so the line never crosses a junction tile: no block, or a late one somewhere else.
- The dispatcher spawns its cars at ANY bearing round the last-seen point; nothing ties them to where he
  runs, and nothing ties the three systems (patrol, dispatch, roadblock) to each other.

Built `features/police/city_cordon.gd` (CityCordon, behind `--squad-tactics`), hook lines in roadblock,
dispatch and heat:
- the block follows the chase: a block more than 40 m off that is behind him or off his road is given
  up and the next is set ahead of where he runs now (at most 4 an episode, 8 s apart at the least);
- it is found from the road beside him (scan 12 m either side), so a man on the sidewalk gets one;
- it is manned: a foot cop on each sidewalk beside the cruisers, so walking round the cars means
  walking past the unit (the patrol's own count covers them: no extra cops in the bubble);
- the dispatcher's cars close both ends: the first comes in ahead of the heading a cop last saw him on,
  the next behind, and so on (0.5 rad either side). Unseen, the unit works from what it saw.

Honest: nothing here was filmed (the heat clip scene needs the native renderer and this slot's DLL is
stale); the numbers and the unit tests (`test_city_cordon.gd`, 10) carry it. Four blocks in 90 s at heat
3 may be too many in play: a call for the owner. The foot cops themselves are the native sim's and still
walk at the last-seen point one by one; I cannot change `native/`.

## Cycle 4 (23:35-): slots that hold still

The slot match was recomputed from scratch every 12 ticks. Two faults found by a failing test, not by
the gauge: the members were sorted by raw angle, so a clump straddling the 0 / 2 pi seam was split and a
half-metre step of Rivet's handed a member another slot; and nothing preferred the slot a member already
had, so a runner half-way round could be turned back when a mate fell. Now the order starts after the
widest gap between members and a changed slot costs as much as walking it (`KEEP_GAIN`).
Film (`gtai-masters/n39/squad/02_before_after_wave3_s39.mp4`, seed 39, the same 19 s of wave 3, base |
on): on, a cop is west of Rivet 3 s into the wave, and from 7 s there are cops west, north, east and
south-east with crossing aim lines; base, the wave stays north-east of him (the one man west is the SWAT
pair's flanker). Stills `04_pair_wave3_7s.png`, `05_pair_wave3_9s.png`.

## Cycle 5 (23:45-00:00): a broken member falls back behind its mates. REVERTED

Base: a member whose morale breaks (`EnemyBrain.break_morale`, PANIC) runs 4 m straight away from Rivet
every plan, each on its own line; the patrol cops (morale 0.5) all break in the same second. Tried
`SquadRegroup`: under the flag it ran to 2 m behind the middle of the unbroken mates standing deeper than
it, and as before when nobody was behind it. Measured over eight seeds (gauge: a panicking member's
distance to its nearest mate that still fights): base 5.08 m, with regroup 4.96 m. Nothing: by the time the
cops break, the mates that have not broken are in FRONT of them (thugs, riot wall), so the rule almost
never finds anyone to fall back behind. Not visible, not better: the file, its three tests and the line in
`SquadMind.velocity` are gone again, and the gauge's counter with them (the numbers are here). What would work is a wave-level rally
point (everyone who breaks runs to one spot up the street and comes again together); not built.

## Eight seeds, five waves each (39 2026 11 7 404 77 1234 555), base against cycles 1-4 (+ the reverted regroup)

| run | idle | idle 1 s streak | arcs of 8 | surround | lane blocked | rounds through mate | rounds | rounds per 100 armed ticks | deflects | rounds into the guard after | Rivet hp lost |
|---|---|---|---|---|---|---|---|---|---|---|---|
| base | 0.095 | 0.031 | 2.72 | 0.087 | 0.246 | 0.266 | 1641 | 1.48 | 193 | 120 | 1040 |
| cycles 1-4 (+ regroup) | 0.096 | 0.027 | 3.05 | 0.147 | 0.222 | 0.115 | 1258 | 1.23 | 136 | 3 | 906 |

Read honestly: the surround is 1.7 times the base and still only 15 % of the time three or more foes are
near; the wave fires 17 % fewer rounds per armed tick and the bot loses 13 % less hp, so with the flag on
the street is a little EASIER on hp while it is harder to keep everyone in front. The generic "answered"
share after a parry is 0.33 against 0.40 with no event: only the members in the arc change, and a sidestep
is not a turn of 69 degrees, so that column does not see it; the rounds-into-the-guard column does.

## Cycle 6 (00:00-00:15): only members that go to a slot take one

Cause of the thin ring (motion histogram, eight seeds): 36 % of the in-sight foe-ticks belong to
signature kinds that never look at their slot (the riot wall, the SWAT pair, the planted gunner, the
shield screen, turrets), yet each of them was handed a bearing, so the ring had holes exactly where it
was meant to close. Now `SquadSlots.steerable` gives slots only to members that go there: the strafers,
the thug's waiting circle and the contractor, whose 40 degree shift between bursts (`FoeSigShift`) now
goes the way round that leads to its slot instead of by id parity. The others keep their own ground.

| run (8 seeds x 5 waves) | idle | idle 1 s streak | arcs of 8 | surround | lane blocked | rounds through mate | rounds per 100 armed ticks | deflects | rounds into the guard after | parry answered / control | Rivet hp lost |
|---|---|---|---|---|---|---|---|---|---|---|---|
| base | 0.095 | 0.031 | 2.72 | 0.087 | 0.246 | 0.266 | 1.48 | 193 | 120 | 0.29 / 0.40 | 1040 |
| final (cycles 1-4, 6) | 0.090 | 0.020 | 3.09 | 0.171 | 0.210 | 0.106 | 1.22 | 155 | 8 | 0.37 / 0.36 | 869 |

Quest 1 with the flag on: `tests/integration/test_quest1_squad_tactics.gd` plays collect-call with the bot
from the dumpster to "paid", every quest check holds (19308 ticks).

## Cycle 7 (00:15-00:40): three tries that did not land

- A scripted take of the parry answer (`guard_pilot`: Rivet walks to 9 m, stands, holds his guard). The
  guard drains in seconds standing still, and a target that does not move is orbited by the BASE wave
  already: foes on both sides 0.84 of the time in base against 0.59 with the slots (only the members that
  take a slot spread, evenly; the old id-parity orbit smears everyone round a still target). The take
  showed nothing of the parry and one real weakness of the slots. Scene removed, weakness in the report.
- Slots that avoid the bearings the own-ground kinds stand on (`free_bearings`): eight seeds, surround
  0.171 -> 0.166, arcs 3.09 -> 3.05. Nothing. Reverted.
- A wider slot range (13 m -> 18 m, to fan the wave out while it still arrives): surround 0.171 -> 0.130,
  Rivet hp lost 869 -> 1027. Worse on the ring: far members get slots they cannot reach before the
  fight is over, and the runners' third is spent on them. Reverted.

The final code is commit `76c5df140`. The final take (`build/n39/takes/final_on_s39`, filmed through
`--n39=on`) and the base take are side by side in `gtai-masters/n39/squad/02_before_after_wave3_s39.mp4`;
stills at 5 s and 7 s of wave 3 beside it.

## Cycle 8 (00:40-01:10): the late waves, kind by kind

A 14-wave run (bot `expert`, seed 5, `--rivet-floor=30`) through `--n39=on`: no script error, and a new
fact. From wave 6 on the wave is mostly signature kinds: of the in-sight foe-ticks 14 % strafe, the rest
are `sig` and the mounted kinds. The gauge got a per-kind table (`gauge_kinds.gd`):

| kind (14 waves, seed 5) | rounds through a mate, base | on | idle in sight, base | on |
|---|---|---|---|---|
| contractor (shift) | 0.84 | 0.43 | 0.11 | 0.16 |
| patrol cop | 0.55 | 0.47 | 0.07 | 0.09 |
| swat (pair) | 0.62 | 0.52 | 0.17 | 0.24 |
| robot gunner (plant) | 0.40 | 0.35 | 0.38 | 0.36 |

Two causes found there. (1) The shield robot's signature is to stand in FRONT of the guns: the lane rule
called it a blocker, so everyone behind a screen held fire and walked out from behind their own shield.
`SquadLanes.blocker` now skips it (and the gauge with it: firing past the screen is the design). (2) The
contractor sets `strafing` but stands still between bursts: with its line blocked it held the round and
stood (idle 0.11 -> 0.16), because its shift only starts after a burst. Now a contractor with no line (a
mate on it, or a fresh parry) shifts at once, toward its slot. Same seed after: contractor idle 0.112,
patrol cop idle 0.053 and through 0.35.

Still true after it: the SWAT pair and the planted gunner fire through mates about half the time and are
not held, because they have no way to step aside that I could give them in a hook line.

## Final table (01:01): eight seeds x five waves, base against the final code

| what | base | final |
|---|---|---|
| idle in clear sight | 0.095 | 0.073 |
| idle a full second or longer | 0.031 | 0.010 |
| sectors of 8 covered | 2.72 | 3.09 |
| foes on both sides of Rivet | 0.087 | 0.172 |
| armed ticks with a mate on the line | 0.246 | 0.207 |
| rounds through a mate | 0.266 | 0.088 |
| rounds into the guard within 0.8 s of a deflect | 120 / 193 deflects | 5 / 142 |
| visible change within 0.5 s of a parry / with no event | 0.29 / 0.40 | 0.37 / 0.33 |
| ... of a dash | 0.51 | 0.55 |
| ... of Rivet opening fire | 0.42 | 0.51 |
| rounds per 100 armed ticks | 1.48 | 1.19 |
| Rivet hp lost (40 waves) | 1040 | 827 |

The gauge twice on seed 39 gives the same file (checked after its last edit): the layer draws no rng.
City police, final code (8 s between blocks), 3 seeds x 90 s: car 12 blocks set, 11 met, a cop sees him
12.7 % (base 5.7), a police car within 15 m 15.6 % (6.0); foot 10 set, 7 met (base 2, 0), seen 10.9 %
(9.0), car near 15.8 % (7.4).

The 14-wave run again with the final code and gauge (the shield robot is cover, not a mate), seed 5,
rounds through a mate base -> on: patrol cop 0.21 -> 0.06, contractor 0.25 -> 0.12, SWAT pair 0.24 -> 0.22,
turret 0.14 -> 0.21, planted gunner 0.35 -> 0.51, all kinds 0.22 -> 0.19; foes on both sides 0.15 -> 0.11.
So most of the cycle 8 table above was rounds fired past the screen, which is the design; the held kinds
improved, the kinds that are not held did not, and the late waves have no ring to speak of.

## Close (01:05-01:30)

`run_unit.mjs --changed` on the final code: 2279 passed, 2 failed (the known `test_city_police_run` pair,
stale native DLL). `run_scenarios.mjs --changed`, flag off: 56 selected, 56 passed, no digest moved. Lint:
all 22 checks in the hook of the last code commit. REPORT.md beside this file.
