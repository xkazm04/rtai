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

## 01:15 The two rivals on the same nine fights

Seeds 11, 12, 13, nine waves each, average bot, `--rivet-floor=1`, three styles (`tools/squad/beats.mjs`).

| | attacks/min brawl, duel, rush | unanswerable | after a parry, p25 / p50 (duel) | rounds/min |
|---|---|---|---|---|
| main | 10.4, 11.8, 16.9 | 28 of 330 | 56 / 80 | 31 to 32 |
| calendar only | 7.7, 10.8, 13.3 | 7 of 272 | 79 / 110 | 31 to 34 |
| cast phrase | 9.3, 9.3, 12.9 | 4 of 266 | 138 / 159 | 28 to 33 |

The calendar alone spaces the blows as well as the cast phrase does, and it is a third of the code.
It lost because of what it cannot do: every attacker still walks in and presses, so nobody can be
seen to be next; after a parry whoever happens to be in reach is first back; and `hunters` has
nothing to name (no opener, no side). It stays on the gauge as `--beat-rival`.

Both lose a fifth of the pressure, which is more than I allowed. Next: find where it goes.

## 01:55 Cycle 1: the one that steps out of the ring is the one that strikes

**Worst thing:** the phrase was only in the numbers. Everybody without a part still stood at claw
distance from Rivet, so nobody could be seen to be next, and a fifth of the pressure was gone.

**Causes, from the gauge's stall table:** parts went to attackers that could not use them (a rocket
trooper reloading or with a mate in its lane, a pouncer too close to leap or waiting for its mate),
and a phrase short of one attacker closed after the first blow.

**Fix.** An attacker without a part waits 1.5 m outside its own reach and gives ground to get there;
the opener steps out of that ring 1.2 s before the rest ends, so the rest is the next one stepping
up. Whoever Rivet walks up to opens before the others. A part goes only to a member that can strike
now, is given up after 0.3 s of standing in reach without striking, and is then taken by the next.
A provoked leap and a winch's haul keep the beat too. The prologue keeps no conductor (staged).

| 6 fights, seeds 11 and 12, average bot | main | calendar rival | now |
|---|---|---|---|
| attacks a minute | 12.7 | 10.2 | 11.0 |
| unanswerable | 21 of 210 | 3 of 173 | 4 of 188 |
| ticks from a parry to the next, p25 / p50 | 66 / 80 | 113 / 167 | 136 / 161 |
| gunfire a minute, HP lost a minute | 33, 158 | 32, 146 | 34, 155 |

The gauge now plays a whole batch in one process (`--beat-jobs`, `--beat-arms`), the same fight tick
for tick as a process of its own (checked on duel 11 and brawl 12).

## 02:50 Cycle 2: the follower waits for its cue

**Worst thing**, seen in a plan drawing of a fight (`--beat-trace`): the opener and both followers
walked in together, so three bodies stood in reach and one of them struck. The step out of the ring
told nothing. Also: a riot line held its opener back in the line for ever (a unit test caught it:
one blow in fifteen seconds), and after a parry nobody came near for almost four seconds.

**Fix.** Only the one on its cue steps up, straight in, out of the ring or the riot line; the next
keeps to the ring until the attack before it has begun, which leaves it exactly the walk before its
own beat. The next phrase is cast while the last blow is still on its way. After a parry the ring
stays back for as long as the guns are silent (0.7 s), then one comes. A gunman's whip answers a
rush only on a free beat, and not in the gap a parry earned.

| 9 fights, seeds 11 to 13, average bot | main | now |
|---|---|---|
| attacks a minute (brawl, duel, rush) | 13.1 (10.4, 11.8, 16.9) | 11.2 (8.5, 10.8, 14.5) |
| unanswerable | 28 of 330 (8.5 %) | 3 of 286 (1.0 %) |
| ticks from a parry to the next, p25 / p50 | 56 / 77 | 145 / 186 |
| HP lost a minute | 154 | 145 |
| share of the fight with nothing told | 61 % | 62 % |

In a crowd made of attackers (3 thugs, a riot cop, a pouncer, 2 patrols; 2 fights, expert bot) the
rate is above main: 23.0 to 26.0 a minute. The loss is in the mixed waves, where few can attack.
(**Corrected at 04:55:** that rested on two fights and was wrong. On six fresh ones the crowd loses
rate as well, 34.1 to 26.9 a minute, see cycle 4.)

## 03:35 Cycle 3: a perfect dodge breaks the phrase too

**Worst thing:** only the parry paid. A roll through a blow in its first frames (`Perfect`, the one
definition) was untouched and bought nothing on the street, while the next blow was on its way.

**Fix.** The calendar knows which blow arrives this tick and whether he stood in its reach, and the
roll shows on `rivet.exposed`; when both meet inside the perfect frames the phrase breaks for 1.2 s:
the raised arms come down, but nobody steps back and the guns go on. A roll begun early is as before.

**Gates on the state of 02:52** (flag off, `--changed=int-n43`): unit 2545 passed, scenarios 23 of 23,
no digest moved.

| expert bot, duel, seeds 11 to 14 | main | now |
|---|---|---|
| attacks a minute | 11.2 | 9.9 |
| unanswerable | 13 of 118 | 2 of 114 |
| ticks from a parry to the next, p25 / p50 | 21 / 112 | 113 / 166 |
| HP lost a minute | 92 | 93 |

**Fresh seeds** (21 to 26, two a style, 12 waves, average bot; none of them used while building):
unanswerable 25 of 395 on main, 3 of 300 now; attacks a minute 16.4 to 13.5. Per seed the change runs
from -10.2 to +7.7 (mean -3.4, standard error 2.6), so the size of the loss is not pinned down.

## 04:10 A sweep that changed nothing

To win back pressure I tried three rule sets on seeds 21 to 26: `few` 2; `few` 2 and `pin` 0.2 s; both
with `rest` 0.9 s. Attacks a minute 12.8, 12.9 and 14.1 against 13.5 as shipped; paired by seed -0.4,
-0.6 and +0.7 with standard errors 0.7, 1.7 and 3.4. None can be told from the shipped values (the best
one is +8.4 on one seed and -14.2 on another), so the table stays.
A shorter pin moved its ticks into COMMIT: phrases wait for attackers, not for the rules.

## 04:20 Cycle 4: nobody stands on him (the director's find)

**Worst thing:** in `seed13_after.mp4` two claw machines stand on Rivet for two seconds and nobody can
see whose turn it is. Main does it too at that moment, but **my lane made it worse**: a foe's body over
his in 16.0 % of the ticks on main, 23.5 % with cycle 3 (crowd, seeds 11, 12, 13, `--beat-trace`).

**Cause.** The thug's charge walks straight in for as long as it holds a token. On main it swings the
moment it is in reach; with the conductor it holds the token while it waits for its beat, and kept walking.

**Fix.** 0.7 m of ground stays free (`body_m`): the next to strike waits there for its beat, who struck
steps back out at full pace, and who waits keeps clear of the one striking.
My first test of it passed on the old footwork too (a Rivet who stands still gets his blow too soon);
it was replaced by one that holds a machine on its cue.

That test is red on the old footwork (the waiting machine ends 0.02 m from his centre) and green now.

| crowd, expert bot, 6 fresh fights (seeds 31 to 36) | main | cycle 4 |
|---|---|---|
| a foe's body over Rivet's, share of ticks | 14.6 % | 15.0 % |
| the same by one that is not winding up | 7.9 % | 8.8 % |
| unanswerable | 21 of 127 | 0 of 97 |
| ticks from a parry to the next, p25 / p50 | 15 / 60 | 121 / 167 |
| attacks a minute | 34.1 | 26.9 |

So the crowding I had added is gone, but it is no better than main. Paired by seed the rate is
-8.5 a minute, standard error 3.1: a real loss.
