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
