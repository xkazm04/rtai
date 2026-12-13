# n39 foes: REPORT (rounds 1, 2 and 3)

Four new street enemy kinds are in the gauntlet behind `--new-foes` (also on under `--n39=on`):
the **pouncer**, the **winch**, the **lobber** (round 1) and the **snapper** (built in round 2,
finished in round 3). Each has a generated card painted apart from the cast, a brain of its own,
attacks told by the body, answers to parry, guard, roll and sidestep, a place in the waves, unit
tests and filmed takes. Nobody has played any of this by hand: everything below comes from bots,
labs and takes I watched.

## Design note, and how the street plays now

- **Base.** Every existing street kind is answered by standing off and shooting, or by one
  sidestep with no follow-up. Nothing closed the distance suddenly, nothing moved Rivet against
  his will, nothing reached behind cover, and no street attack paid off a timed dodge or parry.
- **Chosen.** Machines that ask one question each, so their deaths are the robot type deaths that
  already exist. The fourth asks the one question the first three left open: a roll answers
  every one of them, and a late player falls back on the roll.
- **Now.** In the 20-seed mixed waves, a late player who answers the tells finishes six waves as
  often as with the kinds off. One who ignores them dies more often and sooner. The kinds are
  told apart from the cops and from each other at 32 px/m (white, yellow, green, black with bone
  teeth). Each arrives with the company its question needs.

| kind | the question | the tell (body only) | how a player answers | its answer to the obvious exploit |
|---|---|---|---|---|
| **pouncer** (4 hp, white, comes as a pair) | are you watching me? | folds down for 0.7 s; the springs tremble and a cream glint sits on its head once the aim locks (last 0.34 s) | step off the locked line (it skids past and lands open for 0.9 s); roll through it; parry it (thrown back, open for 1.6 s) | kiting: a hit while it circles provokes the leap, and it hops off the line of an incoming round; a rush meets a told rake; two of them leap 0.65 s apart from two sides |
| **winch** (8 hp, yellow, behind a melee line) | where are you standing? | hook arm wound back for 0.8 s (locked for the last 0.25 s) | sidestep or roll the throw (it stands reeling in for 0.9 s); parry the hook; once hooked, hit it to cut the cable, roll to slip it, or parry the punch | turtling: the hook takes a raised guard and the haul punch lands through it; it stands behind batons so the reel drags him into them; a rush meets a 3.6 punch that knocks him back 1.6 m |
| **lobber** (5 hp, green, with gunmen) | are you standing still? | sling arm swung back and down for 0.9 s, canister in the scoop | leave the spot in the 1 s the canister flies; roll the landing; parry it back onto the lobber | cover: the arc needs no line of sight and it lobs from behind a street prop; camping: a still Rivet is lobbed at sooner; a straight walk: it leads him |
| **snapper** (5 hp, black with bone teeth, beside a pair) | did you roll on reflex? | an open jaw means it is armed; the neck coils back for 0.75 s (locked for the last 0.4 s), then a clamp on lazy tongs shoots along the line | step off the strike or parry it; do not roll near an open jaw; kill it in the 1.4 s it re-cocks with the jaw shut | a roll begun inside 6 m while it is armed (under its tell or through its strike too) is followed and bitten on the tick the roll's safe frames end, then held for 0.7 s; a raised guard saves the hp, not the hold |

**The kind I would cut: the lobber.** The winch asks a question nothing else in the game asks
(where Rivet stands), and its wave is the one where ignoring a new kind kills. The pouncer pair
and the snapper ask the defence questions (a timed step, and a roll that has to be a decision)
and lean on each other. The rocket trooper already half asks the lobber's question. Its den
behind props works only while Rivet is busy elsewhere (out of sight on 10-36 % of its ticks), and
its canister costs the least either way (4.1 hp a run ignored, 1.0 answered). If a second had to
go, it would be the snapper: its question is only fair next to pouncers, and a person will need
time to learn the open jaw.

## What landed

Round 1 (merged into `int-n39`):

| commit | what the player gets |
|---|---|
| `369c7f6b5` | pouncer and winch: cards, brains, answers to parry / guard / roll / sidestep, their waves, the lab |
| `51feafeee` | the cards stand near Rivet's height (2.0 and 2.2 m) |
| `45024e29c` | their blows have sound; a parried pouncer is thrown back off Rivet; a thicker cable |
| `f7bc43ac7` | the lobber |
| `f94086553` | a cream glint marks the ticks an aim is locked; the kinds stay off the dev range with the flag off |
| `425f2b6d2` | the lobber leads a walking Rivet |
| `b2a61b2e7` | the freeze fix: the kinds no longer stall at a prop's face; a pouncer pair breaks a held guard |

Round 2:

| commit | what the player gets |
|---|---|
| `9efaa07e9` | painted apart (white, yellow, green); pouncers as a pair from two sides, the winch behind a melee line, the lobber behind a prop; their blows paced 0.65 s apart; the squad's slots no longer pull the winch and the lobber off their ground; the late-reading bot |
| `f136b7ecb` | walking up to a kind is not met by a blow at once (its close answer waits its reaction beat); the winch's rush punch costs a rake's 3.6 (the punch after a reel keeps the full blow) |
| `1cbeef17c` | the pouncer's leap can be answered by a late person: the aim locks 0.34 s before it |
| `09e195c79` | the lobber finds the street's real props; the kinds' blows have cues of their own; the reader blocks a blow at arm's length |
| `799921f6f` | the tell-stills stage passes for the three (every attack draws a pose of its own at 32 px/m) |

Round 3 (this session, finishing the round-2 plan):

| commit | what the player gets |
|---|---|
| `2c96084b3` | **the snapper**. Round 2 was cut off with it built but not committed (34 files). I read it against the design note, finished the batch tool's side, made the two missing `.uid` files, tested and committed it |
| `fcf0a7f3b` | a late person can step off the snapper's strike: lock 0.3 -> 0.4 s and the clamp 22 -> 15 m/s (lock to contact 28 -> 39 ticks); its arrival tick follows a Rivet who walks in; the reader stops walking into a coiled trap |
| `732441143` | the react matrix captures all four kinds on all 14 weapons; the snapper's tell passes the stills stage |
| (closing commit) | the 20-seed batch on the final build, masters, this report |

**Tried and reverted, or found wrong:**
- Round 1 changed one line to make the game's bot roll on the wind-ups. It rolled while the aim
  still followed and played worse, so I reverted it.
- Round 2 noted that the matrix stalled because the winch punched Rivet out of reach. That was
  wrong: the matrix holds every kind still. The real cause is that the electro baton's first
  contact on a machine only primes it, and the matrix primed only the two old machine kinds.
  One line fixes it.
- Round 3's first snapper lab showed its told strike landing 3 of 3 on the careful reader.
  A tick trace found the cause (he walked into the coil and was told a stale arrival tick); fixed
  in `fcf0a7f3b`.

Art: 9 of the lane's 16 generated images, with 4 provenance lines. Round 1 used a move sheet and
an attack sheet for each of the first three kinds. Round 2 used the snapper's move sheet and two
attack sheets; the first attack sheet turned the figure sideways in two facings and was rejected
(kept in `gtai-masters/n39/foes/art/`). The round-1 cards were repainted by a grade
(`tools/art/new_foe_grade.py`), not regenerated.

## Flag and one command

`--new-foes` (experiment, off by default, `sim: true`; on under `--n39=on`; an explicit
`--new-foes=off` wins). Add `--stance=on` for the parry answers.

- Play: the gauntlet with `--n39=on --stance=on`. Wave 2 brings the pouncer pair, wave 3 the
  winch, wave 4 the lobber, wave 6 the snapper beside a pair; from wave 7 two units come in turn,
  from wave 9 three.
- One kind against a scripted Rivet, headless, with one tally line:
  `node tools/dev/run.mjs foe_lab --lab=snapper_pair --answer=reader --seed=1 --n39=on --stance=on --bot=average`
  (`--lab=pouncer|pouncers|winch|lobber|snapper|snapper_pair|mixed|wave`,
  `--answer=ignore|dodge|roll|guard|parry|bot|reader|reader-parry|reader-reflex`).
- The waves on many seeds: `node tools/film/foe_lab_batch.mjs --out=<file.jsonl> --seeds=1-20 --waves=6 --configs=off,ignore,reader,reflex,parry`.
- Film: `node tools/film/foe_lab_take.mjs --out=<abs dir> --name=<stem> --seconds=24 -- <lab flags>`.

## Numbers

**Mixed waves 1-6 on 20 seeds, final build** (`--n39=on --stance=on`, the game's average bot,
greedy picks; 100 runs, 0 script errors; rows in `gtai-masters/n39/foes/r3_waves_20_seeds.jsonl`):

| config | survived | died in wave | hp lost median (mean) | hp to the new kinds (mean) | cues seen / answered / missed |
|---|---|---|---|---|---|
| off (`--new-foes=off`) | 10 of 20 | w3 1, w4 1, w5 8 | 136 (144) | 0 | - |
| ignore (the game's bot; reads none of their tells) | 6 | w3 5, w5 4, w6 5 | 178 (179) | 70 | - |
| reader (answers late, like a person; wary of the jaw) | 10 | w3 4, w5 4, w6 2 | 152 (156) | 35 | 326 / 264 / 50 |
| reflex (the same reader, but he rolls near the jaw) | 8 | w3 4, w5 4, w6 4 | 154 (161) | 38 | 314 / 252 / 46 |
| parry reader | 6 | w3 4, w5 5, w6 5 | 171 (173) | 44 | 307 / 240 / 43 |

- **Answering pays.** The reader loses less to the new kinds than the ignoring bot on 16 of 20
  seeds (median 29 hp less). By weapon, ignore -> reader, in hp a run: pounce 38.5 -> 24.3, haul
  punch 15.1 -> 0.5, canister 4.1 -> 1.0, the snapper's strike 6.0 -> 4.9, its catch 4.3 -> 1.9.
- **Ignoring them costs.** With the flag on, the ignoring bot loses more on 14 of 20 seeds
  (median +39 hp) and survives 6 times against 10 with the flag off.
- **The snapper's question shows, modestly.** It takes 10.6 hp a run from the reflex reader
  against 6.8 from the wary one, and the reflex reader dies twice as often in its wave (4 against 2).
- **The parry reader does no better than the bot overall.** Its guard is up while the wave's
  rounds are still coming in.

**Against round 2's batch.** Round 2 measured 16 reader survivors and 10 ignoring ones, but its
batch ran before its own last cycle (the lobber's den on real props, the reader's guard against
close blows). A reader run over waves 1-5 only (no snapper) has 12 survivors and puts the drop
before the snapper's wave: the extra deaths are in the winch's wave and the boss wave, with only
16 hp a run going to the kinds. The most likely cause is the reader's held guard (it cannot fire
while the guard is up). That is the bot's model of a person, not the game, so I did not chase it.

**Snapper lab** (one snapper and a pouncer pair, 40 s, 5 seeds): the snapper takes 54 hp in all
from the wary reader against 97 from the reflex one (1 catch against 8). Before `fcf0a7f3b` it took
32 hp from the wary reader on seed 3 alone (3 strikes of 3 landed); after, it takes 0 there.

**Round 1 lab** (one kind, seed 3, pistol, 40 s; a scripted Rivet): ignoring a lone pouncer
costs 54 hp, a winch 72, a lobber 57.5; answering costs 0 and kills each in its open windows.

## Register (item 4)

- All four kinds are `in_pipeline`, 2 of 14 stages each (data, tells).
- The react matrix now captures all 56 cells (14 weapons x 4 kinds, 64 px/m,
  `evidence/n39/foes/matrix/`). By eye, every hit flashes and moves the body, and every death is
  its weapon's robot type death. The three matrix stages still fail on their own terms: every
  cell needs a 0-3 score from a fresh judge, and a builder does not score its own kinds.
- Silhouette and dots need judges as well. Facings and sheets ask for two pitches (the cards have
  one). Fatality has no signature kill drawn for these kinds. TTK has no type rows (no damage
  tuning tonight).
- `register.mjs --check`: 0 issues, 17 waivers (unchanged).

## Shared edits

| file | lines | why |
|---|---|---|
| `project/features/combat/squad/arena_squad.gd` | 2 (r1) | `step` hands a new kind to its own brain |
| `project/features/combat/squad/squad_slots.gd` | 2 (r2) | only the pouncer takes a slot round Rivet; the winch and the lobber keep their own ground |
| `project/features/arena/arena_robot_rigs.gd` | 1 (r1) | the card stands in for the robot rig |
| `project/features/combat/kills/robot_deaths.gd` | 1 (r1) | the card's key, so the type deaths copy it |
| `project/features/gauntlet/gauntlet_composer.gd` | 1-2 | `compose` returns `NewFoeWaves.mix(...)` and kills pay the kinds' tier; with the flag off the roster is as composed |
| `project/features/audio/stage_audio.gd` | 6 (r1) | the kinds' strike cues |
| `project/dev/range/range_dummies.gd` | 2 (r1) | the kinds stand on the dev range only with the flag |
| `project/dev/fight_n33/matrix/matrix_take.gd` | 2 (r3) | the matrix primes the new machine kinds with the electro baton, as it primes the old ones |
| `project/data/tables/enemies.json`, `enemy_register.json`, `stance.json`, `gauntlet.json` (`roster_exclude`), `audio_cues.json`, `launch_flags.json` | rows | 4 archetypes, 8 weapons, 4 stance rows, 4 register rows, the kinds' cues, the flag |
| `tools/enemy/stages.test.mjs`, `tools/fight_n33/react_matrix.test.mjs`, `project/tests/unit/test_damage_factor_seam.gd`, `project/tests/unit/test_range_dummies.gd` | 1-4 each | they count the kinds in `enemies.json` (12 -> 16) |
| `tools/debt/accepted.jsonl` | lines | the lab folder the brief names, and the hook lines above |
| `evidence/n36/tells/tells.json` | 7 rows | the kinds' tell stills, merged into the stage's evidence |
| `docs/decisions.md`, `docs/enemies/register.md`, `steam/ai-provenance/2026-12.jsonl` | lines | decisions, the generated register page, provenance |

The lane's new files: `project/features/combat/foes/` (four brains, the base brain, card, marks,
neck, pace, ground, sound, strike, table, art), `project/features/gauntlet/new_foe_waves.gd`,
`project/data/tables/new_foes.json` and its schema, `project/dev/n39_foes/` (the lab, the reader,
the tell studio), `tools/art/new_foe_pack.py`, `tools/art/new_foe_grade.py`,
`tools/film/foe_lab_take.mjs` and `tools/film/foe_lab_batch.mjs` with their tests, and unit tests.

## Gate at the end

- `node tools/lint/lint.mjs`: 22 of 22 checks pass (the commit hook's full lint on the closing
  commit). Under the governor env, `tool-tests` shows 5 failures in `tools/lib/snapshot.test.mjs`
  (tooling lane): the env's `GTAI_SNAPSHOT_KEEP_MIN=15` leaks into that test's expectation, and it
  passes 8 of 8 without it. This is not a failure of this lane.
- `node tools/tests/run_unit.mjs --changed=main`: 7050 passed, 0 failed, 2 skipped. It ran the full
  suite because `launch_args.gd` is in the diff to main.
- `node tools/tests/run_scenarios.mjs --changed=main`: 63 passed; with the flag off no digest
  moved.
- `node tools/enemy/register.mjs --check`: 0 issues.

## Masters worth two minutes (`gtai-masters/n39/foes/`, best first)

1. `r3_snapper_reflex.mp4` then `r3_snapper_reader.mp4`: the same fight and seed. In the first,
   the reflex roll is followed and bitten twice. In the second, he steps off the coil and the
   clamp shuts on air.
2. `r3_still_snapper_coil_and_clamp.png`: the coil with the lock glint, then the lazy tongs
   shooting past him.
3. `r2_wave3_before_n39_off.mp4` | `r2_wave3_after_n39_on.mp4`: the winch is the one yellow body
   behind the riot cops.
4. `r2_winch_line_ignored.mp4`: reeled into the batons, 98 hp in 12 s.
5. `r2_pouncer_pair_dodge.mp4`: the pair from two sides, the glint, the skid past a sidestep.
6. `r3_wave6_snapper_n39_on.mp4`: the snapper in its gauntlet wave under everything else of
   `--n39=on`. It reads apart, but the wave is a 12 s crowd fight under the souls' answers.

## Calls for the owner

1. **Is the snapper's rule fair to learn?** A roll near an open jaw is punished, including a roll
   made to escape a pouncer's leap beside it. I recommend keeping it, first met in wave 6 with
   only the pair beside it, and watching one person play that wave. If they never work out why
   they were bitten, give the armed jaw a sound (a ratchet tick) rather than a floor mark.
2. **Cut one?** I would cut the lobber first (see above). My recommendation is to keep all four
   through your own play, then cut the one you notice least.
3. **Under `--stance`, every parryable blow costs three times its row** (the lab's `blow_k`): a
   pounce costs 18 and a bite 10.8 of 100. I did not tune it (doctrine). Whether that is right is
   a question for the stance lab, not for these kinds.

## What I would do next

- Have fresh judges score the four kinds' matrix cells (the capture is done), and run the
  silhouette and dot packs with judges. Those are the register stages that can still pass.
- Watch a person play waves 2-6 under `--n39=on --stance=on`. The reader bot is a model of a late
  player, not a player.
- Give the snapper's armed jaw an audible tick: a cue that tells without a mark on the floor.
