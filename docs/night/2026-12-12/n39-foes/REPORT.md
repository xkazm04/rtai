# n39 foes: REPORT

Three new street enemy kinds are in the gauntlet behind `--new-foes` (also on under `--n39=on`): the
pouncer, the winch and the lobber. Each has a generated card, its own brain, two body-told attacks,
answers to parry, guard, roll and sidestep, unit tests and filmed takes. All three are still
`in_pipeline` in the enemy register (1 of 14 stages each), and the game's own bot does not read
their tells (one attempt at that made it play worse and was reverted). Gate status is at the end.

## Design note, and how the street plays now

- **Base.** Filmed wave 4 (seed 3, average bot): Rivet stands in the lane and shoots; 6 hp lost in
  15 s and he never has to move. Every existing kind is answered by standing off and shooting, or
  by one sidestep with no follow-up.
- **Missing questions.** Nothing closed the distance suddenly (kiting was free), nothing moved
  Rivet against his will (position did not matter), nothing punished standing behind cover, and no
  street attack paid a timed dodge or parry with a window.
- **Chosen.** Three machines, one question each, so their deaths are the robot type deaths that
  already exist. Rejected: a shield-bearer and an elite duellist (the riot cop and the shield robot
  already ask those questions).

| kind | the question | the tell (body only) | how a player answers | its own answer to the obvious exploit |
|---|---|---|---|---|
| **pouncer** (4 hp) | are you watching me? | folds down for 0.7 s; its springs tremble and a cream glint sits on its head once the aim locks (last 0.22 s) | sidestep the locked line: it skids past and lands open for 0.9 s; roll through it; parry: thrown back, open 1.6 s | kiting: a hit while it circles provokes the leap, and it hops off the line of an incoming round (not while folded, in the air or landed); a rush meets a told rake |
| **winch** (8 hp) | where are you standing? | hook arm wound back for 0.8 s (locked for the last 0.25 s) | sidestep or roll the throw: it stands reeling its cable in for 0.9 s; parry the hook: open 1.6 s; once hooked, any hit on it cuts the cable, a roll slips it, or parry the punch on arrival | turtling: the hook takes a raised guard arm and the punch after a reel lands through a held guard; a rush meets a punch with 1.6 m of knockback |
| **lobber** (5 hp) | are you standing still? | long sling arm swung back and down for 0.9 s, canister in the scoop | change course or leave the spot in the 1 s the canister flies; roll the landing; parry it: it flies back and bursts on the lobber | cover: the arc needs no line of sight; camping: a Rivet still for 1 s is lobbed at after half the wait; walking a straight line: it leads him; a held guard does not stop a blast; a rush is swatted 2 m away |

Against the base: a scripted Rivet who ignores a lone pouncer loses 81 hp a minute, a lone winch
108, a lone lobber 86, and one who stands still under a lobber is dead in 38 s. One who answers
loses nothing and kills each in its open windows. In the real mixed waves the effect is smaller
(numbers below).

**If only one could ship I would ship the winch** and cut the other two: it is the only one whose
question nothing else in the game asks (where Rivet stands), and the one bot death it caused is
that question working (reeled into five riot cops). If two could ship I would cut the lobber: the
rocket trooper already makes Rivet leave a spot, even though it cannot reach behind cover.

## What landed

| commit | what the player gets |
|---|---|
| `369c7f6b5` | pouncer and winch: generated cards, brains, answers to parry / guard / roll / sidestep, a place in the gauntlet's waves under the flag, the lab entry |
| `51feafeee` | the cards stand near Rivet's height (2.0 m and 2.2 m; they drew at half his size) |
| `45024e29c` | their blows have sound (existing cues), a parried pouncer is thrown back off Rivet, a thicker cable |
| `f7bc43ac7` | the lobber; each kind is met alone first (waves 2, 3, 4) and together from wave 5 |
| `f94086553` | a cream glint on the body marks the ticks an aim is locked; the kinds stay off the dev range with the flag off |
| `425f2b6d2` | the lobber leads a walking Rivet (a straight walk was an answer: 3 hits of 9 -> 6 of 9) |
| `b2a61b2e7` | the new kinds no longer freeze at a prop's face; a pair of pouncers breaks a held guard |

Fixed after the lab showed them: a lone pouncer never reached a Rivet with a pistol (now the hop);
a held guard was a free answer to both; a dead zone between the winch's punch and its shortest
throw; a parried pouncer stood inside Rivet.

**The freeze (found at 00:45 by measuring a claim of my own).** I had written that two pouncers
beat a held guard. The lab said they made 2 leaps in 40 s and then stood still. Cause: my kinds
tested each step against the route map's lines, which carry a margin; the stage pushes a body to a
prop's face, inside that margin, and from there every step was refused. They now test the stage's
own boxes and never refuse a step outright. Same lab, before -> after: 2 leaps and 0 hp lost ->
36 leaps, 8 hits, 48 hp lost. Any run before that commit could have held a frozen kind; the lab
table below is from after it.

**Tried and reverted:** one line in `BotArenaFoe` that made the game's bot treat the new wind-ups
as tells to roll from. Same three seeds, flag on: 132 -> 162 hp lost, dies in wave 3 both, survives
6 waves -> dies in wave 5. It rolls while the aim still follows. Reverted; the result stands.

Art: 6 generated images of the cap of 16 (a move sheet and an attack sheet per kind), all six kept
first try, no rejects; packed by `tools/art/new_foe_pack.py`; three provenance lines.

## Flag and one command

`--new-foes` (experiment, default off, sim true; on under `--n39=on`, an explicit `--new-foes=off`
wins). Add `--stance=on` for the parry answers.

- Play: the gauntlet with `--new-foes=on --stance=on` (wave 2 a pouncer, 3 a winch, 4 a lobber).
- One kind against a scripted Rivet, headless, one tally line:
  `node tools/dev/run.mjs foe_lab --lab=winch --answer=dodge --fire=punish --seed=3 --bot=average --start-loadout=pistol`
  (`--lab=pouncer|pouncers|winch|lobber|mixed|wave`, `--answer=ignore|dodge|roll|guard|parry|bot`).
- Film: `node tools/film/foe_lab_take.mjs --out=<abs dir> --name=<stem> --seconds=14 -- <lab flags>`.

## Numbers

Lab, seed 3, pistol, 40 s, Rivet attacks only a kind that is open (one seed each: an indication).
Cells are hp lost.

| kind | ignores it | sidestep / leave | roll | holds the guard up | parries (`--stance=on`) |
|---|---|---|---|---|---|
| pouncer | 54 (9 hits of 9 leaps) | 0, 4 kills | 0, 3 kills | 0, and 0 kills: a stalemate | 0, 7 kills |
| two pouncers | 30 (5 hits of 14 leaps) | 12 (2 hits of 18), 4 kills | not run | 48 (8 hits of 36 leaps) | not run |
| winch | 72 (9 of 9 hooks; 4.0 s on the hook) | 0, 2 kills | 0, 2 kills | 72 | 0, 3 kills |
| lobber | 57.5 walking in (6 hits of 9 lobs) | 0, 3 kills | 0, 3 kills | 100: dead at 37.9 s | 0, 7 kills |

Baseline -> final for the fixes: a lone pouncer against a pistol, 0 tells and 7 dead in 30 s ->
9 leaps in 40 s; hp lost holding the guard up against the winch, 0 -> 72; hp lost walking at the
lobber, 28.6 -> 57.5.

The game's own average bot, 6 waves, greedy picks, flag off -> on at the final build (three seeds;
the bot does not read the new tells): seed 1 138 -> 100 hp lost, both survive; seed 2 dies in wave
6 -> dies in wave 3 (85 hp in the wave with the first winch and five riot cops); seed 3 159 -> 203,
both survive. No clear direction over three seeds: in a mixed wave one new kind among a dozen cops
changes little for a player who is already shooting everything. The lab is where the questions
show.

## Shared edits

| file | lines | why |
|---|---|---|
| `project/features/combat/squad/arena_squad.gd` | 2 | `step` hands a new kind to its own brain |
| `project/features/arena/arena_robot_rigs.gd` | 1 | the card stands in for the robot rig |
| `project/features/combat/kills/robot_deaths.gd` | 1 | the card's key, so the type deaths copy it |
| `project/features/gauntlet/gauntlet_composer.gd` | 1 | `compose` returns `NewFoeWaves.mix(...)`; flag off = the roster as composed |
| `project/features/audio/stage_audio.gd` | 6 | the new kinds' strike cues |
| `project/dev/range/range_dummies.gd` | 2 | the new kinds stand on the dev range only with the flag |
| `project/data/tables/enemies.json`, `enemy_register.json`, `stance.json`, `gauntlet.json` (`roster_exclude`), `launch_flags.json` | rows | 3 archetypes, 6 weapons, 3 stance rows, 3 register rows, the flag |
| `tools/enemy/stages.test.mjs`, `tools/fight_n33/react_matrix.test.mjs`, `project/tests/unit/test_damage_factor_seam.gd`, `project/tests/unit/test_range_dummies.gd` | 1-4 each | they count the kinds of `enemies.json` (12 -> 15) |
| `tools/debt/accepted.jsonl` | 6 | the dev folder the brief names, 2 lines in `arena_squad.gd`, 2 in the range |
| `docs/decisions.md`, `docs/enemies/register.md`, `steam/ai-provenance/2026-12.jsonl` | lines | 8 decisions, the generated register page, 3 provenance lines |

New files: `project/features/combat/foes/` (three brains, the base brain, card, marks, sound, strike,
table, art), `project/features/gauntlet/new_foe_waves.gd`, `project/data/tables/new_foes.json` and
its schema, `project/dev/n39_foes/` (the lab), `tools/art/new_foe_pack.py`,
`tools/film/foe_lab_take.mjs` and its test, five unit test files.

With the flag off the game is the base except that the tables hold the new rows. No wave spawns
them: they are in `roster_exclude` and `in_pipeline`.

## Digests and gate

- **Digests:** none moved. `node tools/tests/run_scenarios.mjs --changed=main` on the three-kind
  tree, flag off: 49 of 49 pass (and 47 of 47 on the two-kind tree before it). The two commits
  after that run touch only the new kinds' own card, marks and brains, the dev range and the lab;
  none of that code runs with the flag off, and the scenarios were not run again after them.
- **Unit:** `node tools/tests/run_unit.mjs --changed=main` at `425f2b6d2`: 2265 passed, 0 failed;
  again on the final code (`b2a61b2e7`): 2265 passed, 0 failed. (The same run at `f7bc43ac7` had 2 failures, both mine:
  `test_damage_factor_seam` and `test_range_dummies` count the kinds of `enemies.json`; fixed in
  `f94086553`.) The lane-wide known failures (`test_city_cop_fire`, two in
  `test_city_police_run`) were not in the changed set. The full suite was not run.
- **Lint:** `node tools/lint/lint.mjs`: all 22 checks pass (the commit hook's full run at
  `f94086553`; 22 of 22 again on the staged files of `425f2b6d2` and `b2a61b2e7`).
- **Debt:** six accepted rises in `tools/debt/accepted.jsonl` (the dev lab folder and its name,
  two lines in `arena_squad.gd`, two in the dev range); `baseline.json` untouched.
- **Register:** `node tools/enemy/register.mjs --check` exits 0 with 0 issues; the three kinds are
  `in_pipeline` with 1 of 14 stages passing (data), the waivers stay at 17.

## Takes worth two minutes (`C:\Users\kazda\kiro\gtai-masters\n39\foes\`, best first)

The per-kind takes and the wave 4 pair were filmed on `425f2b6d2`, one commit before the freeze
fix; the mixed fight on the final code. In the contact sheets I looked at (every per-kind take and
the mixed fight) no kind stands frozen.

1. `pouncer_parry.mp4`: fold, glint, leap, parry, thrown back, killed (9 s).
2. `winch_dodge_punish.mp4`: arm back, hook thrown past Rivet, shot while it reels the cable in.
3. `lobber_parry_back.mp4`: a canister batted back onto the lobber.
4. `mixed_three_kinds.mp4`: the game's bot against all three and three cops (28 s, filmed on the
   final code; it takes 3 hits for 3.6 hp and kills all three by 21 s).
5. `wave4_before.mp4` | `wave4_after.mp4`: the same seed and bot, flag off | on.
6. `winch_ignored.mp4`: what ignoring it costs. Then `pouncer_dodge_punish`, `winch_parry`,
   `lobber_leave_punish`, and `still_three_kinds_poses.png` for the cards.

## Calls for the owner

1. **Which kinds ship.** I recommend the winch first, the pouncer second, and the lobber only
   beside shooters that make cover attractive.
2. **Parry on the street.** The best answers to all three need `--stance=on`. I recommend playing
   them with it on, and deciding the street's parry on that.
3. **A held guard against one pouncer is a stalemate** (no damage either way, and he cannot
   attack). I recommend leaving it: a pair breaks the guard (48 hp lost in 40 s in the lab).
4. **Their look in game.** The print look pulls the three palettes into neighbouring olive-greys;
   on the sheets they are bone-cream, chocolate and mustard. I recommend a brighter pass on the
   three cards before they ship, judged at 32 px/m.
5. **Damage beside the cast** (pounce 6, punch 8, canister 10 at its centre; the claw is 3.6, the
   shield's slab 28). I recommend keeping them low until Rivet's final weapons are known.
6. **Where they appear.** Alone in waves 2, 3 and 4, together from wave 5, at most 5 a wave. I
   recommend that order. Quest 1 does not field them.

## What I would do next

- A bot answer that waits for the lock (the lab's scripted Rivet does), then the mixed waves on
  20 seeds instead of 3.
- Take the kinds through the register: movement signature, tell stills, silhouette and dot
  judges, the react matrix, sounds of their own.
- A pouncer pair that leaps from two sides of the guard arc; a reward tier for their kills (they
  pay as tier 1 today).

Smoke test for the morning: the gauntlet with `--n39=on --stance=on --squad-reads=on` (seed 4, bot,
5 waves) and the mixed lab with the same flags ran with 0 script errors on this branch.

## Where it is still mediocre

Mixed waves at 32 px/m: the kinds are small and dark among a dozen cops, and one of them changes
little there. Their blows reuse other kinds' sounds. Nothing but the data stage of the pipeline is
passed. The bot numbers are three seeds.
