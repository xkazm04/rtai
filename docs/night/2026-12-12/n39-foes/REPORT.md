# n39 foes: REPORT (rounds 1 to 4; round 4 at the end)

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

## Round 4

The owner approved: keep the snapper's rule (first met in wave 6) and keep all four kinds until he
has played. Neither was tuned. Everything below is under the play line
`--n39=on --stance=on --warm-kills=on` unless a line says otherwise. Nobody has played it by hand.

### 1. The late reader's drop: the street changed, not the bot (nothing to fix)

- **Same bot, today's tree.** The round-3 reader, unchanged, over waves 1-5 on 20 seeds: **17 of
  20** pass wave 5 (round 3: 12, round 2: 16). Mean hp lost hardly moves (125 -> 127). The other
  lanes' round 3 has moved the street under it. Survival is a threshold on 20 seeds, and a few hp
  move it from 12 to 17.
- **The guard, measured** (an A/B against the same reader who backs off a close blow while still
  firing, round 2's answer; new lab answer `reader-backoff`, batch config `backoff`):

  | reader | past wave 5 | hp lost median (mean) | close-blow hp a run | guard up, ticks a run | shots held back, 20 runs |
  |---|---|---|---|---|---|
  | guards (as shipped) | 17 of 20 | 124 (127) | 4.0 | 24.7 (max 82) | 17 ticks |
  | backs off, firing | 16 of 20 | 143 (129) | 8.8 | 0 | 0 |

  Seed by seed: 7 worse, 7 better, 6 the same. The guard is up about 0.4 s a run. The bot almost
  never wanted to shoot then, because at arm's length it is swinging. The guard halves what the
  close blows cost. **It is neither the bot nor the game's no-fire-while-guarding rule.** The guard
  stays. A block of a rake, punch or swat pays a little, as a defence should.
  (`gtai-masters/n39/foes/r4_reader_guard_ab.txt`)

### 2. Their own sounds, and the snapper's armed jaw

- Before, every one of their cues was another kind's sample: the warden's hinge (leap), the thug's
  tines (rake), the shield's sheet metal (lob), the riot baton (swat) and the baton draw (snap).
- Now each kind has its own **tell** on the tick its first attack starts winding. Each is pitched
  to last about as long as the wind-up:
  - pouncer: a thin spring wind, 0.73 s;
  - winch: a motor winding the arm, 0.8 s;
  - lobber: a slow sling whirr;
  - snapper: the tongs' squeal as the neck coils, 0.78 s.
- Each kind also has its own **strikes**, two samples layered where one read thin:
  - leap: a push-off thump plus a spring pop;
  - hook: an air shot plus the cable paying out;
  - punch: a piston punch plus a low clank;
  - lob: a hollow knock;
  - swat: a dull swipe;
  - snap: a dry clack plus the jaw's high clap;
  - catch: a short punch plus the clap.
- **The snapper's armed jaw**: a dry ratchet tick every 0.4 s while the jaw is set and Rivet is
  inside its 6 m watch. It goes silent while the jaw re-cocks, so the silence says a roll is safe.
  It is your fallback for "they never learn why they were bitten", heard rather than painted on
  the floor.
- All of it comes from the existing library, by pitch and layer. No audio was generated.
  `test_new_foe_tells` holds: no sample another kind uses, and no cue of theirs within 0.15 pitch
  of any other cue on its sample.
- **Proof it fires:** the takes now carry sound (`foe_lab_take.mjs --audio`), and the lab's tally
  names the cues that played.
  - `r4_three_kinds_sound.mp4`: pounce tell 2 / leap 2, winch tell 2 / throw 2 / punch 2, lob tell 3 / lob 3.
  - `r4_snapper_pair_sound.mp4`: snap tell 3 / snap 3, armed tick 5, pounce tell 4 / leap 4.
- I cannot listen on this machine. Whether each sound reads as its kind is for your ear.

### 3. The register: 3 of 14 stages each, and what is left

- **audio now passes for all four** (2 -> 3 of 14). The stage only knew `StageAudio.shot_cue`, and
  their blows are not Shots. It now also reads `NewFoeSound.WEAPON_CUES`, the map the game plays
  from. `register.mjs --check`: 0 issues, 17 waivers.
- **Still open, honestly:**
  - **behaviour**: the movement signature is the squad's `FoeSigRow` system. These kinds move by
    their own brains, so a signature row would be a label that nothing runs.
  - **silhouette, dots, hit_react, deaths_by_type, react_matrix**: each needs scores from fresh
    judges. The tooling has no judge runner, and lanes spawn no sub-agents. The matrix capture
    (56 cells) has waited for its judges since round 3.
  - **sheets, facings, feet_scale**: these want two pitches. The cards have one.
  - **fatality**: no signature kill is drawn for them.
  - **ttk_band**: no damage tuning.
- The winch and the snapper stand where the other two do.

### 4. A reward tier for their kills: already paid, now read from the data

- They have paid their own tier since round 2: pouncer 2, the others 3, which is 2 / 4 / 4 / 4
  scrap through `run_economy.kill_value_by_tier`. The brief's "tier 1" predates that.
- The tiers were a copy in code. They are read from `enemies.json`'s `tier` now. Nothing pays
  differently, so it is no balance change.

### 5. The reader on the shared BotHand

- The reader asks the `BotHand` row of its `--bot` profile:
  - `sees` and `reacts` replace its own 10-20 ticks and 15 % misses;
  - `presses` comes before a roll or a guard (fumbles are counted);
  - `feel` runs once a tick (panic at low health).
- Under `--bot=average` he is now the shared average person: 16-26 ticks late, notices 70 % and
  fumbles 8 %. That makes him a slower, more forgetful reader than in rounds 2-3.
- **Six waves, 20 seeds, on the BotHand reader** (today's tree; rows in
  `gtai-masters/n39/foes/r4_waves_20_seeds.jsonl`):

  | config | survived 6 waves | died in wave | hp lost median (mean) | hp to the new kinds (mean) |
  |---|---|---|---|---|
  | off (`--new-foes=off`) | 14 of 20 | w3 1, w4 2, w5 3 | 124 (132) | 0 |
  | ignore (the game's bot) | 9 | w3 2, w5 4, w6 5 | 203 (200) | 80 |
  | reader (BotHand average, wary of the jaw) | 14 | w3 2, w5 2, w6 2 | 178 (170) | 50 |
  | reflex (the same, rolls near the jaw) | 12 | w3 2, w5 2, w6 4 | 179 (174) | 55 |

- **Answering still pays.** The reader loses less to the kinds than the ignoring bot on 14 of 20
  seeds (median 26 hp less). He survives as often as with the kinds off (14), though for about
  45 hp more.
- **By weapon** (ignore -> reader, hp a run): pounce 43.0 -> 27.6, haul punch 14.9 -> 6.4, lob
  5.8 -> 2.5, snapper catch 6.5 -> 1.6.
- **The snapper's question still shows.** The reflex reader gives it 17.1 hp a run against the
  wary reader's 10.8 (catches 13.9 against 1.6), and 4 reflex readers die in wave 6 against 2.

### The coordinator's note: "the foe lab spawns no enemies on int-n39"

- I merged int-n39 into the branch (`e45cfd7c3`). Every lab spawns and fights with
  `--n39=on --bot=average`. It was not another lane's change.
- The lab had **two silent traps of its own**:
  - with neither `--new-foes=on` nor `--n39=on`, the kinds are off;
  - with no `--bot`, the gauntlet's `human` profile waits for a person and no wave starts.
- Both printed a tally of zeros and exited 0. Fixed (`8a3d5a69f`): a named lab now refuses to run
  with its kinds off (exit 2, with the reason), and `--bot` defaults to `average`.

### Round 4 commits

| commit | what |
|---|---|
| `c15a289cb` | each kind's own tell and strike sounds, the snapper's armed tick, the reader's guard A/B and counters, the reader on BotHand, kill tiers from the data, the register's audio stage |
| `a8b9e1a20` | takes with sound (`--audio`), the tally names the cues that played |
| `e45cfd7c3` | merge of int-n39 (to check the lab on the merged state) |
| `8a3d5a69f` | the foe lab refuses with its kinds off; its bot defaults to average |
| (closing) | report, journal, masters |

### Shared edits (round 4)

| file | lines | why |
|---|---|---|
| `project/features/audio/stage_audio.gd` | 3 | the new kinds' tell sounds (`NewFoeTells`, render side) |
| `tools/enemy/sources.mjs`, `tools/enemy/stages.mjs` (+ test) | 9 + 2 | the register's audio stage reads `NewFoeSound.WEAPON_CUES` |
| `project/data/tables/audio_cues.json` | rows | their 8 strike rows changed, 9 new rows (4 tells, the armed tick, 4 layers) |
| `project/data/tables/enemy_register.json`, `docs/enemies/register.md` | synced | audio passes for the four |
| `tools/debt/accepted.jsonl` | 3 lines | the lab folder grew (834 -> 885 lines) |

New files: `project/features/combat/foes/new_foe_tells.gd`, `project/tests/unit/test_new_foe_tells.gd`, `project/tests/unit/test_new_foe_reader_hand.gd`.

### Gate (round 4)

- `node tools/lint/lint.mjs`: 23 of 23 checks pass. That was the commit hook's full lint on
  `8a3d5a69f`, and the closing commit runs it again.
- `node tools/tests/run_unit.mjs --changed=int-n39`: **7409 passed, 0 failed, 2 skipped**. It ran
  the whole suite, because the diff touches `stage_audio.gd` and the data tables.
- `node tools/tests/run_scenarios.mjs --changed=int-n39`: **45 passed**. With the flag off, no
  digest moved. The sounds are render-side, the kill tiers keep their values, and the lab is dev only.
- `node tools/enemy/register.mjs --check`: 0 issues, 17 waivers.
- Note: int-n39 moved again during the close (squad and ghosts round 4, `04137333f`). My branch
  holds int-n39 up to `9e5381050` (the rivet round-4 merge). The diff against the newer head
  therefore also shows their files, which are not mine.

### Images

None used in round 4 (0 of 8). Nothing on the list needed new art. The register's art stages want
a second pitch, and that is a card-system job, not one sheet.

### Still weak

- No one has heard the sounds. They fire, but whether the four read apart by ear is unproven.
  The armed tick is quiet (-15 dB, 14 m) and may drown in a wave's gunfire.
- The register stands at 3 of 14 for each kind. The rest need judges, a second pitch or a drawn kill.
- The BotHand reader makes all the numbers softer than in round 3. That is by design: the old
  reader was a sharper person than the shared average.
- With the kinds on, the reader survives as often as with them off but loses about 45 hp more a
  run. The kinds cost a late person something. Whether that is too much is for your play.

### Calls for the owner (round 4)

1. **Is the armed jaw's tick loud enough to learn from, and quiet enough to live with?** I
   recommend playing wave 6 with sound on. If you never notice the tick, raise its row's
   `gain_db` (-15) rather than add a floor mark.
2. (unchanged) Keep all four through your play, then cut the one you notice least.
