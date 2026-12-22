# n43 conductor: report

## How it plays now, against main
- Blows come in turn: one lands, the next about 0.65 s later, then a rest. On main one blow in seven comes within a third of a second of the one before; with `--conductor-n43=on` one in seventy.
- A timed parry buys time: raised arms drop, the ring steps back, the guns fall silent for 0.7 s, and in 24 of 24 cases no blow came for 1.8 s. On main one came sooner in 21 of 32. A perfect dodge buys 1.2 s.
- It costs pressure: a fifth to a quarter fewer attacks a minute. Fights do not get longer; they lean easier, which is not proven.

## Prediction, and whether it held
| predicted | result | |
|---|---|---|
| unanswerable blows from 10 % to under 1 % | crowd of attackers 14 to 0 %, ordinary waves 8.5 to 2.5 % | held in the crowd, **missed in the waves** |
| lower quartile after a parry from 56 to over 100 ticks | after a timed parry 23 to 123 | held |
| attacks a minute within 15 % of today | crowd -20 %, ordinary waves -26 % | **missed** |
| one can see whose turn it is | one ring at a time, but for the last moments of a wind-up; bodies stand on Rivet as often as on main | half |

## The same measure over all seeds
All 18 off/on pairs of fights on the final code (`602a82127`). Crowd: three thugs, a riot cop, a pouncer, two patrol cops, expert bot. Waves: ordinary waves 1 to 9, average bot. Two fights each of brawl, duel and rush in every column.

| main -> now | crowd, seeds 31-36 | crowd, seeds 41-46 | waves, seeds 41-46 | all 18 |
|---|---|---|---|---|
| blows under 20 ticks after the one before | 19.0 -> 0 % | 18.4 -> 0 % | 9.7 -> 3.3 % | 14.4 -> 1.4 % |
| under 38 ticks | 32.2 -> 1.0 % | 35.1 -> 0 % | 18.0 -> 9.9 % | 26.1 -> 4.6 % |
| closest pair, ticks | 3 -> 34 | 0 -> 38 | 0 -> 4 | 0 -> 4 |
| unanswerable blows | 21 of 127 -> 0 of 106 | 17 of 120 -> 0 of 103 | 19 of 223 -> 4 of 157 | |
| **a foe's body over Rivet's, share of ticks** | 14.6 -> 12.6 % | 12.0 -> 13.8 % | 12.9 -> 12.2 % | 13.0 -> 12.5 % |
| the same by one not winding up | 7.9 -> 8.5 % | 6.8 -> 9.2 % | 9.7 -> 9.5 % | 9.0 -> 9.3 % |
| attacks a minute | 34.1 -> 25.9 | 32.1 -> 25.7 | 13.4 -> 9.9 | |
| minutes of fight | 0.62 -> 0.68 | 0.62 -> 0.67 | 2.78 -> 2.65 | |
| HP lost a fight | 129 -> 128 | 121 -> 109 | 445 -> 387 | |

Seeds 31 to 36 were looked at while tuning, 41 to 46 were not. **For the page:** "never closer than 38 ticks" is true of the seed 31 film and of the crowd on seeds 41 to 46, not of every fight. Seed 31 is my clearest pair, not a typical one; the line that holds for all is "one in seven, now one in seventy".

**Bodies on Rivet:** level with main, not better. The crowding seen at 6.1 to 8.5 s of the first `seed13_after.mp4` was there on main too, a little earlier in the fight, but my lane had made it worse (16.0 to 23.5 % of ticks, seeds 11 to 13): a thug kept walking while it waited for its beat. That is fixed. That take has been replaced.

**Longer?** No clear change. Paired by seed: crowd +11 % (standard error 8 and 9), waves -5 % (3).
**Easier?** It leans that way, not proven. Paired, HP lost a fight: crowd -1 (standard error 18) and -12 (21), waves -58 (30). The bots cannot die in these runs, so nothing here says how often a player would.

**What still collides:** all four unanswerable blows are a robot gunner's cannon round beside a pouncer's leap. The cannon counts as gunfire and is outside the phrase.
Other: attacks a minute in the waves fell on all six seeds (paired -3.3, standard error 0.6). Predicted against actual contact: 0 ticks off in half of the blows, 6 in nine of ten.

## What landed
- `693565708` attacks arrive in phrases, a timed parry breaks one; `EnemyPit.conductor` and `set_plan` for `hunters`
- `27e1d7329` whoever steps out of the ring is the one that strikes
- `35e40be0b` one steps out at a time, the next waits for its cue
- `9fa93cd46` a perfect dodge breaks the phrase too
- `7f754ddf2` nobody who waits for a beat walks into Rivet
- `602a82127` a blow begun on top of Rivet draws back first, and still reaches

**The rival that lost:** a calendar only, where every attacker books a landing tick and nothing else changes. It spaced the blows almost as well with a third of the code (7 of 272 unanswerable against 4 of 266). It lost because everybody still presses in, so nobody can be seen to be next, the gap after a parry is shorter (79 against 138 ticks), and `hunters` has nothing to name. Still on the gauge: `--beat-rival`.

**Tried and not kept**
- Whoever stands beside Rivet takes the cue: the rate did not come back, more idle bodies on him. Reverted.
- Three rule sets (three-blow phrases sooner, shorter pin, shorter rest): none could be told from the shipped values.
- A shallower ring (1.0 m for 1.5): +2.2 attacks a minute in the crowd, but more bodies on him.

## See it
`node tools/dev/run.mjs dev/gauntlet/gauntlet.tscn --windowed --conductor-n43=on --pick-view --seed=35`
Takes: `C:\Users\kazda\kiro\gtai-masters\n43\conductor\`, best first in `frames.json`.

## Shared edits, digests, gates
- Gated hook lines outside my files: `ai/enemy_pit.gd`, `foes/pouncer_brain.gd`, `foes/winch_brain.gd`, `foes/lobber_brain.gd`, `squad/foe_shield.gd`, `squad/foe_rocket.gd`, `squad/foe_walker.gd`, `squad/foe_close.gd`, `boot/prologue/prologue_squad.gd` (the staged prologue has no conductor).
- `data/tables/enemies.json` untouched. Debt rises accepted: the test file and the dev gauge.
- On `602a82127`, `--changed=int-n43`: unit 2549 passed, 0 failed; scenarios 23 of 23, no digest moved with the flag off. Lint: all 23 checks pass.
- `hunt` ran the ten lanes merged in rounds 3 and 4 with `7f754ddf2`: nothing to fix. **`602a82127`, the last commit, has not been in a merged hunt.**
- Free roam with the flag on: one 45 s fight, no error.

## Calls for the owner
1. **Is a quarter less pressure right?** The phrases trade it for blows one can answer. *Recommendation: play it first. If it feels slack, set `wait_m` to 1.0 in `squad_conductor.json` (about 2 attacks a minute more in a crowd, a little more crowding).*
2. **Should the robot gunner's cannon take its turn in the phrase?** It is what still collides, but it would hush the biggest gun between beats. *Recommendation: yes.*
3. **Should street foes be solid to Rivet?** He walks through them, on main as well, and most of the crowding left is him stepping into them (a fifth of the ticks for the duel bot in the crowd). *Recommendation: yes, as a lane of its own; it changes how he moves in every fight.*

## Still weak
- In a crowd a foe's body is still over Rivet's in about one tick in eight, most of all for a player who fights up close.
- In ordinary waves nothing is told for 64 % of the fight (61 % on main).
- Boss blows are not in the calendar, so a boss and his helpers can still strike together.
- Nobody has played this with a stick; the bots cannot say how the rhythm feels.
