# n43 conductor: journal

## Design note (00:45)

**What I saw** (gauntlet waves 1-9, seeds 11-13, `average` bot, `--rivet-floor=1`, a read-only log of
every attack: `project/dev/squad_beat/beat_gauge.tscn` + `tools/squad/beats.mjs`):
- Attacks Rivet must answer (swing, shove, leap, hook, rocket) arrive 10-12 times a minute of fight,
  at random. One in ten lands so close to the one before it, from another side, that no guard or
  second press can take it (gap 10th percentile: 9 to 15 ticks).
- 60-65 % of the fight has no attack told or under way at all; then two or three come in a clump.
- After a parry the next blow lands 56 ticks later in a quarter of the cases, once 11 ticks later: a
  parry buys nothing you can plan on.

**The worst things a player notices:** (1) clumps you cannot answer, (2) a parry does not change what
the crowd does, (3) no rhythm to learn: the ring attacks whenever a token and a cooldown line up.

**Prediction:** by morning blows arrive as one-two(-three), 0.65 s apart and from different sides, then
a rest; a timed parry visibly breaks the group (raised arms drop, the ring steps back, guns hush) and
no blow lands for 1.8 s. One can tell by: unanswerable overlaps 10 % -> under 1 %, lower quartile of
the gap after a parry 56 -> over 100 ticks, attacks per minute within 15 % of today.

**Two rivals.** A `calendar`: every attacker asks for a landing tick, granted when it keeps a beat from
the others (the pouncers' `NewFoePace` rule for every kind); tokens stay as they are. B `score`: the
conductor casts a phrase (opener, follower from another side), only the cast get tokens, then a rest.

## Interface (00:50)

`SquadConductor` on `EnemyPit.conductor` (null = flag off). For `hunters`: `set_plan(name, hints)` with
the rows of `squad_conductor.json` plans (`press`, `cage`, `cut_off`, `flush`, `meet`), `hints` = member
id -> `Part.LEAD/FOLLOW/PIN`; `plan()`, `part_of(agent)`, `phase`, `hushed(tick)`. A plan picks who and
from where; it cannot change when or how many. It may be called every tick.
