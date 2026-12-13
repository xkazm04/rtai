# n39 squad: REPORT (rounds 1 to 4; round 4 at the end)

Lane `squad`: enemy AI for the existing street kinds and the police. Branch `n39-squad`, worktree
`gtai-wt/n38-krump`. Flag `--squad-tactics=on` (also on under `--n39=on`; an explicit `=off` wins).
Nobody has played any of this by hand: every number below is a bot's, every picture a filmed bot run.
Round 3 (a Claude Opus 5.5 session, 2026-12-13 afternoon) finished round 2's list: the regroup now
comes on as a line, a turtle cover rule was built, measured and reverted, and the guard's search was
looked for in quest 1 and found never to happen in bot play.

## Design note in three lines

- Base: a gauntlet wave comes down one end of the street as ONE clump (foes on both sides of Rivet 9 %
  of the time), fires a quarter of its rounds through a mate's back, keeps feeding a raised guard, and
  never loses him, never falls back, never looks for him.
- Round 1: one group layer over the existing brains (`SquadTactics`): a slot round Rivet per member, no
  round with a mate on the line, an answer to a parry; `CityCordon` for the city police.
- Round 2: the wave's ARRIVAL (from two ends, down both kerbs), the kinds that keep their own ground,
  and decisions a player can watch: a fallback, a search, a ring that turns round a turtle.
- Round 3: the fallback's second half (the line it formed walks back at him as a line).

## How the street plays now against the base (`--n39=off` | `--n39=on`)

Base: a wave is a queue. Ten cops walk at Rivet from the block's far end, stay on that side of him until
they are dead, shoot through their own front row and into his guard.

Now: the front walks in down both kerbs with the middle open (the riot wall and the shield walk there),
and a third of its gunmen, three at most, run in from BEHIND him, gun low, out of view until they are
on screen. Five seconds into a wave he has cops on two or three sides; a gunman with a mate on its line
waits and steps off the line, and so do the SWAT pair (the holder hands the lane to its partner), the
planted gunner (its own side step) and the rocket trooper; after a deflect the front stops feeding the
guard. A Rivet who stands behind his guard has men behind him within five seconds and the ring of slots
turns round him. When half the wave is down the gunmen near him get an order (blue chevrons over four
heads at once): the token holder backs off firing, the rest run, they form one line 13 m back, and
(round 3) that line walks back at him as a line, gun up, the chevrons now pointing at him; the riot
wall holds the street meanwhile. A winch that has him on its cable is left to
it (every gun holds); while a lobber's canister flies the ring closes. In the city a guard that loses
sight of him walks to where it last saw him, looks at two more spots with a question hook over its
head, and only then hears him again; the heat-3 roadblock follows the chase and makes room for the
vehicles lane's hunting cruisers.

It is NOT harder on hp. The wave fires a quarter fewer rounds per armed tick (held fire, runners with
the gun low) and the bot loses 8 % less hp than on the base. It is harder to keep everyone in front.

## What landed

| commit | what the player gets |
|---|---|
| `682025a07` (r1) | slots round Rivet, runners, no round through a mate, the flag, the group gauge |
| `d91b54523` (r1) | the answer to a parry: the arc holds fire 0.8 s and steps out |
| `4426c9a27` (r1) | the city police as a unit: the roadblock follows the chase, is manned, cars close both ends |
| `76c5df140`, `dcb4f5839` (r1) | only members that go to a slot take one; the shield blocks no line; the per-kind gauge |
| `ff232024e` (r2) | `SquadEntry` + `SquadApproach` (two ends, both kerbs), `SquadSpin` (the turtle), `SquadAllies` (winch, lobber, pouncer), `SquadKinds` (every kind holds a blocked round and has a way off the line; the wall waits for the guns), `SquadRally` (the fallback), `SquadSight` + `GuardSearch` (the last seen spot); `arena_squad.gd` back under its cap |
| `8f247b458` (r2) | nobody is ordered to run past Rivet; the riot wall holds the street for the fallback; `SquadCar`; the parry answer behind one function (`SquadParry.parries`) |
| `ebadf1360` (r2) | the cordon makes room for the hunting cruisers; `chase_probe` reads both police systems in one chase |
| `f30aaf827` (r2) | the fallback and the search are drawn over the head (`SquadMarksView`); the entry keeps to streets; the prologue's staged squad takes no tactics |
| `bfb2ea150`, `9bc9bb46b` (r2) | the cordon slows for the hunting cruisers only while he drives; a sweeping turret skips the round that would go through a mate |
| `1d5510b70`, `71a11308b` (r3) | `SquadPush`: the fallback's line walks back at Rivet as a line (2 m/s, each keeps its place, gun up, stops 8 m off), chevrons pointing at him; the line forms with one straggler left out (before, one straggler ran the order out of time); a log line says how each fallback ended |
| `245d40c44` (r3) | `quest_search_probe`: reads the station guards' search through a bot-played quest 1 |

Tried and reverted, round 3:
- `SquadCover`, the turtle circled: round a Rivet who stands, a cover hold in an arc two mates already
  hold is let go, a peeker does not walk back into it, new cover only in an open arc. It fired 33 times
  in 12 turtle waves; foes on both sides while he stands 0.475 -> 0.462 (9 m), 0.860 -> 0.859 (19 m),
  idle 0.121 -> 0.140; on film the east front loosened from two knots into one column at the same
  bearings and nobody new went round him. Not better: reverted.

Tried and reverted or changed, round 2:
- Flankers that WALK in from behind: against a Rivet who runs at the front (the bot does, at up to
  6.75 m/s against a cop's 3.2) they trailed 15-25 m back and arrived as a second clump; and once inside
  13 m they took the west slots, so nobody from the front went round him: 9 m ring 0.173 -> 0.052. Kept
  only with a closing run and no slot until they are 9 m behind him.
- The kerb approach alone measured worse on four seeds (0.113 against 0.173); with the entry it measured
  better on eight (0.199 against 0.147). Kept together; the evidence for it alone is weak.
- The fallback's first version ordered every near gunman to one line; three cops 1-4 m EAST of him were
  sent to a line 13 m WEST and died running past him. Now nobody is ordered whose way back comes within
  3 m of him.
- A rocket trooper told to wait with a mate on its line stood (idle 0.19 -> 0.31); it now steps off.
- My first reading of the chase film ("the cordon holds the vehicles lane's cruisers off") was wrong;
  the probe showed the same gaps in both arms (see the police numbers).
Round 1's reverts stand: lanes for kinds with no way off the line (now solved another way), the regroup
behind unbroken mates, slots that avoid the own-ground kinds' bearings, an 18 m slot range.

## Flag and one command

`--squad-tactics=on` (row `squad_tactics`, lane `n39-squad`, experiment, default off, sim true); also on
under `--n39=on`; `--n39=on --squad-tactics=off` is the old squad and the old police.

    node tools/dev/run.mjs gauntlet --windowed -- --pick-view --seed=39 --n39=on

The numbers again: `node tools/dev/run.mjs project/dev/n39_squad/squad_gauge.tscn -- --seed=39
--bot=average --waves=5 --gauge-out=<abs json> [--n39=on] [--turtle[=stand] --rivet-floor=30]
[--gauge-trace]`; the police: `.../cordon_probe.tscn -- --out=<abs json> --mode=foot|car --seed=1`;
one chase with both police systems logged: `.../chase_probe.tscn --quit-after=2100 -- --car-reel=chase
--n39=on`.

## Numbers

The gauge (`project/dev/n39_squad/`, read-only, after every headless tick of the gauntlet, bot
`average`), eight seeds (39 2026 11 7 404 77 1234 555), five waves each. "Round 1" is round 1's final
code under its own flag on round 1's tree; the last three columns are the merged round-1 tree
(`int-n39`) with this lane's later work (round 2's final, round 3's final: the push).

| what | base (`--n39=off`) | round 1 | `--n39=on`, squad off | round 2 (`--n39=on`) | final, round 3 (`--n39=on`) |
|---|---|---|---|---|---|
| foe-ticks idle while Rivet is in clear sight | 0.095 | 0.073 | 0.087 | 0.069 | 0.079 |
| ... idle a full second or longer | 0.031 | 0.010 | 0.014 | 0.015 | 0.019 |
| sectors of 8 round him covered (3+ foes inside 9 m) | 2.72 | 3.09 | 2.72 | 2.87 | 2.86 |
| foes on both sides of him, inside 9 m | 0.087 | 0.172 | 0.100 | 0.169 | 0.153 |
| ... inside 14 m with a clear line (new in round 2) | 0.074 | - | 0.072 | 0.191 | 0.195 |
| ... inside 19 m, what is on screen (new in round 2) | 0.106 | - | 0.095 | 0.250 | 0.271 |
| armed ticks with a mate on the line | 0.246 | 0.207 | 0.237 | 0.172 | 0.191 |
| rounds fired through a mate | 0.266 | 0.088 | 0.262 | 0.046 | 0.044 |
| rounds into the guard within 0.8 s of a deflect | 120 / 193 | 5 / 142 | 126 / 177 | 8 / 155 | 7 / 157 |
| rounds per 100 armed ticks | 1.48 | 1.19 | 1.52 | 1.15 | 1.14 |
| Rivet hp lost (40 waves) | 1040 | 827 | 1087 | 955 | 993 |
| fallbacks / pushes (the line coming back) | - | - | - | 15 / - | 18 / 6 |

Round 3 against round 2 is within the runs' noise (the two arms part at the first fallback, and the
fallback count itself moved 15 -> 18); the push is there to be seen, not to move these numbers. How the
18 fallbacks ended (`fall back ends: N of M on the line`): 6 with a line that pushed, 7 with nobody
left on the line (the bot runs after the men who fall back and kills them on the way), 5 with one man.

Read honestly: the 9 m ring did NOT move in round 2 (0.172 -> 0.169). What moved is the ring at the
range the pistols actually stand off at and what the player has on screen (0.07 -> 0.19, 0.10 -> 0.25),
and the fire discipline (through a mate 0.088 -> 0.046). The fallback costs ring: before it, the same
code measured 0.199 inside 9 m; fifteen times in 40 waves the survivors left the ring for one line.
What the layer did in those 40 waves: 65 flankers sent, 15 fallbacks, 13 searches, guns held 193 ticks
for a winch's haul, the ring closed 4965 ticks (10 %) for a lobber, the riot wall waited 23 ticks.

The turtle (`--turtle=stand`: from the tick a wave is seen the bot stands behind its guard for 20 s;
three seeds, four waves, `--rivet-floor=30`), foes on both sides of him in those ticks:

| run | inside 9 m | 14 m | 19 m |
|---|---|---|---|
| base | 0.056 | - | - |
| `--n39=on`, squad off | 0.242 | - | - |
| `--n39=on`, round 1's slots | 0.260 | - | - |
| `--n39=on`, round 2 final | 0.475 | 0.681 | 0.860 |
| `--n39=on`, round 3 cover rule (reverted) | 0.462 | 0.664 | 0.859 |

Round 1's "0.84 against 0.59" came from one scripted take that was not kept; with a pilot for it the
base does not wrap a turtle in the street at all.

The late waves (14-wave runs, bot `expert`, `--rivet-floor=30`, seeds 5 7 11: 42 waves an arm), where
round 1 steered one foe-tick in six and the ring went down:

| what | base | `--n39=on`, squad off | `--n39=on` |
|---|---|---|---|
| both sides, 9 / 14 / 19 m | 0.106 / 0.110 / 0.107 | 0.182 / 0.165 / 0.161 | 0.224 / 0.254 / 0.286 |
| rounds through a mate, all kinds | 0.213 | 0.266 | 0.063 |
| ... SWAT pair / planted gunner / turret | 0.24 / 0.41 / 0.12 | 0.35 / 0.33 / 0.19 | 0.05 / 0.00 / 0.13 |
| idle: planted gunner / SWAT pair / rocket trooper / turret | 0.35 / 0.16 / 0.20 / 0.51 | 0.32 / 0.15 / 0.19 / 0.55 | 0.23 / 0.17 / 0.14 / 0.59 |
| rounds into the guard within 0.8 s of a deflect | 276 / 270 | 156 / 175 | 29 / 163 |
| rounds per 100 armed ticks | 1.97 | 1.96 | 1.52 |
| Rivet hp lost | 1646 | 1511 | 1477 |

After that table the turret got its own rule (a sweep skips the round that would go through a mate);
seed 5 alone, before -> after: the turret's rounds through a mate 0.21 -> 0.12, all kinds 0.10 -> 0.05.

The city police (`cordon_probe`: heat 3 forced, Rivet on the police probe's scripted route, 3 seeds x
90 s; the probe has no hunting cruisers in it):

| what | base, car | squad flag alone, car | `--n39=on`, car | base, foot | squad flag alone, foot | `--n39=on`, foot |
|---|---|---|---|---|---|---|
| roadblocks set | 2 (2 runs) | 12 | 12 | 2 | 10 | 9 |
| roadblocks Rivet ran into (within 12 m) | 2 | 11 | 12 | 0 | 7 | 5 |
| a cop sees him, % of the chase | 5.7 | 12.7 | 13.4 | 9.0 | 10.9 | 9.4 |
| a police car within 15 m, % | 6.0 | 15.6 | 17.0 | 7.4 | 15.8 | 12.2 |
| rounds fired at him / crossing him | 16 / 1 | 72 / 14 | 85 / 16 | 35 / 12 | 37 / 11 | 37 / 7 |

The base columns are round 1's. Under the umbrella the foot chase is a little thinner than with the
squad flag alone (the other lanes change the same street); by car it is the same unit.

One chase with both police systems (`chase_probe`, the vehicles lane's reel: heat 3, the sedan on its
autopilot round one block, 35 s): the two hunting cruisers trail 40-65 m behind the autopilot in both
arms, to the second the same until 24 s, so the cordon does not hold them off. The cordon set a block at
4 s (given up a second later: he turned off that road) and the next at 33 s: on a car that turns every
few seconds the junction search finds nothing ahead. The reel's hull numbers (the autopilot rams what
stands in its way): squad off 51 hp lost; cordon at round 1's pace 100; with the pace it now takes next
to the cruisers (a block given up 24 m past, the next after 14 s; only while he drives) 65.

The station guards' search in quest 1 (`quest_search_probe`, the quest's own bot and seed, 19308
ticks, 7002 guard-ticks): 0 searches with `--n39=on`, 0 with `--city-cover=on --quest1-places=on` as
well. The bot fights the dock in the open; a guard without a pursuit always sees. Only a hand that
hides will meet the search.

Not measured: the car scatter (no bot drives on a combat stage; unit tests only), the guard's search
(unit tests only, see above), anything a hand on the pad would feel.

## Shared edits

- `project/features/gauntlet/gauntlet_waves.gd` (+1): `SquadEntry.flank(wave, stage.arena)` after a
  wave's spawn batch. Nothing happens with the flag off (no tactics object).
- `project/boot/prologue/prologue_squad.gd` (+1): `pit.tactics = null` in `configure`: the prologue is a
  staged scene and stays as it was staged under `--n39=on`.
- `project/tests/unit/test_prologue_game.gd` (+6): the test for that line.
- `project/data/tables/launch_flags.json` (round 1: the flag row), `docs/decisions.md` (ten DECISION
  lines), `tools/debt/accepted.jsonl` (`debt.mjs --accept-regression`).
Inside my row the round-2 hooks into existing brains: `squad/arena_squad.gd` (211 -> 200 lines: the
member's dressing moved to `squad_enroll.gd`, `fallen()`, the morale count before the plan),
`squad/squad_mind.gd` (`velocity` split into `_panics` / `_led`, same arithmetic; the blind goal reads
`SquadSight.where`), `foe_sig_wall.gd` (1), `foe_sig_plant.gd` (5), `foe_sig_pair_leg.gd` (2),
`foe_turret.gd` (2), `foe_rocket.gd` (3), `foe_sig_charge.gd` (1), `foe_ordnance_view.gd` (1),
`foe_stun_view.gd` (a `px` helper), `combat/guard_brain.gd` (5), `police/city_cordon.gd`,
`police/city_roadblock.gd` (1). New files: `squad_enroll`, `squad_entry`, `squad_approach`,
`squad_spin`, `squad_allies`, `squad_kinds`, `squad_rally`, `squad_sight`, `squad_car`,
`squad_marks_view`, `combat/guard_search.gd`, ten test files, three dev files. Round 3: `squad_push.gd`
and its test, hooks in `squad_rally.gd` (still 200 lines), `squad_tactics.gd` (`busy`, the count),
`squad_marks_view.gd` (the push's chevrons); `dev/n39_squad/quest_search_probe`. No shared file outside
this lane's row was touched in round 3.

Seams with other lanes, as built:
- foes: their three kinds take no slot; the squad reads `WinchBrain.P_REEL` and the lobber's wind-up and
  canister (`NewFoes.BRAIN` meta on the mind); nothing of theirs is edited.
- ghosts: `SoulDread` still enters the squad's PANIC from its side (`SquadMind.motion`,
  `EnemyAgent.enter`, `walk_to`: unchanged names). Two members routed by a soul bring the regroup.
- rivet: "Rivet parried" is read in ONE function, `SquadParry.parries(arena)`; re-point it to the single
  definition of a perfect parry if the answer should be for those only.
- vehicles: `CarsN39.on()` is read by `CityCordon` (the pace next to the cruisers). A crew that gets out
  of a cruiser through `ArenaSquad.spawn_member` / `FoeArrivals` joins the layer one plan later
  (`test_squad_join`); officers the city sim spawns are the native sim's and are not steered by this lane.
- tooling: `tools/lib/snapshot.test.mjs` fails five tests whenever the governor env is loaded
  (`GTAI_SNAPSHOT_KEEP_MIN=15`); with that variable unset all eight pass. Lint and commits from this lane
  ran with it unset.

## Where the enemies still look stupid (honest)

- The 9 m ring is where round 1 left it (17 % of the time three or more are near). Gunmen stand off at
  9-14 m by design and cops in cover do not take slots, so "surrounded" now mostly means crossing fire
  from 10-19 m, not bodies round him. The fallback takes survivors out of the ring once a wave.
- Against a Rivet who runs at the front the men behind him trail; they matter when he holds or backs
  off. The bot never backs off, so only a hand will tell how often that is.
- The fallback reads weakly on film: four heads get chevrons and back off, and the bot runs after them;
  in 7 of 18 fallbacks every man ordered back died on the way. There is no shout and no hand signal (no
  pose art for it). When the line does form (6 of 18) it now walks back at him together with the
  chevrons turned toward him; at 33 px a metre four men 1.4 m apart read as a group advancing, not as a
  drilled line.
- The turret cannot move: it holds the start of a sweep and skips the rounds a mate stands in, still
  sends one round in eight through a mate (the mate walks into a round already on its way) and stands
  more than on the base (0.51 -> 0.59 of its ticks in sight).
- The riot wall's "wait for the guns" almost never fires (23 ticks in 40 waves): by the time the rank is
  5.5 m from him the guns have had him in range for seconds. Its second rule (hold the street during a
  fallback) fires once a wave when there is a wall.
- "The ring closes while a lobber's canister flies" is measured as ticks (10 % of the time) and nothing
  else; I could not see it in a film.
- A turtle is flanked but not circled: most of the front sits behind the block's barricades (sticky
  cover, n32) and a member in cover takes no slot. The ring that turns is the three or four that strafe.
  Round 3 tried pulling the cover holders out of the crowded arc: they came a few metres out of cover
  and stood at the same bearings (reverted). The fix is a slot plan that counts the hidden men in.
- The squad's search (13-15 in 40 waves) only happens when the last members are all behind props; in
  the open street it changes nothing. The station guard's search never happens in a bot-played quest 1
  (probe: 0 in 7002 guard-ticks); it is unfilmed and its numbers untuned.
- Runners still pass inside Rivet's reach in a 12.5 m street.
- The city's foot cops are the native sim's and still walk one by one at the last-seen point; on a
  route that turns every few seconds the cordon finds no junction ahead for half a minute.
- Entering a car is answered only on a stage with `--car-seat=on` (a flag the umbrella does not turn
  on), and only by getting out of the way. Nobody shoots the tyres. The first shot is not answered.

## Follow-up: the smoke's 42-66 ms hiccup at gauntlet tick 458

Not the squad's. It is the wave's first kill: the base decodes the death strips and cards on the main
thread on first use. Flag off, the same hiccup lands at the off arm's first kill (tick 402, 44.8 ms
game); the squad flag only moves the first kill to tick 458. With `--warm-kills=on` (`FightWarm`, off
by default) tick 458 falls from 65.1 to 14.8 ms of game time (wall 82.4 -> 30.2). Probe: `squad_gauge
--gauge-timing[=ms]` logs slow steps and kills; the windowed runs used `--hitch-log`. Journal: "Follow-up".

## Lint, unit, scenarios, digests

Round 3 close, on `245d40c44` (the last code commit of the night; 2026-12-13 afternoon):
- Lint: the commit hook of `245d40c44` ran the FULL lint (a path outside `project/` was staged): all 22
  checks pass over 3481 GDScript files. The governor env's `GTAI_SNAPSHOT_KEEP_MIN` was unset for it.
- Unit: `run_unit --changed=int-n39` fell through to the FULL suite (the director's `int-n39` has moved
  past this branch, and its diff names `features/bosses/brain/boss_crowd.gd`, which no test names), so
  the full suite ran once, unintended: 7081 passed, 0 failed, 2 skipped. Before it, the round-3 tests
  alone: `test_squad_push` (5), `test_squad_rally` (8), `test_squad_marks` and the cover/steer/join
  files, all green; the cut session's turret commit `9bc9bb46b` was checked at the start of round 3
  (`--changed=bfb2ea150`: 867 passed, 0 failed).
- Scenarios: `run_scenarios --changed=main` (flags off): 63 selected, 63 passed. No digest moved; with
  the flag on nothing is a digest (the flag is `sim: true`).
- Debt: `debt.mjs --check` ok in the hook; `squad_rally.gd` is at 200 lines; one accepted rise in round 3
  (`dev_loc`, the quest probe). `baseline.json` untouched.

Round 2 close, kept for the record. State of the last code commit, `bfb2ea150` (04:32):
- Lint: `node tools/lint/lint.mjs` in the pre-commit hook of every commit; the full lint with nothing
  cached ran at `ff232024e` (02:49): all 22 checks pass over 3473 GDScript files. Later commits passed
  the hook's lint (21 or 22 checks, the tool tests skipped when no tool file changed). Refused once each
  and fixed before they landed: a 46-line function (`SquadRally._order`, split), gdformat on three test
  files, a missing `.uid`, the `Ink` ratchet (the marks now go through `FoeStunView.px`).
- Unit: the FULL suite ran once, at 02:41 on the round's main code (`run_unit --changed` selects
  everything when a boot autoload is in the diff): 7064 passed, 1 failed, 2 skipped; the one failure
  was this lane's own new wall test and was fixed before the commit. It was not run again (round2.md).
  At the close, on `bfb2ea150`: `run_unit --select` over this lane's 19 test files, the tests of every
  kind it hooks (rocket, turret, plant, pair, wall, charge, shift, peek, station guards), the prologue,
  the souls' dread, the new foes and the quest 1 integration test with the flag on: 336 passed, 0
  failed, 0 skipped. No known failures remain (`test_city_cop_fire`, `test_city_police_run` pass).
- Scenarios: `run_scenarios --changed=main` at the close (04:43, flags off): 63 selected, 63 passed, none
  contended. No digest moved. With the flag ON nothing is a digest: the flag is `sim: true`.
- New tests in round 2, all green: `test_squad_allies` (4), `test_squad_entry` (7),
  `test_squad_approach` (8), `test_squad_kinds` (9), `test_squad_rally` (8), `test_squad_marks` (1),
  `test_squad_join` (2), `test_squad_car` (4), `test_guard_search` (7), one more in `test_city_cordon`
  and one in `test_prologue_game`.
- Debt: `debt.mjs --check` ok. `arena_squad.gd` is 200 lines (the open 203 -> 211 line is gone: trimmed,
  not accepted). Accepted in round 2: `gauntlet_waves.gd` 280 -> 281 (the hook), `squad_mind.gd` 239 ->
  256 (the `velocity` split), the dev gauge and the chase probe. `baseline.json` untouched.
- The gauge under `--n39=on` ran 100+ five-wave runs and three 14-wave runs tonight with no script error.

## Takes (`C:\Users\kazda\kiro\gtai-masters\n39\squad\`, `frames.json` has the order)

0. Round 3: `r3_01_push_wave2_s404.mp4` (7 s), `r3_02_push_sheet.png`: seed 404, wave 2, the fallback
   to the box on the north kerb, then the chevrons turn toward Rivet and the four walk back at him.
1. `r2_01_before_after_wave1_s39.mp4` (19 s): wave 1, the same seed and ticks, `--n39=off` | `--n39=on`.
   Left one clump east of Rivet; right both kerbs, three men from behind, cops on three sides at 6 s.
2. `r2_02_pair_wave1_6s.png`, `r2_03_pair_wave1_9s.png`: that take at 6 s and 9 s.
3. `r2_04_before_after_turtle_s39.mp4` (21 s), `r2_05_...png`: Rivet stands behind his guard.
4. `r2_06_fallback_wave1_s39.mp4` (8 s), `r2_09_fallback_marks.png`: the order to fall back.
5. `r2_07_chase_n39_roadblock.mp4` (9 s), `r2_08_...png`: a city chase under `--n39=on`: the roadblock.
6. Round 1: `02_before_after_wave3_s39.mp4`, its two stills, the full frames.

## Calls for the owner

1. **The fallback.** Once a wave the surviving gunmen near Rivet pull back 13 m together and, when the
   line forms, walk back at him as a line. It is the one thing here that gives the player a breath, and
   it costs ring. Against a Rivet who chases, the men who fall back often die on the way (7 of 18).
   Recommendation: play it; keep it if it reads as "they regroup", and then give it a tell of its own
   (a shout cue, a hand-signal pose from the art lane); cut it if it reads as "they run away and I
   chase them".
2. **Men from behind.** A third of a wave's gunmen, three at most, come up the street behind him, out of
   view until they are on screen, gun low while they run. Recommendation: keep. If being shot from behind
   feels unfair in play, the dial is `SquadEntry.MAX` (3) or the 9 m at which they stop running and raise
   the gun.
3. **Hold fire for the winch.** Every gun waits while a winch hauls him in. Fair, but it makes the winch
   a pause in the gunfire. Recommendation: keep for the haul only (it is: the punch is not covered).
4. **Lost guards.** A guard that loses him searches for up to 8 s and fires at nothing. In quest 1 that
   makes breaking the line of sight worth something. Recommendation: keep; if the dock fights get too
   easy shorten `GuardSearch.GIVE_UP_TICKS`, do not remove the search.
5. **Heat 3 next to the hunting cruisers**: a roadblock at most every 14 s, opened 24 m behind him.
   Recommendation: drive one chase; the two constants are in `city_cordon.gd`.
6. Round 1's calls stand (0.8 s hold after a deflect; runners; the signature kinds joining the ring).

## Next

- A tell for the fallback (a shout cue, a hand-signal pose): the chevrons carry it alone.
- A slot plan that counts the men in cover, so a turtle is circled and not only flanked (round 3's
  hook-level try failed; this is a change to `SquadSlots`' match).
- A scripted hide on quest 1's dock stage to film the guard's search and tune its three numbers.
- The native foot cops and the vehicles lane's cruiser crews (sim officers): they need brains, which
  is `native/`'s work, not a hook's.

## Round 4

A Claude Opus 5.5 session, 2026-12-13 18:10-20:15, on `int-n39` `79fecb14a`, working the owner's
verdict. Nobody has played any of this by hand; every number is the gauntlet bot's, every picture a
filmed bot run under the owner's play line (`--n39=on --stance=on --warm-kills=on`).

### Approved actions

1. **The fallback keeps its place and gets a tell of its own.** The cops are cast cards in the shipped
   view (walk, run, attack, strike, hit, fall rows; no signal row), so a rig-arm pose would not show.
   The tell is a posture plus a mark plus a sound, and the line waits for it. One cop calls the order
   (`SquadCall`): the ordered man farthest from Rivet stands for 0.5 s, turns his back on Rivet toward
   the way back, and holds his fire while his mates still face Rivet and fight. Blue "(( ))" sound arcs
   ripple over his head. A police yelp plays at him: two whoops cut from the existing siren take
   (`squad_yelp_01.wav`, no audio generated; cue `squad_call`, 0 dB). Only then does the line move. The
   push (the line coming back) opens the same way: its end man turns along the line and calls. Filmed:
   `r4_01_call_wave2_s39.mp4`, `r4_02_call_crop_sheet.png`. In the crop he aims at Rivet, the arcs come
   up, he turns his back, then wears chevrons and runs west. Before: four heads got chevrons in the same
   tick with nothing ahead of it.
2. Men from behind, holding fire for the winch, lost guards searching, the cordon's pace: kept, untouched.

### Weaknesses, worst first

3. **The turtle** (`SquadRing`). A cover holder within 16 m of a Rivet who has stood 0.8 s holds its
   bearing. The strafers are not offered the arc within 0.5 rad of it, and a holder takes no slot of its
   own (before, a hidden man who could see Rivet took a slot he never walked to). Both sides while he
   stands, 9 / 14 / 19 m: 0.421 / 0.678 / 0.921 -> **0.526 / 0.730 / 0.905** (round 2 final 0.475 /
   0.681 / 0.860). Two seeds rise and one falls (seed 7: 0.418 -> 0.347). The first version held arcs
   round a moving Rivet too, and pulled the ordinary 8-seed ring down (0.232 -> 0.198), so it now acts
   only while he stands. On film (`r4_04_turtle_ring_s39.mp4`) the east front still knots at the box at
   10 s; by 13-17 s the ring is looser and wider (north-west, west, south-west and an arc from north-east
   to south-east). A modest picture.
4. **The fallback where every man ordered back died running** (`SquadPick`). The man Rivet is on (inside
   4 m, or within 30 degrees of a run faster than 1.5 m/s) is not ordered back unless a mate stands
   between them. If fewer than three are free to go, the order waits. A man Rivet catches on the way back
   (within 7 m, same test) is let go of the order and turns to fight. The pick alone changed nothing (9
   of 22 fallbacks lost every man on the way). With the release: **1 of 19** (round 3: 7 of 18). In 8
   more the bot came at the men and all of them turned to fight, so "they run away and I chase them" now
   mostly reads as "the man I chase turns round". The push's tell matches the fallback's (the call).
5. **The turret and the riot wall: why.**
   - The turret: the gauge's "one round in eight" tested the line from the turret to Rivet, but a sweep
     fires along its barrel, 25 degrees either side of him. A new gauge column (`gauge_flight`: rounds
     whose flight crossed a living mate) shows turret rounds at 0.058 in the late waves, below pistols
     (0.099) and rifles (0.107). What is left everywhere is a mate who walks into a round already on its
     way. The sweep now skips the round a mate will walk into (his walk times the round's flight):
     0.058 -> **0.033**; the old reading 0.093 -> 0.055.
   - The same lead for every gun's lane check was measured and reverted (all guns 0.095 -> 0.100,
     rifles 0.107 -> 0.149).
   - The rocket is the gun that crosses a mate most (0.43 of 63 rounds). Untouched.
   - The riot wall waits only while no gun pins Rivet, and every gun that fired in the last second
     counts as pinning. A street wave's pistols have him in range seconds before the slow rank is 5.5 m
     off, so the wait almost never comes. Not a bug; unchanged.
6. **`--car-seat`** is not the game's car entry. In the city Rivet gets into the vehicles lane's cars
   through `VehicleService.try_enter` with no flag. `--car-seat` (w07, experiment) seats him in a combat
   stage's parked cars: quest 1's ghost cars, the powers pad, and the gauntlet's street cars, which exist
   only under `--street-cars=on` (the owner's pending call). Under `--n39=on` the gauntlet has no stage
   cars, so implying it changes nothing there and would open a seat in quest 1's ghost cars. **Not
   added to the umbrella**; it belongs with the street-cars decision (DECISION line).
7. **`BotHand`**: `--bot-hand=on` (row `bot_hand`, lane n39-squad, off, not under the umbrella) makes the
   gauntlet bot (`BotDefence`) read tells through the `BotHand` row named after its `--bot` profile
   (`BotDefenceHand`: reaction spread, fumbled roll, panic at low health). The gauge bot runs on it. Its
   effect is within the runs' scatter: the street's big wind-ups are few, and per-round dodges are not
   routed through the hand.

### Round 4 commits

| commit | what the player gets |
|---|---|
| `ff6a0ae6b` | one cop calls the fallback and the push: stands, turns his back, holds fire, shouts; the man Rivet is on stays and fights |
| `0c8592a1e` | a man the bot catches on the way back is let go of the order and turns to fight |
| `dd9604bdd` | the turret leads its sweep past a mate; the ring counts the men in cover; the gauge counts rounds through a mate in flight; `--bot-hand` |
| `624fecfb8` | the ring holds the cover men's arc only round a Rivet who stands |
| `01ea9f3c8` | the yelp at 0 dB so the farthest cop's call carries |

Tried and reverted in round 4: the lead for every gun's lane check (not better); the ring round a
moving Rivet (lowered the ordinary ring).

### The gauge, base -> round 3 -> round 4 (8 seeds x 5 waves, bot average)

| what | base (`--n39=off`) | round 3 | round 4 |
|---|---|---|---|
| foe-ticks idle while Rivet is in clear sight | 0.095 | 0.079 | 0.084 |
| ... idle a full second or longer | 0.031 | 0.019 | 0.010 |
| sectors of 8 covered (3+ foes inside 9 m) | 2.72 | 2.86 | 3.15 |
| foes on both sides of him, 9 / 14 / 19 m | 0.087 / 0.074 / 0.106 | 0.153 / 0.195 / 0.271 | 0.219 / 0.258 / 0.320 |
| armed ticks with a mate on the line | 0.246 | 0.191 | 0.184 |
| rounds fired through a mate (line to Rivet) | 0.266 | 0.044 | 0.040 |
| rounds into the guard within 0.8 s of a deflect | 120 / 193 | 7 / 157 | 10 / 173 |
| rounds per 100 armed ticks | 1.48 | 1.14 | 1.14 |
| Rivet hp lost | 1040 | 993 | 1029 |
| fallbacks / pushes / calls | - | 18 / 6 / - | 19 / 3 / 22 |
| fallbacks where every man ordered back died running | - | 7 of 18 | 1 of 19 |

The runs part ways at the first fallback, and repeated arms of the same code scatter by about 0.03 on
the ring. The ring's rise from round 3 is mostly the release (men who turn and fight stay round him).
Pushes fell 6 -> 3, because fewer lines form when the chased man stays. Also in `06_gauge_table.txt`.

### Shared edits (round 4)

- `project/features/audio/tell_cues.gd` (+2): `SquadShoutCue.step` from `foe_tells`. It does nothing
  with the flag off (no tactics).
- `project/features/gauntlet/bot/bot_defence.gd` (+11): the `BotDefenceHand` hooks, inert without
  `--bot-hand`. The new file `features/gauntlet/bot/bot_defence_hand.gd`.
- `project/data/tables/audio_cues.json` (the `squad_call` row), `project/assets/audio/sfx/squad_yelp_01.wav`,
  `project/data/tables/launch_flags.json` (`bot_hand`), `docs/decisions.md` (five lines),
  `tools/debt/accepted.jsonl` (the dev gauge's rise).
- In my row: `squad_rally.gd` (200 lines), `squad_push.gd`, `squad_tactics.gd`, `squad_marks_view.gd`,
  `squad_slots.gd` (200), `squad_lanes.gd`. New: `squad_call.gd`, `squad_pick.gd`, `squad_shout_cue.gd`,
  `squad_ring.gd`, `dev/n39_squad/gauge_flight.gd`. New tests: `test_squad_call` (7), `test_squad_ring`
  (2), `test_squad_lead` (1), `test_bot_defence_hand` (2).

### Status at the close

On `01ea9f3c8` (the last code commit), flags off unless named:
- Lint: `node tools/lint/lint.mjs`, all 23 checks pass over 3605 GDScript files.
- Unit: `run_unit --changed=int-n39` selected every test (the flag table's diff reaches them all):
  **7365 passed, 0 failed, 2 skipped**. The suite ran once; it was not meant to be the full suite.
- Scenarios: `run_scenarios --changed=int-n39`: **39 selected, 39 passed**. No digest moved (every
  round-4 change sits behind `--squad-tactics` / `--n39` / `--bot-hand`, all off).
- Debt: one accepted rise (`dev_loc`, the flight gauge); `squad_rally.gd` and `squad_slots.gd` at 200
  lines; `baseline.json` untouched.
- Nothing of mine is running. Raw AVIs deleted; `gtai-masters/n39/squad/` is 140 MB. The takes are
  `r4_01`-`r4_05` at the top of `frames.json`.

### Still weak

- The call reads on a crop. At full frame the arcs are small (about 40 px). The caller is the man
  farthest from Rivet, so he is often near the screen edge, and his yelp is the quietest sound in a gunfight.
- Fewer lines form now (3 pushes in 40 waves): the fallback more often ends with the chased man turning
  to fight. Whether that reads as "they regroup" needs a hand.
- The turtle's east front still knots at the barricades for the first seconds; the ring only loosens.
- Rockets cross a mate in flight 43 % of the time; pistols and rifles 10 %, from mates who walk into rounds.
- The riot wall's "wait for the guns" stays near silent by design.

### Next

- Give the rocket trooper the turret's lead (its round is the slowest), then measure that alone.
- A brighter or larger call mark at full frame, judged by a person at play speed.
