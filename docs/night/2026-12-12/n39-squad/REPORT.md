# n39 squad: REPORT

Lane `squad` (enemy AI: the street enemies fight as a group and answer Rivet). Branch `n39-squad`,
worktree `gtai-wt/n38-krump`. Flag `--squad-tactics=on` (also on under `--n39=on`; an explicit `=off` wins).

## Design note in three lines

- Base: the gauntlet wave comes down one end of the street as ONE clump (both sides of Rivet 9 % of the
  time), fires a quarter of its rounds through a mate's back, and nobody answers a parry (120 rounds
  into the raised guard in the 0.8 s after 193 deflects). Standing idle is NOT the street's problem (9 %).
- Chosen: one group layer over the existing brains (`SquadTactics`): a slot round Rivet per member, no
  round with a mate on the line, an answer to a parry; and `CityCordon` for the city police.
- Rejected: a new attack-token scheme (EnemySquad exists, n34 set 90 % of gunmen firing), fixed
  formations, steering the signature kinds that hold their own ground.

## How the street plays now against the base

Base (gauntlet, bot `average`): a wave is a queue. It arrives as one clump from the street's far end,
stays on that side of Rivet for the whole fight, shoots through its own front row and keeps shooting
into a raised guard. With `--squad-tactics=on`: two or three seconds into a wave gunmen lower their guns
and run the kerbs past Rivet (readable and shootable: they do not fire while they run), a few seconds
later there are cops on three sides with crossing aim lines; a gunman with a mate on its line holds the
round and sidesteps; after a deflect the members in front of the guard stop feeding it and walk out of
its arc while those beside and behind carry on. In the city at heat 3 the roadblock is no longer one
piece of scenery: it is rebuilt ahead of where Rivet runs, on the road beside him when he is on foot,
with a cop on each sidewalk, and the dispatched cars come in ahead of and behind his last seen heading.

It is not harder on hp: the wave fires about a fifth fewer rounds per armed tick (runners and held fire)
and the bot loses 20 % less hp over eight seeds. It is harder to keep everyone in front of you.

## What landed

| commit | what the player gets |
|---|---|
| `682025a07` | slots round Rivet (`squad_slots.gd`), runners, no round through a mate (`squad_lanes.gd`), the flag, the group gauge `project/dev/n39_squad/squad_gauge.tscn` |
| `d91b54523` | the answer to a parry (`squad_parry.gd`): the arc holds fire 0.8 s and steps out, no new baton swing into it |
| `4426c9a27` | the city police as a unit (`features/police/city_cordon.gd`): the roadblock follows the chase, is found from the road, is manned; cars close both ends; slots keep their order across the angle seam and prefer the slot a member has |
| `76c5df140` | only members that go to a slot take one; the contractor shifts toward its slot; quest 1 plays to "paid" with the flag on (integration test) |
| `dcb4f5839` | the shield robot blocks no line (its job is to stand in front of the guns); a contractor with no line shifts at once instead of standing; the per-kind gauge |
| the closing commit | this report, the journal's close |

Tried and reverted:
- Lanes holding EVERY kind's fire: the planted and peeking signature kinds cannot step aside and stood
  silent behind a mate (idle 0.089 -> 0.123). Narrowed to members that strafe.
- Regroup (a broken member falls back behind its unbroken mates): eight seeds, a panicking member's
  distance to its nearest fighting mate 5.08 m -> 4.96 m. Nothing; removed.
- Slots that avoid the bearings the own-ground kinds stand on: surround 0.171 -> 0.166. Reverted.
- An 18 m slot range (fan out while the wave arrives): surround 0.171 -> 0.130. Reverted.
- A scripted take of the parry answer (Rivet stands and holds his guard): a standing Rivet is orbited by
  the base wave anyway and his guard is drained in seconds, so the take showed nothing; removed.

## Flag and one command

`--squad-tactics=on` (row `squad_tactics`, lane `n39-squad`, experiment, default off, sim true), also on
under `--n39=on`; `--n39=on --squad-tactics=off` is the old squad and the old police.

    node tools/dev/run.mjs gauntlet --windowed -- --pick-view --seed=39 --squad-tactics=on

The numbers again: `node tools/dev/run.mjs squad_gauge -- --seed=39 --bot=average --waves=5 --gauge-out=<abs json> [--squad-tactics=on]`
and `node tools/dev/run.mjs cordon_probe -- --out=<abs json> --mode=foot|car --seed=1 [--squad-tactics=on]`.

## Numbers, baseline -> final

The gauge (`project/dev/n39_squad/gauge_tally.gd`, read-only, after every headless tick of the gauntlet
with the bot `average`), pooled over eight seeds (39 2026 11 7 404 77 1234 555), five waves each:

| what | base | final |
|---|---|---|
| foe-ticks standing idle while Rivet is in clear sight | 0.095 | 0.073 |
| the same, standing a full second or longer | 0.031 | 0.010 |
| sectors of 8 round Rivet covered (3 or more foes near) | 2.72 | 3.09 |
| foes on both sides of him (widest gap under half the circle) | 0.087 | 0.172 |
| armed ticks with a mate on the line of fire | 0.246 | 0.207 |
| rounds fired through a mate | 0.266 | 0.088 |
| rounds into the raised guard in the 0.8 s after a deflect | 120 after 193 deflects | 5 after 142 |
| watchers that visibly change within 0.5 s of a parry / with no event | 0.29 / 0.40 | 0.37 / 0.33 |
| ... of a dash | 0.51 | 0.55 |
| ... of Rivet opening fire | 0.42 | 0.51 |
| rounds per 100 armed ticks | 1.48 | 1.19 |
| Rivet hp lost (bot, 40 waves) | 1040 | 827 |

"Time to the first visible reaction" (median ticks until the first watching foe changes, per-seed medians
pooled): dash 6 -> 7, Rivet opens fire 6 -> 5, parry 6 -> 7, and with NO event 8 -> 11. A tenth of a
second in every row, base and final, event or not: the wave is always moving, so the first change is not
an answer. The table therefore gives the share of watchers that change; an event whose share equals the
no-event share is not answered. By that reading base answers a dash a little and nothing else; the final
code answers a parry (0.37 against 0.33) and Rivet opening fire (0.51 against 0.33), both modestly.

Late waves are another picture. One 14-wave run (bot `expert`, seed 5, final code and gauge): from wave 6
on five of six foe-ticks belong to signature and mounted kinds the layer does not steer. Per kind, rounds
through a mate base -> on: patrol cop 0.21 -> 0.06, contractor 0.25 -> 0.12, SWAT pair 0.24 -> 0.22,
turret 0.14 -> 0.21, planted gunner 0.35 -> 0.51 (the last three are not held); all kinds 0.22 -> 0.19.
Foes on both sides of Rivet 0.15 -> 0.11 in that run: no ring to speak of in the late waves. One seed: a
pointer, not a result.

Not measured: breaking line of sight (it did not happen once in 40 base waves: the street is open and the
squad is told Rivet's position anyway), entering a car and ghost powers (the gauntlet bot does neither).

The city police (`cordon_probe`, heat 3 forced, Rivet on the police probe's scripted route, 3 seeds x 90 s,
reference backend):

| what | base car | cordon car | base foot | cordon foot |
|---|---|---|---|---|
| roadblocks set | 2 (2 runs, one crashed at exit) | 12 | 2 | 10 |
| roadblocks Rivet ran into (within 12 m) | 2 | 11 | 0 | 7 |
| a cop sees him, % of the chase | 5.7 | 12.7 | 9.0 | 10.9 |
| a police car within 15 m, % | 6.0 | 15.6 | 7.4 | 15.8 |
| rounds fired at him / crossing him | 16 / 1 | 72 / 14 | 35 / 12 | 37 / 11 |

## Shared edits

No shared code file was edited. Outside my row only: `project/data/tables/launch_flags.json` (the flag
row), `docs/decisions.md` (four DECISION lines), `tools/debt/accepted.jsonl` (written by
`debt.mjs --accept-regression`: hook lines in `enemy_pit.gd`, `arena_squad.gd`, `squad_mind.gd` past the
soft cap, and the new dev folder). Inside my row the hooks into existing brains are: `ai/enemy_pit.gd`
(+2, the `tactics` field), `squad/arena_squad.gd` (+8 -2), `squad/squad_mind.gd` (+13 -8: two hook
lines, and the flank test moved into `_flanks`, same arithmetic, to keep `_plan` under 40 lines),
`squad/foe_attacks.gd` (+7 -1), `squad/foe_sig_charge.gd` (+4), `squad/foe_sig_shift.gd` (+5),
`police/city_roadblock.gd` (+17 -1), `police/city_dispatch.gd` (+4), `police/city_heat.gd` (+4).
Everything else is new files: `squad_tactics.gd`, `squad_slots.gd`, `squad_lanes.gd`, `squad_parry.gd`,
`city_cordon.gd`, five test files, `project/dev/n39_squad/`.

## Where the enemies still look stupid (honest)

- The ring is thin. Foes stand on both sides of Rivet 17 % of the time three or more are near (base 9 %).
  The riot wall, the SWAT pair, the planted gunner, the shield and the turrets (a third of the foe-ticks
  in waves 1-5) keep their own ground by design, and a five-wave run spends half its seconds with the
  wave still arriving down one end of the street. Two more tries tonight (slots that avoid the bearings
  those kinds stand on; a wider slot range) did not move the number.
- From wave 6 on the layer steers about one foe-tick in six: the late waves are signature and mounted
  kinds, and the one deep run shows no gain in the ring there (0.15 -> 0.11). The SWAT pair, the turret
  and the planted gunner fire through a mate as often as before (a fifth to a half of their rounds).
- Against a Rivet who stands still behind his guard the base wave's free orbit wraps him BETTER than the
  slots do (0.84 against 0.59 in a scripted standing take): slots spread only the members that take one,
  evenly, while the old id-parity orbit smears everyone round a target that does not move. A moving
  player never sees that, a turtling one will.
- The squad always knows where Rivet is. A member that loses sight walks to his true position
  (`SquadMind._plan`: `_set_goal(pit.rivet_pos)`); there is no last-seen spot to search and I did not build
  one: in the open street sight was not lost once in 40 waves, so it would have changed nothing visible.
- Nobody retreats or regroups in any way a player would call a decision: morale panic is still each
  cop running 4 m straight away from Rivet. The regroup I tried changed nothing measurable.
- The runners run past Rivet inside his reach when he stands near a kerb (the corridor is 12.5 m wide).
  It is his opening, but it also reads as carelessness.
- The city's foot cops are the native sim's: they still walk one by one at the last-seen point. The
  cordon gives them a roadblock to stand at and cars from both ends, not brains.
- Entering a car, ghost powers and the first shot are not answered by anything new.

## Lint, unit, scenarios, digests

- Lint: `node tools/lint/lint.mjs` ran full in the pre-commit hook of every commit; the last code commit
  `dcb4f5839` passed all 22 checks. Two commits were refused once each on my own files (gdlint
  definition order in a test, gdformat on a test) and fixed before they landed.
- Unit: `node tools/tests/run_unit.mjs --changed` on the final code (01:08): 2279 passed, 2 failed, 0
  skipped. The two failures are `test_city_police_run` (`test_600_ticks_write_a_valid_file`,
  `test_the_same_seed_gives_the_same_record`): the known stale native DLL
  (`flow_stats()[FS_BODY_STOPS]` out of bounds), not this lane's. `test_city_cop_fire` was not selected
  by `--changed`. The full suite was not run.
- Scenarios: `node tools/tests/run_scenarios.mjs --changed` on the final code (01:17, flag off): 56
  selected, 56 passed, none CONTENDED. No digest moved. An earlier run on cycle 1 (22:47): 43 passed.
- With the flag ON nothing is a digest: the flag is `sim: true`, so replays record it.
- New tests, all green: `test_squad_tactics` (12), `test_squad_steer` (2), `test_squad_lanes` (4),
  `test_squad_parry` (4), `test_city_cordon` (10), `tests/integration/test_quest1_squad_tactics` (1).
- Debt: `debt.mjs --check` ok; eight ledger lines from `--accept-regression` (hook lines past the soft
  cap in `enemy_pit.gd`, `arena_squad.gd`, `squad_mind.gd`; the dev folder `project/dev/n39_squad`, 518
  lines). `baseline.json` untouched.

## Takes (`C:\Users\kazda\kiro\gtai-masters\n39\squad\`, best first)

1. `02_before_after_wave3_s39.mp4` (19 s): wave 3 at seed 39, base | squad tactics on. Left one clump
   north-east of Rivet; right, runners down the kerbs, then cops on three sides.
2. `04_pair_wave3_5s.png`, `05_pair_wave3_7s.png`: the same two takes at 5 s and 7 s of the wave.
3. `03_on_s39_wave2-3.mp4`, `01_base_s39_wave2-3.mp4` (30 s each): the full frames.
Nothing of the police is filmed (the heat clip scene refuses lane flags and this slot's native DLL is
older than `native/`); the cordon rests on its probe table and ten unit tests.

## Calls for the owner

1. After a deflect the front of the wave holds its fire for 0.8 s and walks out of the guard's arc. It
   makes a parry read as a win and forces the shield to turn, and it is the main reason the wave fires a
   fifth fewer rounds. Recommendation: keep 0.8 s, play it, shorten to 0.5 s only if guarding feels free.
2. Runners: up to a third of the wave runs past Rivet with the gun low and does not fire until it
   arrives. Recommendation: keep (told, answerable, and it is the surround); if the street now feels
   soft, the fix is `--foe-run-gun` for runners, not hp.
3. Heat 3 in the city: up to four roadblocks an episode, 8 s apart, each with two cruisers and two cops.
   By car the probe met a block about every 22 s. Recommendation: play one chase; if it is a wall, drop
   to three blocks or 12 s, both one constant in `city_cordon.gd`.
4. Should the signature kinds join the ring (the riot wall turning to face a flanked Rivet, the SWAT
   pair taking opposite slots)? That is where the remaining queue is. Recommendation: yes, next, one
   kind a cycle, because each was tuned on its own night.

## Next

- The wave's entry: slots while it is still 20-30 m out, so it arrives already spread across the street.
- A wave-level rally point for broken members (everyone runs to one spot up the street, comes again
  together), instead of the regroup that failed.
- A last-seen search for the city guards and the quest's station guards (`guard_pursuit.gd` holds still
  when no route exists), measured in quest 1 rather than in the gauntlet.
- Film the cordon once the native DLLs are rebuilt.
