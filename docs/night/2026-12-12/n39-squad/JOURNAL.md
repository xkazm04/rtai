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

# Round 2 (01:25 -> 09:00)

A fresh session on `d71fe9fec` (all ten lanes merged). Order from the director: the debt line and the
lanes meeting under `--n39=on`; the turtle case; the ring through the wave's ARRIVAL; the signature
kinds; decisions a player can see; cops spawned mid-fight.

## Cycle 9 (01:25-02:00): the debt line, the n39 kinds, the turtle, the entry

Debt. `arena_squad.gd` 211 -> 194: the member's dressing from its archetype row (18 lines of
`spawn_member`) moved unchanged into `squad_enroll.gd`. `_ranged` stays where it is (the gauntlet's
`StreetSquad` overrides it).

Under `--n39=on` the gauge ran clean (no script error, five waves, seed 39). Two things were wrong at the
seam with the foes lane: the pouncer, the winch and the lobber have no signature row, so `steerable` handed
each of them a slot they never walk to (a hole in the ring per new foe), and nothing in the squad read what
they do. Now `SquadSlots.steers` skips them and `SquadAllies` reads their brains once a tick: while a winch
hauls Rivet in (`WinchBrain.P_REEL`) every gun holds its fire (he cannot dodge on the cable; the punch is
the winch's and it is told), and while a lobber winds or its canister is in the air the strafers' ring
closes to 0.7 of its radius (he has to leave his spot: the ground he runs to is taken).

The turtle. Round 1's "0.84 against 0.59" came from one scripted take that is gone. The gauge now has a
pilot for it (`--turtle=cycle`: the bot stands behind its guard every other 10 s of a fight;
`--turtle=stand`: from the tick a wave is seen it stands 20 s, so the wave walks up to a Rivet who never
moved; `--rivet-floor=30`). Foes on both sides of him in the turtle ticks, 3 seeds x 4 waves:

| run | cycle | stand |
|---|---|---|
| base (`--n39=off`) | 0.079 | 0.056 |
| `--n39=on --squad-tactics=off` | 0.078 | 0.242 |
| `--n39=on`, slots as in round 1 | 0.303 | 0.260 |
| `--n39=on`, the ring turns (kept) | - | 0.374 |

So the base does not wrap a turtle in the street at all (0.06-0.08); under the umbrella the pouncers'
own circling lifts the squad-off number to 0.24, and round 1's slots only matched that. `SquadSpin`: after
0.8 s of Rivet standing the whole ring of slots turns round him at a cop's strafing pace (0.17 rad/s), so
nobody stays in front of the guard and the gap behind him is walked into; it stops the plan he moves.
The old orbit is still what a member without a slot does.

The entry. `SquadEntry` (one hook line in `GauntletWaves._fill`): one in three of a wave's slot-taking
gunmen, three at most, comes up the street BEHIND Rivet, 22 m back (out of view at 32 px a metre) along
the two kerbs; never in the first block, never a wave under four. They walk in like any far member and
fire from their own range with their own tell.

### The entry, measured (02:00-02:30): one revert inside it, one more idea

The gauge got a position trace (`--gauge-trace`) and two wider rings beside round 1's 9 m one: `wide`
(inside 14 m with a clear line: where the pistols stand off) and `screen` (inside 19 m: what is on the
player's screen at 33 px a metre). All under `--n39=on`, bot `average`, five waves:

| run | seeds | both sides, 9 m | 14 m | 19 m | Rivet hp lost |
|---|---|---|---|---|---|
| `--squad-tactics=off` | 4 | 0.085 | 0.061 | 0.093 | 546 |
| slots as in round 1 (no entry) | 4 | 0.173 | 0.144 | 0.147 | 539 |
| entry, first version | 4 | 0.116 | 0.113 | - | 562 |
| entry + a closing run, flankers slotted | 4 | 0.052 | 0.124 | 0.220 | 557 |
| entry + closing run, flankers take no slot while they run in | 8 | 0.147 | 0.195 | 0.246 | 1073 |
| the same + the wave walks in down both kerbs (kept) | 8 | 0.199 | 0.210 | 0.276 | 906 |

What the trace showed. The bot does not hold ground: it runs east INTO the wave at up to 6.75 m/s, and a
cop walks 3.2 m/s. So the three men behind him trailed at 15-25 m for the ten seconds the bot needed to
kill the front, and arrived as a second clump from the other end. Worse, once they were inside 13 m they
took the west slots, so nobody from the front went round him any more: the 9 m ring fell to a third
(0.173 -> 0.052). Two fixes: a flanker runs in (1.4 of its speed, gun low, the squad's FLANK run) until
it is 9 m behind him, and it takes no slot while it runs. That gives the 9 m ring back and adds men
behind him on screen (19 m: 0.147 -> 0.246).

The second idea came from the same trace: the front of the wave walks straight at Rivet from three
spawn points, so it arrives as a clump on the centre line and a Rivet who runs in has all of it in front
of him. `SquadApproach`: a gunman that takes a slot comes down the KERB on its side of the street (kerb
first, then along it) until it is inside the slots' range; the middle stays open for the riot wall and
the shield. A Rivet who runs in has cops on both sides when he arrives. Only in a street (a corridor 2.5
times as long as wide). Alone it measured worse on four seeds (0.113), with the entry better on eight
(0.199 against 0.147): kept together, and the honest reading is that the 9 m ring moved from 0.17 to 0.20
while what is on screen moved from 0.15 to 0.28.

Film (`build/n39/takes/e_on_s39`, wave 1, seed 39): at 6 s the front is six cops right of Rivet and the
three flankers are on screen left of him, one at 13 m and two at the screen's edge.

Tooling note: `tools/lib/snapshot.test.mjs` fails five tests whenever the governor env is loaded
(`GTAI_SNAPSHOT_KEEP_MIN=15` changes what a release removes); without that variable all eight pass. Lint
and commits from this lane run with it unset.

## Cycle 10 (02:30-): the kinds that keep their ground, the fallback, the search

Hooks for all of it are in (one script, then tests):
- `SquadKinds` + `SquadLanes.give_way`: every kind holds its round with a mate on the line. The planted
  gunner steps off the line with its own side step, the SWAT holder hands the lane to its partner
  (`FoeSigPairLeg.can_cover`), the turret and the rocket wait, and a strafer standing on the line of a
  gun that cannot step aside walks off it. The riot wall waits 5.5 m off Rivet while the squad has guns
  that are not on him yet (4 s at most), and comes on while they pin him or when none is left.
- `SquadRally`: half the wave down, once a wave: the gunmen that can break and stand inside 12 m go back
  to ONE line 13 m from Rivet (behind a prop when one is near, at the late arrivals when some are still
  walking in). A token holder backs off facing him and keeps firing, the others run with the gun low;
  they hold the line a second and come again together. It replaces the 1.5 s panic run for those cops
  (`broke` is set by the order). Two members sent running by a soul bring the same regroup.
- `SquadSight` / `GuardSearch`: the squad shares one last-seen spot; when nobody has had a line for 0.75 s
  the blind members walk to that spot, on along his heading and to both sides, a new spot every 2 s, and
  after 8 s they hear him and come as before. A station guard (quest 1's dock) does the same for itself
  and fires at nothing while it searches.

Checks at commit `ff232024e` (02:50): the full unit suite ran once by accident (`run_unit --changed` with
a boot autoload in the diff means FULL): 7064 passed, 1 failed (my own new wall test, fixed before the
commit), 2 skipped. `run_scenarios --changed=d71fe9fec`, flags off: 20 selected, 20 passed. Lint: 22 of 22.

Cycle 10 measured (eight seeds x five waves, `--n39=on`), before it (kerbs + entry) -> with it:

| what | kerbs + entry | + kinds, fallback, search |
|---|---|---|
| both sides, 9 m / 14 m / 19 m | 0.199 / 0.210 / 0.276 | 0.145 / 0.191 / 0.246 |
| rounds through a mate, all / SWAT pair / contractor | 0.068 / 0.141 / 0.007 | 0.043 / 0.042 / 0.030 |
| idle in sight, all / a second or longer | 0.093 / 0.022 | 0.082 / 0.011 |
| idle, SWAT pair / contractor / rocket trooper | 0.267 / 0.211 / 0.188 | 0.182 / 0.122 / 0.223 |
| Rivet hp lost | 906 | 1017 |

And what the layer did in those 40 waves: 65 flankers sent, 19 fallbacks, 9 searches, the guns held
203 ticks for a winch's haul, the ring closed 4760 ticks (9 % of the time) for a lobber, the riot wall
waited 9 ticks. Read: holding every kind's round did NOT make them stand this time (round 1's result
turned over: the SWAT pair fires through a mate a third as often and stands less, because a blocked
holder now hands the lane over). The wall's wait is a rule that almost never fires: by the time the rank
is 5.5 m from him the guns have had him in range for seconds. The ring paid for the fallback (0.199 ->
0.145): 19 times the survivors left it for one line.

The trace of a fallback (seed 39, tick 2279) showed a real fault: three cops stood 1-4 m EAST of Rivet,
four west, the line was set 13 m west, and the three were ordered to run past him; all three died on the
way. Now nobody is ordered whose way back comes within 3 m of Rivet: those fight on from their side.
Added with it: while the gunmen fall back the riot wall holds the street 6 m off him (its second squad
rule, and one that does fire), and `SquadCar` (a member in the lane a car Rivet drives will sweep in the
next 1.2 s runs out of it sideways; only on a stage with `--car-seat=on`, so unit tests only).

After the fallback fix, eight seeds again: both sides 0.152 / 0.193 / 0.254 (9 / 14 / 19 m), rounds
through a mate 0.049, 15 fallbacks in 39 waves, Rivet hp lost 960. The rocket trooper stood more when its
line was blocked (idle 0.19 -> 0.31): it now steps off the line like the others.

The late waves (one 14-wave run, bot `expert`, seed 5, `--rivet-floor=30`), where round 1 steered one
foe-tick in six and the ring went DOWN (0.15 -> 0.11):

| what | base | `--n39=on`, squad off | `--n39=on` |
|---|---|---|---|
| both sides, 9 / 14 / 19 m | 0.154 / 0.171 / 0.177 | 0.187 / 0.188 / 0.166 | 0.248 / 0.261 / 0.271 |
| rounds through a mate, all kinds | 0.216 | 0.307 | 0.101 |
| ... contractor / patrol cop / SWAT pair / planted gunner / turret | 0.25 / 0.21 / 0.24 / 0.35 / 0.14 | 0.31 / 0.32 / 0.41 / 0.40 / 0.25 | 0.00 / 0.02 / 0.07 / 0.00 / 0.21 |
| idle in sight: planted gunner / SWAT pair / rocket trooper / turret | 0.38 / 0.17 / 0.21 / 0.43 | 0.34 / 0.10 / 0.19 / 0.46 | 0.18 / 0.12 / 0.10 / 0.57 |
| rounds per 100 armed ticks | 1.90 | 2.09 | 1.45 |
| Rivet hp lost | 477 | 523 | 453 |

One seed: a pointer. The turret is the kind left behind: it cannot move, it holds only the start of a
sweep, and it stands more (0.46 -> 0.57). The wave fires 30 % fewer rounds with the layer on.

## Cycle 11 (03:15-03:45): films, and the city chase next to the vehicles lane's cruisers

Films (seed 39, wave 1, the same ticks, `--n39=off` | `--n39=on`): `r2_01_before_after_wave1_s39.mp4`.
Base: ten cops in one clump right of Rivet until the bot has killed them (11.7 s). On: at 3 s the front
is spread over the street's width at the north kerb and the east, at 6 s three cops stand 6-8 m WEST of
him and the front is on three bearings, at 9 s there are cops west, north, east and south-west; at 12 s
the survivors still hold both ends. The turtle (`r2_04_...`, the bot stands behind its guard for 20 s):
base, every cop east of him for the whole take; on, three men behind him from 5 s. Honest: the front does
not circle him. Most of those cops sit behind the block's two barricades (the squad's sticky cover,
n32), and a member in cover is not a member at a slot: the ring that turns is the three or four that
strafe.

The fallback on film (`r2_06_...`, 12-19 s of that wave): four cops left of Rivet turn and go at 13.5 s
and the bot runs after them; in a 2 s window it reads as cops backing out of the frame more than as an
order. No shout, no gesture: the body language is a gun lowered and a walk backwards. A call for the
owner whether it wants a tell of its own.

The city chase. `project/dev/n39_squad/chase_probe.tscn` is the vehicles lane's chase reel (heat 3, the
sedan on its autopilot round one block) with one log line a second. What it says, `--n39=on` against
`--n39=on --squad-tactics=off`: the two hunting cruisers trail 40-65 m behind the autopilot in BOTH arms,
to the second the same until 24 s, so the cordon does not hold them off (my first reading of the film was
wrong: in the squad-off arm the sedan wrecks itself on traffic at 30 s and the cruisers then arrive). The
cordon's own part is thin on this loop: one block at 4 s, given up a second later (he turned off that
road), the next at 33 s, because the junction search finds nothing ahead of a car that turns every few
seconds. The reel's hull numbers (the autopilot rams what stands in its way): squad off 51 hp lost,
cordon with round 1's pace (a block 8 s after the last, given up 40 m past) 100, with the pace below 65.
Decision: next to the hunting cruisers (`CarsN39.on()`) a block is given up 24 m past (the road behind
him is open before cars 40 m back reach it) and the next waits 14 s, not 8: two systems that each make a
chase must not add up to a wall. The film's last seconds (`r2_07_...`, `r2_08_...png`): two cruisers
across the west arm of the junction, the post on the corner, a third car coming up from the south, the
sedan taking the only open arm.

## Cycle 12 (03:45-04:20): the final table, marks over the head, two guards against the other modes

Final code, eight seeds x five waves (the full table is in REPORT.md): foes on both sides of Rivet
inside 9 / 14 / 19 m, base 0.087 / 0.074 / 0.106, `--n39=on` squad off 0.100 / 0.072 / 0.095, final
0.169 / 0.191 / 0.250; rounds through a mate 0.266 -> 0.046; idle 0.095 -> 0.069; rounds into the guard
after a deflect 120 of 193 -> 8 of 155; Rivet hp lost 1040 -> 955. The base arm reproduces round 1's base
to the digit (the flag-off tree is unchanged). The turtle, final: 0.475 inside 9 m (base 0.056).

`SquadMarksView` (drawn by `FoeOrdnanceView`): blue double chevrons over every cop ordered back, for
1.2 s, pointing the way back; a question hook over a member or a station guard that searches. Filmed
(`r2_06_...mp4`, `r2_09_...png`): four heads marked in the same tick; small, but it is what makes the
fallback an order instead of four cops leaving.

Two guards found by reading, not by a run: `GauntletWaves._fill` is also survival's (it extends it and
places its own ring of spawns), so `SquadEntry` now sends nobody when the wave has its own spawn points
or the pit is not a street; and the prologue's `PrologueSquad` is an `ArenaSquad`, so under `--n39=on`
the staged arrival would have been given slots and a fallback: one line in `prologue_squad.gd` keeps it
as staged (test in `test_prologue_game.gd`).

## Cycle 13 (04:20-05:00): the police numbers, the turret, three seeds of late waves

The police probe under `--n39=on` gave a runner LESS police than the squad flag alone (a cop sees him
6.1 % of the chase against 10.9): the pace I had just given the cordon next to the hunting cruisers
applied on foot too, where nothing hunts him but this unit. It now applies only while he drives (the
cordon measures his pace itself: more than 9 m/s in a straight line over half a second). On foot under
the umbrella again: 9 blocks set, 5 met, seen 9.4 %, a police car within 15 m 12.2 %; by car 12 set, 12
met, 13.4 %, 17.0 %.

The late waves on three seeds (5 7 11, 42 waves an arm; the table is in REPORT.md): foes on both sides
inside 9 m base 0.106, `--n39=on` squad off 0.182, on 0.224; rounds through a mate 0.213 / 0.266 / 0.063;
rounds into the guard after a deflect 276 of 270 deflects / 156 of 175 / 29 of 163. The turret was the
kind left behind (0.13 through a mate, standing 0.59 of its ticks): a sweep now skips the round that
would go through a mate (`SquadLanes.on_ray` along the barrel, not along the line to Rivet). Seed 5
alone: 0.21 -> 0.12 for the turret, 0.10 -> 0.05 for all kinds.

## Close (05:00)

On the last code commit `9bc9bb46b`: the unit selection (this lane's 19 test files, the tests of the
kinds it hooks, the prologue, the souls' dread, the new foes, quest 1 with the flag on) and
`run_scenarios --changed=main` (63 scenarios, flags off); results in REPORT.md. The full unit suite ran
once tonight (02:41: 7064 passed, the one failure this lane's own new test, fixed) and not again.
Stopped before 09:00: the session's context was nearly used up, and a report that does not get written
is worth less than the last cycle. What is left for the next hand is in REPORT.md under "Next".

# Round 3 (Opus, finish)

A fresh Claude Opus 5.5 session (13:03, 2026-12-13). The cut-off session had left only this journal's
cycle 13 and close uncommitted; no code was open. Its close checks, run now on the last code commit
`9bc9bb46b`: `run_unit --changed=bfb2ea150` (the turret commit's reach) 867 passed, 0 failed, 0 skipped;
`run_scenarios --changed=main` (flags off) 63 selected, 63 passed. (The scenario run overlapped the
first round-3 edits in the tree; those are behind the flag and the flag was off.)

The round-2 list against the journal: 1 (debt, the n39 foes, the souls' fear, the cruisers) done;
2 (the turtle) done, 0.475 against the base's 0.056, but flanked rather than circled; 3 (the arrival)
done; 4 (the signature kinds) done; 5 fallback, search and the car done, the soul's answer is the
regroup; the fallback reads weakly and the line it forms breaks up the tick it is released;
6 (cops spawned mid-fight) done for the street (`test_squad_join`); the vehicles lane's cruiser crews in
the city are native sim cops (`CityChase.crew_out` spawns through `sim.spawn`), which no hook of this
lane steers. Left to finish: the fallback's second half (the regroup comes on as a line), the turtle
circled and not only flanked, and the guard's search filmed in quest 1.

## Cycle 14 (13:15-13:50): the regroup comes on as a line

The fallback's second half was missing. Round 2's line held a second and was released: every member
went back to its own slot at its own pace, so "they come again together" read as a trickle. Now
`SquadPush`: when the hold ends, the line walks at Rivet as a line (its centre at 2 m/s, each member
keeps its place across it and the line turns to face him, gun up, firing as it walks) until it is 8 m
from him, 4 s have passed or fewer than two are left on it. The same blue chevrons that sent them back
now point at Rivet over each head for 1.2 s. Hooks: three lines in `SquadRally` (the file is still 200),
`busy()` in `SquadTactics` (a member on the push takes no slot), one branch in `SquadMarksView`.

The first gauge run (eight seeds x five waves, `--n39=on`) found 1 push in 15 fallbacks: the hold waited
for EVERY ordered member to stand on its place, and one straggler (or the rearguard still backing off)
was enough to run the order out of time. A log line at the end of each fallback says why (`fall back
ends: N of M on the line`): of 18 fallbacks, 7 ended with nobody left on the line (the bot chases the
men who fall back and kills them on the way), the rest with one or two short. Now the line forms when
all but one stand on it (two at least), the straggler walks with the push, and an order that runs out
of time pushes too when two stand. Eight seeds again: 6 pushes in 18 fallbacks; both sides inside
9 / 14 / 19 m 0.153 / 0.195 / 0.271 (round 2 final 0.169 / 0.191 / 0.250, noise: the runs part ways at
the first fallback), rounds through a mate 0.044, Rivet hp lost 993 (955).

Filmed (seed 39 is not a push seed; seed 404, wave 2, `r3_01_push_wave2_s404.mp4`, `r3_02_push_sheet.png`):
four cops back at the box on the north kerb, chevrons pointing west at Rivet over three heads, then the
four walk west together. Honest: at 33 px a metre four men 1.4 m apart read as a group that advances,
not as a drilled line; the chevrons do most of the telling.

## Cycle 15 (13:50-14:25): a turtle's front off the barricades. REVERTED

Round 2's honest note: round a Rivet who stands behind his guard, most of the front sits at the
block's two barricades (sticky cover, n32) and only three or four men circle. `SquadCover` tried the
obvious answer: once he has stood 0.8 s, a cover hold in an arc round him that two mates already hold
(0.45 rad) is let go, a holder whose peek ended does not walk back into such an arc, and new cover is
taken only in an open arc (none near: it strafes to its slot like the rest). The first version hooked
only the hold's reasons and fired twice in twelve waves: the barricade men are peekers, and a peek
ends with a walk back to the remembered hide by another path (`walks_back`). With that hooked too it
fired 33 times.

Turtle gauge (`--turtle=stand`, three seeds x four waves, `--n39=on`), foes on both sides inside
9 / 14 / 19 m while he stands: round 2 final 0.475 / 0.681 / 0.860; cover rule, first 0.447 / 0.660 /
0.808; with the walk back 0.462 / 0.664 / 0.859; idle in sight 0.121 -> 0.140. Filmed at the round-2
take's seed and ticks (`build/n39/takes/r3_turtle_pairs.png`, `tp_1184.png`): the east front loosens
from two knots at the barricades into one column 6-8 m east of him, three or four men west, as in
round 2. Nobody new goes round him: the men who leave cover stand at the same bearings, a few metres
out of it. Not better on the gauge, not better on film: reverted (the file, its test, three hook lines
in `SquadMind`, three in `SquadTactics`). The turtle stays at round 2's result. What would work is
probably a slot plan that counts cover holders in (today a member hidden behind a box takes no slot,
so the ring is planned for the strafers only); that is a change to the slot match, not a hook, and
the gain on the gauge is unproven.

## Cycle 16 (14:25-14:45): the guard's search in quest 1, looked for and not found

`project/dev/n39_squad/quest_search_probe.tscn` plays quest 1 with its bot (`CollectCallPlay`, the
scenario's seed) and reads `GuardSearch` on every living hostile each tick. `--n39=on`: 19308 ticks,
7002 guard-ticks, 0 searches. With `--city-cover=on --quest1-places=on` as well: the same, 0. The
reason is in `GuardSearch._sees`: a guard without a pursuit always sees, and the bot fights the dock
in the open; it never stands behind a building line for 45 ticks. So the station guard's search is a
rule only a hand that hides will meet; it cannot be filmed from bot play, and its three numbers
(45 ticks to lose him, two looks 5 m apart, 8 s to give up) stay untuned. A scripted hide would need a
pilot on the dock stage's cells; not built (round3.md: no new directions).

Item 6 again, for the record: the vehicles lane's round-2 crews (`VehiclePursuitCrew` ->
`CityChase.crew_out` -> `sim.spawn`) are native sim officers with the dispatch's flags; they are in
that lane's branch, not in this tree, and no hook of this lane steers native officers. The squad side
of "cops spawned mid-fight join" is the street's (`test_squad_join`).

## Close (round 3)

On `245d40c44`: the hook's full lint 22 of 22; `run_unit --changed=int-n39` fell through to the full
suite (int-n39 moved past this branch; a boss file no test names), 7081 passed, 0 failed, 2 skipped;
`run_scenarios --changed=main`, flags off, 63 of 63. REPORT.md rewritten for the three rounds;
`gtai-masters/n39/squad/frames.json` has the round-3 push second, after round 2's before | after.
The round-2 list: 1-4 done; 5 done except the station guard's search, which no bot run reaches; 6
done for the street, the city crews are native sim officers. The turtle stays at round 2's result.

## Follow-up (15:20-15:50): the 42-66 ms hiccup at tick 458 is the wave's first kill, not the squad

The tooling lane's final smoke on `int-n39` `ea94f4026` reported a 42-66 ms game-step hiccup at tick
458 of gauntlet wave 1 (seed 1, bot average) with `--squad-tactics`, none with the night off, looked
for in ticks 440-480. This branch fast-forwarded to `int-n39` (`4b475c705`: all of this lane's commits
were already in it). What I found:
- Headless, the sim step at tick 458 is cheap in both arms (`squad_gauge --gauge-timing`: no step over
  6 ms near it). The hiccup is windowed only.
- Windowed (`tools/dev/run.mjs gauntlet --windowed --quit-after=700 -- --bot=average --waves=1
  --seed=1 --hitch-log=...`): flag on, tick 458 `pipeline`, game 65.1 ms, wall 82.4 ms. Flag OFF:
  tick 402 `game` 44.8 ms and tick 581 `game` 42.2 ms. The off arm has the same hiccup, at other ticks.
- Tick 458 (on) and 402 (off) are the wave's FIRST KILL in each arm (the gauge now logs kills under
  `--gauge-timing`). A `--verbose` run shows what the first kill loads on the main thread: the cop's
  pistol-snap and headgear-tumble strips, the dead contractor card, kill and blood sounds. That is the
  base's first-use strip decode, which `FightWarm` (`features/combat/kills/fight_warm.gd`, wk 08 PF-06b)
  already answers behind `--warm-kills=on`, default off.
- With `--squad-tactics=on --warm-kills=on`: tick 458 game 65.1 -> 14.8 ms, wall 82.4 -> 30.2 ms; what
  is left is one pipeline compile for the first death's draw.
So the squad flag only moves the first kill from tick 402 to 458 (its cops stand off and hold fire, so
the bot kills later), into the window the smoke looked at. Not this lane's; nothing changed in the
squad code. The answer is `--warm-kills` (the kills folder: tonight the impact lane's; flipping its
default is a base decision), plus a canvas pipeline warm for the death draw.

# Round 4 (verdict)

A fresh Claude Opus 5.5 session, 2026-12-13 18:10, on `int-n39` `79fecb14a`. The owner approved every
recommended call. Mine, in order: (1) the fallback stays and gets its own tell (a shout cue from existing
audio, a hand signal or posture on the cop who calls it, filmed); (2) men from behind, hold fire for the
winch, lost guards, the cordon: keep, change nothing; then the weaknesses: (3) the turtle, a ring plan
that counts cover members in; (4) pick who falls back (not the bot's target, not a man a mate covers),
the push's tell to match; (5) the turret's one round in eight and the wall's rare wait, find why;
(6) `--car-seat`: what it is and whether `--n39=on` should imply it; (7) the gauge bot on `BotHand` if
cheap. Governor at 18:09: cpu 73 %, so reading and code first.

## Cycle R4-1 (18:10-18:45): the fallback's call (item 1) and who is ordered back (item 4)

Looked first: in the shipped `combo` view the cops are cast cards (walk, run, attack, strike, hit, fall
rows; no signal row), so a raised-arm rig pose would not show in play. What a card can show is where the
body faces. So the tell is a posture: one cop CALLS the order. `SquadCall`: the ordered man farthest from
Rivet stands for 0.5 s (`SIGNAL_TICKS` 30), turns his back on Rivet toward the way back, holds his fire;
his mates keep fighting for that beat, and only then does the line move. Over his head two pairs of
blue sound arcs, "(( ))", ripple out for 0.7 s (`SquadMarksView`, instead of his chevrons: the first take
had arcs and chevrons on one head and they read as one blot). The sound is `squad_call`: two whoops cut
from the police siren take (`squad_yelp_01.wav`, siren_loop_01 0.12-0.78 s, faded; no audio generated),
played at the caller by `SquadShoutCue` (one hook in `TellCues.foe_tells`). The push opens the same way:
the living man at one end of the line turns along it toward its middle and calls, the line holds 0.5 s,
then walks.
Item 4 in the same step (both live in the order): `SquadPick` replaces `SquadRally._called`. The man
Rivet stands over (inside 4 m) or runs at (Rivet faster than 1.5 m/s, the man within 30 degrees of his
run) is not ordered back unless a mate stands between them (within 1.2 m of the line). If that leaves
fewer than three, the order is tried again next tick instead of being spent for the wave.
Filmed (seed 39, wave 2, `--n39=on --stance=on --warm-kills=on`, windowed movie, 60 fps): at wave time
9.3 s the cop at the west barricade stops aiming at Rivet, turns his back (the card shows the back of his
head by the 5th frame at 8 fps) with the arcs over him, his mate already wears chevrons; at 12.6 s the
line of two at the north-west kerb opens with the end man's arcs, his mate's chevrons point at Rivet,
then they walk east together. The soundtrack has the yelp at the call (two sweeps 775 -> 1440 Hz,
0.55 s) at a third of the gunfire's level: gain raised -7 -> -3 dB. Takes: `r4_01_call_wave2_s39.mp4`,
`r4_02_call_crop_sheet.png`, `r4_03_push_call_sheet.jpg`. Unit: `test_squad_call` (6) new;
`test_squad_rally`, `test_squad_push` moved by the 0.5 s beat; 75 squad + tell-cue tests green. Lint 23/23.

## Cycle R4-2 (18:45-19:05): the fallback's deaths measured; item 6 answered; item 5's wall read

Eight seeds x five waves, `--n39=on` (label `R4_on`, the round-4 code at `ff6a0ae6b`): both sides inside
9 / 14 / 19 m 0.193 / 0.216 / 0.258 (round 3 final 0.153 / 0.195 / 0.271), idle in sight 0.073 (0.079),
idle a second or more 0.005 (0.019), through a mate 0.037 (0.044), hp lost 944 (993); 22 fallbacks, 27
calls, 5 pushes. But the deaths on the way did not fall: 9 of 22 fallbacks ended with nobody left on the
line (round 3: 7 of 18). Picking at the order is not enough: the bot kills the man it was on, then turns
and runs down the others, who run gun low with their backs to it. Next step: a man Rivet catches on the
way back (within 7 m, in his run or reach, no mate between) is let go of the order and turns to fight
(`SquadPick.release`, the log line now says how many were let go). Measuring as `R4b_on`.

Item 6, `--car-seat`: it is NOT the game's car entry. In the city Rivet gets into cars through
`VehicleService.try_enter` (the vehicles lane's cars, no flag). `--car-seat` (w07 VC-07, an experiment
awaiting the owner) seats Rivet in a COMBAT STAGE's parked cars: quest 1's ghost cars, the powers pad,
and the gauntlet's street cars, which exist only under `--street-cars=on` (the owner's call in the ghosts
section: play with street cars first, "not this lane's switch to flip"). Under `--n39=on` the gauntlet has
no stage cars, so implying `--car-seat` would change nothing there and would open a driver's seat in
quest 1's ghost cars (a scope change to the quest). Decision: do not add it to the umbrella; it belongs
with the street-cars call (if the street parks cars under `--n39`, the seat should come with them, or the
squad's scatter never fires). No code changed.

Item 5, the riot wall's "wait for the guns" (23 ticks in 40 waves in round 3): the rule waits only while
NO gun pins Rivet, and `SquadKinds.note` counts as pinning every gun that fired in the last second or holds
a fire token with a shot. A street wave arrives together and its pistols have him in range seconds before
the slow rank is 5.5 m off, so by then some gun nearly always pins. The rule answers a case (the guns not
yet there) that the street almost never makes. Not a bug; no change (the hold-the-street half during a
fallback is the one that fires).

## Cycle R4-3 (19:00-19:10): let go of the man Rivet catches on the way back

`R4b_on` (8 seeds x 5 waves, `--n39=on`, with `SquadPick.release`): fallbacks that ended with every man
ordered back dead on the way: 1 of 20 (R4 without the release 9 of 22; round 3 7 of 18). In 8 more the
bot came at the men and all of them were let go to fight (38 men let go in 40 waves). The line still
formed and pushed 5 times. Both sides inside 9 / 14 / 19 m 0.232 / 0.264 / 0.319 (R4 0.193 / 0.216 /
0.258; round 3 0.153 / 0.195 / 0.271): men who turn and fight stay round him. The cost: idle in sight
0.073 -> 0.085, idle a second or more 0.005 -> 0.011, hp lost 944 -> 1003 (round 3 993); through a mate
0.041. Kept: the verdict's worry was "they run away and I chase them"; now a chased man turns round.
The gauge gained `gauge_flight.gd`: per weapon, the rounds whose path crossed a living mate in flight
(what the picture shows; rounds pass through mates). Job `4a` (the before arm for the turret and the
turtle: 3 turtle seeds, 3 fourteen-wave expert seeds) running.

## Cycle R4-4 (19:10-19:30): the turret's "one round in eight" (item 5) found; rounds led

The before arm (`L4a`: fourteen waves, bot expert, `--rivet-floor=30`, seeds 5 7 11, `--n39=on`): the
gauge's old reading for the sentry turret, a mate on the line from the turret to RIVET on the fire tick,
gives 0.093. But a sweep fires along its barrel, 25 degrees either side of him, not at him: that reading
counts mates the round never comes near and misses the ones it does. The new `gauge_flight` follows
every hostile round in flight and counts the rounds whose path crossed a living mate:

| weapon | rounds | crossed a mate in flight |
|---|---|---|
| turret_gun | 710 | 0.058 |
| pistol | 575 | 0.099 |
| rifle | 676 | 0.107 |
| cannon (gunner) | 113 | 0.053 |
| rocket | 63 | 0.429 |

So the turret is not the worst gun; in flight it crosses a mate one round in 17. What is left everywhere
is the mate who walks into a round already on its way: every lane check (the strafers', the planted
kinds', the rocket's, the turret's sweep) looked at where the mates stood on the fire tick. The rocket
is slow and crosses the most. Change: `SquadLanes.blocker` and `on_ray` also test where each mate will
stand when the round reaches him (his walk times the round's flight to him, `speed_mps` of the weapon).
Test `test_squad_lead` (2). Measuring as `L4b`.

`L4b` (the same three fourteen-wave runs with the lead in both checks): turret rounds crossing a mate in
flight 41/710 = 0.058 -> 17/518 = 0.033 (the gauge's old line-to-Rivet reading 0.093 -> 0.055), rockets
0.429 -> 0.311 (63 and 61 rounds), pistols 0.099 -> 0.089, but rifles 0.107 -> 0.149 and all guns
together 0.095 -> 0.100; turret idle in sight 0.601 -> 0.581. Kept the lead for the turret's sweep only;
the general lane lead is reverted (not better). What is left for the rifles and pistols is a mate who
changes his walk after the round left; the rocket is the gun that crosses most.

## Cycle R4-5 (19:20-19:35): the turtle's ring counts the men in cover (item 3); `--bot-hand` (item 7)

`SquadRing`: every member in cover within 16 m of Rivet holds its bearing. `SquadSlots` no longer offers
the strafers the open bearings within 0.5 rad of a held one (unless that leaves fewer bearings than
strafers), and a cover holder takes no slot of its own (before: one hidden behind a box that saw Rivet
took a slot it never walked to). So round a Rivet who stands behind his guard with the front at the two
east barricades, the three or four that strafe are spread over north, west and south instead of half of
them being planned into the east arc the barricades already hold. Test `test_squad_ring` (2).
`--bot-hand=on` (row `bot_hand`, lane n39-squad, off, sim true; NOT under the umbrella: it is the bot):
`BotDefence` reads each tell through `BotHand` named after its `--bot` profile (`BotDefenceHand`: the
reaction's spread, a fumbled roll, panic below its health share). Five hook lines in `bot_defence.gd`,
the rest in a new file. Off: no hand, no RNG stream drawn (the 72 bot tests unchanged). Test
`test_bot_defence_hand` (2). Job C running: the turtle with the ring (`T4c`), eight seeds with the ring
(`R4c`), and the same with the hand (`R4h`).

The ring, always on (`T4c`, `R4c`): the turtle's both sides while he stands 9 / 14 / 19 m 0.421 / 0.678 /
0.921 -> 0.538 / 0.746 / 0.907 (seeds 39 and 2026 up, 7 down 0.418 -> 0.369), idle in sight there 0.143 ->
0.117, sectors covered 3.50 -> 3.65. But in the ordinary eight-seed run both sides 0.232 / 0.264 / 0.319
-> 0.198 / 0.224 / 0.265 and hp lost 1003 -> 1167 (the runs scatter about 0.03, the lean is the wrong
way). So the ring now holds the cover arcs only round a Rivet who has stood as long as SquadSpin waits
(48 ticks under 0.6 m/s); round one who moves it is as before. My slip: I made that edit while job C's
`--bot-hand` arm was still reading the tree, so I stopped job C (TaskStop on my own task; no squad gauge
of mine was left running), threw its `R4h` files away and run it again in job D after `T4d` and `R4d`.

## Cycle R4-6 (19:45-20:05): the hand measured, the turtle and the call filmed again

`R4h` (eight seeds, `--n39=on --bot-hand=on`): no script error; within the scatter of `R4d` (both sides
0.177 / 0.226 / 0.278 against 0.219 / 0.258 / 0.320, hp lost 940 against 1029, parries 168 against 173).
The street's big wind-ups are few, and the per-round dodges are not routed through the hand (one more
hook if a lane wants it). The gauge bot is on the hand when asked; nothing changes without the flag.
`T4d`/`R4d` (the ring only round a Rivet who stands): turtle 0.526 / 0.730 / 0.905 (none 0.421 / 0.678 /
0.921), ordinary eight seeds 0.219 / 0.258 / 0.320 (R4b 0.232 / 0.264 / 0.319), hp lost 1029 (1003). Kept.
Filmed the turtle (seed 39, wave 1, `r4_04_turtle_ring_s39.mp4`, sheet `r4_05`): at 9.6 s the east front
still knots at the box with three men west, much as round 2's take at 8.7 s; at 13.4 and 17.2 s the east
group fans from north-east to south-east and men hold north-west, west and south-west. A looser ring,
not a dramatic picture. Refilmed the call on the final code (seed 39, wave 2, `r4_01_call_wave2_s39.mp4`,
crop `r4_02`): the caller on the street west of the plaza aims at Rivet, the arcs come up, he turns his
back, then wears chevrons and runs west. The yelp is in the soundtrack but still quiet: the caller is
the man farthest from Rivet, who is the listener. Gain -3 -> 0 dB (not refilmed).

## Close (round 4), 20:15

Lint 23/23; `run_unit --changed=int-n39` selected every test: 7365 passed, 0 failed, 2 skipped;
`run_scenarios --changed=int-n39` 39/39, no digest moved. REPORT.md has a `## Round 4` section; the
masters' `frames.json` has r4_01..r4_05 first and `06_gauge_table.txt` is base -> round 3 -> round 4.
