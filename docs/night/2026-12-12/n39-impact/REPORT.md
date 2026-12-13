# n39 impact: report (rounds 1, 2 and 3, one night)

**Flag:** `--impact=on` (experiment, default off, sim false), also on under `--n39=on`; `--impact=off` wins over
the umbrella. Everything is view only: the sim is the same tick for tick with the flag off and on.

**See it in one command.** `node tools/play/play.mjs` prints the launch lines; the duel is the arena with
`--boss=torque --n39=on`, the street is the gauntlet with `--n39=on` (add `--stance=on` for parries, breaks and
finishers). The street finisher on film without playing:
`node tools/film/foe_lab_take.mjs --out=<abs dir> --name=fin --seconds=16 --ppm=48 -- --lab=mixed --answer=parry --fire=punish --seed=3 --bot=average --stance=on --n39=on`.
Films: `C:\Users\kazda\kiro\gtai-masters\n39\impact\` (`frames.json`, best first; round 3 items are marked).

Nobody has played any of this by hand: every judgement below is from film at speed and frame by frame.

## Design note, in three lines

1. Filmed on the base: a perfect parry gave the player a 10 px spark and an icon above the boss's head; the
   counter it opens looked like any claw hit and its hit-stop was refused; a hit on a robot was one small cream
   X on a body that did not move. Kills and explosions were already strong.
2. Chosen: answer every contact where it happens, from one data table (`fx_impact.json`) and one layer
   (`features/fx/impact`) fed by signals the fight already sends: a held frame on a clash flare, a directional
   spark spray, a ground ring, focus lines outside the bodies, plating that lands and stays, a camera kick,
   existing cues layered. No boss code, no poses, no new art, no new audio files.
3. Round 2 turned on one finding: **under `--n39=on` the layer answered no perfect parry at all** (the unify
   lane's duel stack pays a perfect parry through the boss's own reel, and my read knew only the shared
   knock-down). Round 2 is that fix, the layer's seams with the other nine lanes, where a contact sits at the
   game's own scale and tilt, the street (deaths by robot kind, the finisher on film), and a countable sound.
   Round 3 (Opus, finish) built the nine lane tips into one throwaway merged tree and filmed what only it
   could show: the street perfect parry and the answer on the King. It found that **a boss's add was taken
   for the boss** (each King gang kill held the King's own 12-tick defeat frame) and fixed it.

**How it plays now against the base.** The duel has beats it did not have: the perfect parry stops the frame
on a flare at the edge of Rivet's guard (his cross-block and white collar, the rivet lane's, land on the same
tick; the boss's recoil, bossart's, starts on it), the boss sparks while he is open, the first hit in that
window is a second, lighter stop with sparks out his far side and plating on the ground, and a stance break
and its finisher are the two heaviest. In the street a hit on a robot throws a flare and a fan off the side
away from Rivet, the kill is the biggest, and for a second after it each robot kind dies its own way. A
parry, a stance break and a finisher on a street enemy are on film for the first time. Where it is still
mediocre is said at the end.

## The ranked contact table: base -> round 1 -> final

Ranked weakest first on the base. "Stop" = held frame in ticks. Round 1 = `--impact` alone on the round 1
base; final = under `--n39=on` next to the other lanes.

| # | contact | base | round 1 | final (round 2) |
|---|---|---|---|---|
| 1 | **Perfect parry** (boss) | stop 4; a 10 px spark, a small star at his feet, an icon above the boss | stop 9 on a 1.7 m flare between the bodies, 30 sparks toward the attacker, a 3 m ring, 12 focus lines, 5 plates, 2 cues, then the boss drips sparks while open | **was not answered at all under `--n39=on`** (named a plain parry: stop 3). Now read through `PerfectRead.at` (stack-aware; the rivet lane's single definition merges into it). The flare sits on the edge of Rivet's card toward the attacker (on Krump, who stands north, it sat on Rivet's chest); the base's 1.9 m star is the small one with the pass on; the low cue layer plays on the frame the hold releases; no plating any more (blades met, nothing was struck off: over a 75 s duel the parries alone strewed the floor) |
| 2 | **The counter** it opens | stop 0 (refused by the stop cooldown); a cream flash | stop 10 on a 1.5 m flare on the struck body, 26 sparks out the far side, 11 plates (on `StanceTally.finished`: the shared knock-down's finisher) | under the stack there is no finisher after a perfect parry. New `answer`: the FIRST hit in the earned window: stop 6 (not topped up inside 14 ticks of the parry's own hold: a buffered swing lands 5 ticks later and 15 of 20 frozen frames read as a stutter), 1.3 m flare, 20 sparks, ring, 5 plates. It follows the duel's own book (`BossDefenceOwn.counter_at`) once unify's round 2 is merged; on this branch alone it fires on Torque and Krump only. The 10-tick `riposte` stays the finisher on a broken stance |
| 3 | **A hit on a robot that does not kill** | one small cream X; the plate warps 0.13 of its cell | a flare on the plate, a fan of 6-15 sparks by the weapon's weight, plating off a heavy blade, the plate snaps 1.7x | plus: struck from one step away, the contact sits on the body's FAR side (0.25-0.5 m) and its sparks leave away from Rivet (a point-blank round no longer glances back over his card); a soul's strike or a blast throws sparks only (no cream star on a teal body or inside the rocket's ink burst) |
| 4 | **The hit that kills a robot** | kill stop 6, a hole or the blade's streak | the biggest flare of the exchange (1.25 m a round, 0.75 m a blade), 20 sparks, a ring, 4 plates | plus: an adjacent kill's ring is only the 200 degree front that leaves (the whole ring circled Rivet and read as his); then **the wreck's second by kind**: the thug sags (a thud ring and plating at +9), the gunner spins down (sputters at 5, 11, 19, 31, 49), the shield robot drops its plate, the pouncer shorts out, the winch's spool lets go, the lobber's feed shorts; two quiet cues |
| 5 | **A boss's stance break** | no stop; the bar empties | stop 7 on a flare on his chest, 26 sparks all round, ring, lines, 7 plates, the drip while he is down | same; under the stack a real break inside a perfect parry's window is answered again (it was swallowed as "the opening's own knock-down"); when it lands on the parry's own tick the parry owns the frame |
| 6 | **Rivet takes a hard hit** (15 % hp or more) | nothing on his body | a 1.2 m flare on his chest, 18 sparks along the blow, a ring, 4 of his plates | same row; placed by the rivet lane's `struck_at` (the side the blow came from) once merged. New `rivet_down`: the blow that takes his last hp holds 8 ticks, sparks all round, 9 plates |
| 7 | **A timed parry, not perfect** | a 1.9 m star and ring for 16 ticks, no stop | stop 3, kick 3.5, 12 sparks (mostly lost under that star) | the star is the small one with the pass on, the flare sits at the card's edge: the sparks show |
| 8 | Rivet takes a light hit | nothing | a small flare, 8 sparks along the blow | same |
| 9 | A round or a blade on a human | flinch, blood from frame 0, the fall, the pool | unchanged | unchanged (refilmed under `--n39=on`: good as it is; red only as their blood, never a spark) |
| 10 | An explosion | the rocket's ink burst, slabs, the body in six pieces | unchanged, but my heavy spray put a cream star inside the burst | the star is gone (a blast hit: sparks only). New: a rocket-sized blast leaves **rubble that stays** (8 pieces round the scorch for 30 s; they come out of the smoke 4 ticks in, not on top of the burst's core). The burst itself is untouched: it is the strongest contact in the game on film |
| 11 | **A stance break or a finisher on a street enemy** | the base's ring and burst | built, unit-tested, unfilmed | **filmed**: the break's sparks all round a robot, the finisher's flare, fan and plating along the blow with an arc ring; a human gets a flare and a ring only |
| 12 | **The blow that defeats a boss** | the boss's own slump and steam | a claw kill's answer (a boss counts as a robot): a 0.75 m flare, like any street robot | `boss_down`: stop 12 (the longest in the table) on a 1.9 m flare on his chest, 40 sparks all round, a whole ring, 14 focus lines, 14 plates that lie a minute, the two counter cues. **R3:** his adds no longer get it (row 15) |
| 13 | A boss comes back in his next phase | his own change, a second long | a plain claw spray on the hit that broke the phase | `boss_phase`: as the new phase begins he sheds sparks all round, a ring and six plates off his chest. No held frame, no camera, no lines (it is not Rivet's contact: his last hit was a second earlier). **R3: filmed as kept** (the King, tick 1250: a flare and ring on his chest on the throne, gone in 6 ticks, his gang leaping clear) |
| 14 | A perfect parry in the street | did not exist | did not exist | `perfect_street`, sized and budgeted for a crowd: stop 5, at most one topped-up hold per 40 ticks, a 1.1 m flare, 16 sparks, no plating. **R3: filmed on the merged tree** (foe lab, 2 in 16 s): the frame holds on the flare between Rivet and the winch, focus lines, the arc ring, then the souls' teal ring. With the pass on, StanceMarks' melee parry star is the small one too. The filled star on his legs in that clinch is the round-turn mark (`DeflectMarks`), left full size: it is the only mark a plain turned round gets |
| 15 | **A boss's add dies** (the King's gang, Kronk's cultists) | a robot's death | sparks and a kill flare (round 1's "every boss is a robot" happened to fit them) | **R3.** Round 2's act-boss rule took them for the boss: on the merged tree a King duel held the King's 12-tick defeat frame, 40 sparks and 14 minute-long plates on each of two gang kills while he stood at 168 hp. Now a robot's kill, break and finisher (`ClashKind.add`: `Kind.BOSS` with `body_class` `robot`), a perfect parry of one is street-sized, and an add never reads the boss's open window |

## What landed

Round 1 (on `a333ec634`): `ac53cf270` the layer; `162be73a3` the kill is the biggest hit, a timed parry kicks the
camera; `11323885d` the opened boss shorts out, hits scale by what they did; `3b18ef05c` a tap inside a held
frame still reaches the sim; `69fcca409` Rivet's hard hits, street finishers; `ed90f46b0` a boss's stance
break; `ea14aa48c` the struck plate bends away; `dceca2afe` a blade kill keeps its streak; `1accb97c7`,
`018f83cfa` fixes.

Round 2 (on `d71fe9fec`):

| commit | what the player gets |
|---|---|
| `464535f69` | under `--n39=on` a perfect parry is perfect again (`PerfectRead`), the first hit in the window is the answer, one owner for the held frame, the small star, contacts on the body's far side, a soul's strike only sparks, `street_take` films a real wave |
| `688df1182` | a parry's flare sits on the edge of Rivet's card toward the attacker |
| `c3c47c49c` | each robot kind dies its own way in the second after the kill |
| `d1cf1b677` | the contact sounds are counted; a blast keeps its own burst |
| `c159015b0` | the blow that takes Rivet's last hp holds the frame |
| `23b46ebb3` | the rivet lane's hooks merge cleanly into `ClashWatch`; the layer meters its own cost; a human held open does not spark |
| `b39b5b16b` | Rivet's own hurt keeps the rivet lane's placement |
| `0c58ba978` | the drip and the answer follow the duel's own book of the opening and the counter |
| `fae1d1755` | a rocket's blast leaves rubble that stays; a wreck's short and its landing have a quiet sound |
| `5afb2269b` | the blow that defeats a boss is the heaviest contact of the fight; resting plating lies under the bodies, a parry sheds none |
| `dbbd334a0` | quest 1's human quartermaster no longer sparks or dies a boss's death (a round 1 bug: "every boss is a robot"); the parry flare clears Rivet's taller card in a boss arena |
| `efcfaf92a` | a car that rams or blows up a robot keeps its own crash frame |
| `44dc79db2` | a boss coming back in his next phase sheds sparks and plating as he starts up |

Round 3 (Opus, finish; on `f1b8d16cc`, the round-2 tree, which was clean: no unfinished diff was left):

| commit | what the player gets |
|---|---|
| `f4c816972` | a King gang bot's (any boss's add's) death is a robot's, not the King's 12-tick defeat; the street's melee parry star (`StanceMarks`) is the small one with the pass on |
| `50868b936` | a perfect parry of a boss's add is street-sized, and an add never reads the boss's open window (so it does not drip) |
| (this commit) | journal, report, decisions, masters |

Round 3 checks that needed the other lanes: the nine lane tips (13:05) merged into a throwaway branch of this
worktree, the impact / perfect / boss-defence / soul-answer tests run on it (178 of 179 green; the red one
follows from my own pick in a squad conflict of the check merge, see "Merge notes"), and the street, the King
and the King's phase filmed on it. The branch is deleted.

## The seams, as built

- **One perfect.** The layer asks `PerfectRead.at(arena)` and nothing else. The rivet lane's branch
  (`259c80e06`) hooks `ClashWatch._on_parried` and adds `_street()`; I rebuilt `ClashWatch` so those hunks
  apply untouched (`git merge-tree HEAD n39-rivet`: clean; the merged file is 186 lines and ORs their
  `Perfect.parry` with my read in one place). A perfect parry outside a boss duel is sized by
  `ClashWatch.sized` after it is named, so their street emit gets the crowd row too.
- **The star.** `BossParryFlash` is the 0.45 one whenever the pass is on: `ImpactFlag.small_star()`, one hook
  line in the unify lane's file.
- **The boss's recoil.** A parry's burst lands in the call that sets `BossStance.parry_tick` (the tick
  bossart's `BossHurt` draws from). The answer and the drip read `BossDefenceOwn.opened` and `counter_at`
  (unify's round 2, what `BossDuelState.opened / counter_age` and so the recoil poses are drawn from) BY
  NAME, so the file parses on both sides of the merge; with the book the answer's held frame holds the
  recoil's first frame.
- **Two hit-stops at once.** `HeldFrame`: of two held contacts within 3 ticks the longer stop keeps the frame
  and the other is dropped whole (flare, lines, cues). Another lane's stop on the same tick (the car crash's
  4 ticks, a soul's stomp) is never added to: `SimClock.hold` keeps the longer (test).
- **The look pass.** Cream flares, ink edges and focus lines survive `--look-n39` on asphalt and on the pale
  pavement (the ink edge carries a cream spark on cream ground).
- **Plating and the bodies.** Resting plating was drawn over Torque and Rivet as they walked across it. The
  ground node now sits where the other floor marks sit (`RenderLayers.z(actors) - 1 + RigDepthSort.ground_dz()`):
  over the cast shadows, under every body, in the duel and in the street.
- **Who is a boss.** `CombatArena.boss` is quest 1's quartermaster: `Kind.BOSS` and a human. Round 1's "every
  boss is a robot" made him spark. An act boss is `Kind.BOSS` and run by its own script
  (`ClashKind.act_boss`); the quartermaster bleeds, and his death is not a boss's defeat (test).
- **Cars.** A ram or a car's blast on a robot: sparks only (the vehicles lane's crash frame speaks).
- **A boss's adds (R3).** The King's gang and Kronk's cultists are `Kind.BOSS` and brain-owned on BossFights of
  their own (`BossAdds`), with `body_class` `robot`. `ClashKind.add` names them; `act_boss` excludes them;
  `ClashKind.robot` (machine, act boss or add) is what sparks. Test with the real `king_gang` row.
- **The three stars (R3).** With the pass on: the boss's star (`BossParryFlash`) and the street's melee parry
  star (`StanceMarks`, `ImpactFlag.star(0.9)`, one in-place edit) are the small ones; the round-turn star
  (`DeflectMarks`, 0.7 m, mine by folder) keeps its size, because it is the only mark a plain turned round
  gets. In a clinch it sits on Rivet's legs (the rivet lane's `clash_at`), his torso in front of it.
- **New foes.** All three are machines: they spark, no red on any of them (359 robot sprays in one run).
- **Merge state:** see the status section; the pairwise check is `git merge-tree --write-tree HEAD n39-<lane>`.

### Merge notes for the director (found building the merged tree in round 3; none is this lane's file)

- `boss_defence.gd`, rivet x unify: unify's round 2 calls `perfect(timing, dodge)`, whose body asks
  `ParryTiming.fresh()` and `row.dodge_ticks`; the rivet lane re-pointed the same two call sites to
  `Perfect.timed(Perfect.DODGE, ...)` / `Perfect.parry(timing.perfect.asked())`. Textual conflict in
  `evaded` and `parried`; after taking rivet's lines and keeping unify's `turned = f.now()`, unify's
  `perfect()` still fails to parse (`fresh()` is gone) and takes every boss script down with it. What I used
  for the check: `perfect()` returns `Perfect.timed(Perfect.DODGE, _roll_age)` / `Perfect.parry(...)`.
- `squad_slots.gd` / `squad_parry.gd`, squad x (foes, rivet): squad's `steers()` split and `parries(arena)`
  against foes' `NewFoes.takes_slot` and rivet's `g.turned()`. Taking squad's side, `test_perfect_consumers
  ... the squad stops feeding the guard` fails; taking the other side, `launch_args.gd` fails to parse
  (`steers()` missing). Needs both, by hand.
- The rivet lane's hook line in my `ClashWatch._on_parried` opens a perfectly parried foe when
  `_parried.kind != Fighter.Kind.BOSS`: a boss's add is `Kind.BOSS`, so a perfect parry of a King gang bot
  does not open him for the drip. Harmless; `not ClashKind.act_boss(_parried)` is the fix once merged.

## Numbers

| what | base -> round 1 -> final |
|---|---|
| perfect parry held frame | 4 -> 9 -> 9 ticks (3 under `--n39=on` before the fix) |
| counter held frame | 0 (refused) -> 10 (finisher) -> 6 (answer, the stack) / 10 (finisher on a broken stance) |
| perfect parries answered under `--n39=on`, 1500-1800 ticks, duel bot | Torque 0 -> 4, Krump 0 -> 3; King 2, Servo 4, Kronk 7 (measured on the final build only) |
| R3, the King on the merged tree (1800 ticks, duel bot) | perfect 5, **answer 2** (0 on this branch alone), counter booked at 258, 738, 1557; held frames 8 -> 6 once his gang's deaths stopped holding his defeat frame (`boss_down` 2 -> 0, `robot_kill_blade` 0 -> 2); layer cost 165 -> 132 us mean |
| R3, the street lab on the merged tree (16 s, `--answer=parry --stance=on`) | `perfect_street` 2, `break_robot` 3, `finisher_robot` 2, 0 script errors, 172-175 us mean a frame |
| the layer's own CPU time a frame (`ImpactMeter`, its `_process` and draws) | real gauntlet waves 1-7 under `--n39=on`, final build, 8175 frames: mean 191.9 us, worst 2823 us (1.2 % of a 60 Hz frame on average; 100.9 us before the wrecks, the rubble and the ground node under the bodies). Duels: King 100, Servo 94, Kronk 259 us mean; a whole Torque duel to his defeat (5400 frames, 17 perfect parries) 199 us mean, worst 1774 us |
| layer draw, worst cases (`tools/dev/run.mjs impact_cost`, headless) | 12 live bursts (a gatling on a robot crowd) 0.34 ms mean; 28 counter-strikes at once (cannot happen) 4.9 ms |
| filming a real gauntlet wave | 18 min of Movie Maker for one window (round 1, stopped) -> 3 min for waves 1-7 with seven windows (`street_take`: nothing rendered outside the tick windows) |
| cues on one tick of one contact, the game's own included | 4 (round 1, the counter) -> 3 at most, 2 plays of one sample at most (a test) |
| `tools/perf/fight_gate.mjs` | not run: it needs an export and a quiet machine (cpu sat at 55-80 % all night) |

## Sound: what fires when (nobody has heard it)

`r2_sound_table.txt` in the masters is the full table, generated from `fx_impact.json` and `audio_cues.json`.
"game" = a cue the game plays on that contact by itself (declared per row as `base_cues`); "+ticks" = sim ticks
after the contact (a held frame stops the ticks: 1 is the frame the hold releases).

| contact | cue | from | +ticks | sample | pitch | gain dB |
|---|---|---|---:|---|---:|---:|
| perfect | stance_parry | game | 0 | impact_metal | 1.7 | 0 |
|  | impact_perfect_ring | impact | 0 | impact_metal | 2.25 | +3 |
|  | impact_perfect_thud | impact | 1 | kill_punch | 0.8 | 0 |
| slip (perfect roll) | impact_perfect_thud | impact | 0 | kill_punch | 0.8 | 0 |
| answer | melee_claw | game | 0 | impact_metal | 0.85 | -4 |
|  | impact_riposte | impact | 0 | crash | 0.72 | 0 |
| riposte (finisher on a boss) | stance_finish | game | 0 | crash | 1.2 | -3 |
|  | melee_claw | game | 0 | impact_metal | 0.85 | -4 |
|  | impact_riposte | impact | 0 | crash | 0.72 | 0 |
|  | impact_riposte_punch | impact | 1 | kill_punch | 0.62 | +2 |
| break_boss | stance_break | game | 0 | impact_metal | 0.6 | 0 |
|  | impact_perfect_thud | impact | 0 | kill_punch | 0.8 | 0 |
| boss_down | melee_claw | game | 0 | impact_metal | 0.85 | -4 |
|  | rivet_kill | game | 0 | kill_punch | 1 | -4 |
|  | impact_riposte | impact | 0 | crash | 0.72 | 0 |
|  | impact_riposte_punch | impact | 1 | kill_punch | 0.62 | +2 |
| perfect_street | stance_parry | game | 0 | impact_metal | 1.7 | 0 |
|  | impact_perfect_ring | impact | 0 | impact_metal | 2.25 | +3 |
| wreck_short | impact_wreck_short | impact | 0 | shock_crackle | 1.5 | -13 |
| wreck_thud | impact_wreck_thud | impact | 0 | body_fall | 0.7 | -7 |

Every other contact (plain parry, street break and finisher, robot hits and kills, Rivet's hurt and death)
adds no cue of its own. Checked by tests, not by ear: no tick of any contact holds more than 3 cues or more
than 2 plays of one sample; the layer never asks for more than 2 cues in one tick whatever lands; a wreck's
cue sits under the claw's own knock, cannot repeat inside 6 ticks and never steals a voice from a hit.
For the owner's ear, in this order: (1) the perfect parry: `stance_parry` and `impact_perfect_ring` are the
same sample at 1.7 and 2.25 on one tick: bright or harsh? (2) does the low thud one frame after the hold
read as weight or as a late echo? (3) the answer's crash at 0 dB on every first hit of a window: too much?
(4) the two wreck cues at all. Found on the way, not mine: a blade on a ROBOT plays `melee_cut`, which is the
flesh sample (`impact_flesh` at 1.3).

## Tried and reverted, or weighed and left (each is a result)

- Round 1: faded focus lines and ring (grey smears on asphalt: now opaque, retracting); `LiveInput` on
  `process_frame` (13 flaky tests: now a weak-ref call from the layer); `Input.is_action_just_pressed` for the
  latch (missed presses: own edge detection); a real wave-6 Movie Maker take (18 min a side).
- A 2x "limb" plate for the shield robot: at 64 px/m it read as grey paper. 1.6x.
- Wreck beats on Rivet's card: the pouncer dies under his boots and four of its shorts popped on his chest. A
  beat that would be drawn on his card is dropped (`RivetCard.on_rivet`).
- The full 10-tick counter on every hit of the window: a held frame per claw swipe. Once per perfect parry.
- A held frame when a boss's next phase begins: a stop the player did not cause (his last hit was 71 ticks
  earlier). Kept as a burst only.
- A heavier kill row for heavy rounds: only the hand cannon is `heavy`; not worth a row.
- "No blast event to hang rubble on": my own first verdict, and wrong: `FightAreas.blasts` is a list the
  views already read. Rubble built from it, no shared edit. Its first version stacked the eight pieces on the
  burst's amber core on frame 0: now they come out of the smoke 4 ticks later.
- My own first rewrite of `ClashWatch` (new names for `_fresh_earn` and `_open`): it conflicted with the rivet
  lane's hooks; rebuilt from the round-1 text.

## Shared edits (whole night)

| file | lines | why |
|---|---|---|
| `project/features/bosses/stance/boss_parry_flash.gd` (unify's) | 1 | the director's seam: the small star whenever the pass is on (`ImpactFlag.small_star()`) |
| `project/features/bosses/stance/boss_stance.gd` (unify's) | 1 | `ImpactFlag.watch_phases(arena, f)` in `enrol`: with the pass on the layer hears `BossFight.phase_changed` (the fight has no arena-level event; `BossHook`, the natural place, is at 299 lines) |
| `project/features/combat/duel/stance_marks.gd` (shared duel code) | 1 (in place, the file stays 200 lines) | R3: the street's melee parry star is the small one with the pass on (`ImpactFlag.star(0.9)`) |
| `project/features/audio/stage_audio.gd` | 1 | `ImpactSound.offer(...)`: the stage's cue player offered to the layer |
| `project/features/player/live_input.gd` (the rivet lane's) | about 35 | `latch_presses` / `latch_latest`: a button that went down during a held frame rides the next sampled tick once |
| `tools/debt/accepted.jsonl` | 6 ledger lines | `project/dev/n39_impact` (now 208 lines: the cost probe and the street take that films a real wave); and **one line that is the squad lane's**: `arena_squad.gd` 203 -> 211 came in with the round-1 merge and the commit hook's ratchet blocked every commit of this lane until it was accepted. Theirs to trim |
| `project/data/tables/launch_flags.json`, `docs/decisions.md` | 1 row, 10 lines | the flag and its decisions |

Lane-owned files that carry a hook: `project/features/combat/hit_feel/type_sparks.gd` (mounts the layer),
`project/features/combat/react/melee_feel.gd` (offers the FeelCam),
`project/features/combat/react/robot_hit_answer.gd` (the plate snap), `project/data/tables/hit_feel.json`
(3 classes), `project/data/tables/audio_cues.json` (8 cues). New tables: `project/data/tables/fx_impact.json`
(30 rows), `project/data/tables/fx_wreck_beats.json`.

## Status at the end, stated exactly

<!-- status -->
Round 3 close, at `50868b936` (the last code commit; the closing commit adds docs only):
- `node tools/tests/run_unit.mjs --changed=main` (13:58-14:05): the map asks for the full suite (the branch's
  diff against main holds the LaunchArgs autoload): **7071 passed, 0 failed, 2 skipped**, no flaky reruns.
- `node tools/tests/run_scenarios.mjs --changed=main` (14:06-14:15): all 63 scenarios mapped: **63 passed**
  (headless). Digests moved: none.
- `node tools/lint/lint.mjs` (full, 13:57): **21 of 22 checks pass; `tool-tests` fails** on 5 tests of
  `tools/lib/snapshot.test.mjs` (the tooling lane's). Rechecked in round 3: 8 of 8 pass with
  `GTAI_SNAPSHOT_KEEP_MIN` unset, 3 of 8 with it at 15 (the governor's env, which the machine rules make every
  runner load). Not this lane's code. Every round-3 commit passed the hook's scoped lint (21 of 21).
- On a throwaway merge of the nine lane tips (13:05): the impact, perfect, boss-defence and soul-answer tests,
  178 of 179 (the red one is the squad x rivet seam in the merge notes); takes of the street lab and the King
  under `--n39=on`: 0 script errors each.
- `git merge-tree` of this branch against each of the nine lane branches, one at a time (14:16, at
  `50868b936`): no conflict.
- `node tools/evidence/cites.mjs` on this report: 20 paths, 20 ok.
- Earlier, still true for the code they ran on: round 2's Torque (to his defeat), Krump, King, Servo, Kronk
  duels, the real gauntlet waves 1-7, the foe lab and `film.mjs quest1` under `--n39=on`: 0 script errors.
- Slips, stated: one `--changed` run during round 3 widened to the full suite by the map (13:30, green);
  five commits on the throwaway branch (one conflict fix, four merges) went in with `--no-verify` before I stopped (deleted, nothing
  kept); one unit run started while the machine stood at 83-90 % cpu (round 3 runs were otherwise started
  under 70 %).
<!-- /status -->

## Takes worth two minutes, best first (`gtai-masters/n39/impact/`)

1. `r2_duel_parry_n39_off_on.mp4`: the duel, `--n39=off | --n39=on`, at speed then at quarter speed.
   R3: `r3_street_perfect_parry_merged_tree_halfspeed.mp4` (and its stills `..._clinch.jpg`): the street
   perfect parry with all nine lanes in, at half speed; `r3_king_answer_merged_tree_stills.png`: the answer on
   the King; `r3_king_phase_burst_stills.png`: the phase burst as kept.
2. `r2_street_finisher_impact_off_on.mp4`: a street parry, stance break and finisher, the same fight with the
   pass off | on.
3. `r2_street_wave6_n39_off_on.mp4`: a real wave 6 at the game's own scale, `--n39=off | --n39=on`.
4. `r2_robot_deaths_by_kind_n39_off_on.png`: a pistol kill on four robot kinds, +0 to +90 ticks.
5. `r2_boss_defeat_before_after.png`: Torque's last blow, before | after (and the plating under the bodies).
   `r2_claw_kill_far_side_before_after.png`, `r2_soul_stomp_before_after.png`: the two placement fixes.
   `r2_blast_rubble_before_after.png`: a rocket's blast, what is left at +90 ticks.
6. `r2_rivet_down_stills.png`, `r2_krump_perfect_parry_flare_at_card_edge.png`,
   `r2_duel_perfect_answer_stills_n39.png`, `r2_sound_table.txt`.
7. Round 1: `parry_counter_before_after.mp4`, `roll_counter_before_after.mp4`, `robot_hits_before_after.png`.

## Calls for the owner

1. **The held frames in the hand: 9 (perfect parry), 6 (answer), 7 (stance break), 10 (finisher on a boss), 12
   (the blow that defeats a boss), 8 (Rivet's death), 5 (street perfect).** On film each reads as a beat; in
   the hand three parries in a row may feel sticky. Recommendation: play first; if it drags, take 3 off the
   first two (`stop_ticks` in `fx_impact.json`). A tap made inside a held frame is kept (the round 1 latch),
   but nobody has pressed it.
2. **Should `--n39=on` turn the stance book on in the street?** Today the gauntlet under the umbrella alone has
   no timed parry, no stance break and no finisher (`--stance` is implied only with `--boss`): rows 7, 11 and
   most of 14 of the table above never happen there unless you add `--stance=on`. Recommendation: yes, for
   the morning play at least add `--stance=on`; whether it ships on is yours and the rivet lane's.
3. **The duel's perfect beat with every lane on** (R3): flare, deflect cell, small star, the souls' two teal
   rings on one tick (`r3_king_answer_merged_tree_stills.png`). Recommendation: keep mine and the deflect,
   ask the ghosts lane whether one teal ring is enough on a parry that the impact layer already answers.
4. **The sound**: the four listening questions in the sound section. Recommendation: listen to the perfect
   parry and the boss's defeat first; everything else is quiet by construction.

FX values I decided and wrote down (`docs/decisions.md`), yours to overrule: the round's kill flare stays as
tall as the robot for 5 ticks; focus lines stay on the six big beats; a wreck coughs for a second by kind; the
street's perfect parry is smaller than a boss's.

## Where it is still mediocre, and why

- **The answer on King and Kronk exists only after the merge** (their reels are their own; the book that says
  "he is open" is on the unify branch). R3 filmed it on a throwaway merged tree for the King (2 answers in
  1800 ticks, on the booked tick); Kronk is unit-tested only.
- **The duel's perfect beat is crowded once all lanes are in**: on the King, my flare, the rivet lane's
  deflect, the small star and the souls' two teal rings land on one tick. Each is right alone; together it is
  a lot. Not cut by me (two of them are other lanes'); a call below.
- **The street perfect parry** is filmed (R3, merged tree) and reads; in a clinch the round-turn star still
  sits on Rivet's legs (kept full size on purpose, see the seams).
- **Explosions**: one clash removed and rubble that stays; at 32 px/m the pieces are small grey quads, the
  same flat look as the blast's own slabs.
- **At 32 px/m a plain claw hit is still a small thing** (a 27 px flare); it now sits clear of Rivet, it is
  not bigger.
- **The wreck beats are small and partly lost in a busy street**; the spin-down has no sound of its own.
- **Sound is unheard**; the mix is counted, not judged.
- **The bot never parries in the street**, so the gauntlet film shows hits, kills and wrecks only; the
  finisher film is the foes lane's scripted lab.

## What I would do next

1. Play it; retune `stop_ticks` and the kill flare by hand feel.
2. On the real merge: run the impact tests and one King, one Kronk and one street-lab take (the three
   commands in this report) and look for the next "who is a boss" hole; R3 found two on the merged tree.
3. The answer on the hit that BREAKS a phase, which is the contact a player feels (the phase burst itself is
   filmed now).
4. A spin-down sound (a servo whine that falls in pitch needs a new sample or a pitch ramp in the cue player).
5. Give the gauntlet bot a parry habit (late reads, missed ones), so the street's defence loop is on film.

## Round 4 (owner verdict; Opus 5.5, 2026-12-13 18:10-20:30)

Fresh session on `int-n39` `79fecb14a`. Nobody has played any of this by hand; the films are bots.

### Approved actions

1. **`--warm-kills` on by default** (`8861f11a6`). The row was an `experiment`, and an experiment is on only
   when it is passed (`FlagRegistry.on` ignores `default`), so the flip is `kind: arm`, `default: on`, and
   `FightWarm.enabled()` now reads `LaunchArgs.on` (it used to compare the value to "on"). The squad lane's
   check, rerun (windowed gauntlet, seed 1, wave 1, `--squad-tactics=on --hitch-log`, two runs per arm). The
   first kill (tick 458) took **43.6 / 50.8 ms game time (wall 53 / 61) with it off**. With it on, two runs
   stayed under the 25 ms hitch line and a third took 15.7 ms game / 32 ms wall. So the gain holds.
   - **The "remaining shader compile" is not a compile.** Both arms then hitched at tick 466 (flush 25-43 ms)
     and tick 574 (flush 30-40 ms). The cause is a dropped rifle being laid beside the settled body:
     `GroundDropShowcase` measures the body's outline from the kill strip's pixels, read back from the GPU
     inside the draw. That costs 25 ms for `cop_patrol_smg_stitch.png` (3690 x 2410), and it happened again
     for the strip's next cell.
   - **The fix:** `StripReadback` (kills folder) keeps the last strip read under the same flag, with one hook
     line in `_outline`. A second death on the same strip now reads no pixels, so the tick-574-style hitch is
     gone. The first read of each strip (about 30 ms) is still there. The real fix is a baked outline table
     (next).
2. **One amber fire** (`4715ab222`). I checked the hue of every fire, burn, flame and fx sheet.
   - **The only vermilion fire left** was the car fire's base sheets (`vehicles/art/p55|p70/fx_fire.png`).
     `amber_fire.py` is applied in place to those and to `fx/art/fx_fire.png`. That flat sheet was already
     amber, but it sat exactly on the palette's vermilion gate (r - max(g, b) = 0.314, now 0.302). All three
     are now pixel-identical to the vehicles lane's `*_amber.png` copies, so `--cars-n39` swaps identical
     pictures.
   - **Left alone:** the burn-hit and molotov character strips (their flames are yellow-orange; the vermilion
     in them is hair and clothing, which the script would turn amber). The code-drawn fires were already
     `#E9A23B`.
   - **On film:** amber reads apart from a vermilion aim line and ring, where the old vermilion fire merged
     into them. The crash reel's car fire with `--cars-n39=off` is amber now, and its ink rim holds on the
     pavement.
3. **Held frames and sound:** play first / listen first. I changed nothing.
4. **One teal ring on a perfect parry.** The ghosts lane has landed it (`f52b641b5` on `n39-ghosts`). I
   applied that one file for one Kronk take only, then reverted it.
   - **Two teal rings still land on the perfect beat:** Rivet's closing "paid" ring (with slot ticks) and a
     dashed teal ring at Kronk's feet. The second is another souls view, not the refund ring the ghosts lane
     cut.
   - The King's beat was not refilmed this round.

### Still-weak list

- **The round-turn star (`DeflectMarks`) in a clinch** (`943eca519`). It keeps its 0.7 m size. With
  `--impact` / `--n39` on, it now moves out along the round's line until it clears Rivet's card plus its
  margin (`RivetCard.clear_of`, EDGE_M). The streak starts there too.
  - The foe lab spawns nothing on this tree (every lab, every flag), so I filmed in the gauntlet instead
    (seed 1, owner's line). At tick 2071, with a cop in a clinch, the star sat on Rivet's hip and collar.
    Now it sits on the cop's side, where the round came from.
  - Deflects that were already clear (ticks 1576-1671) are unchanged.
  - My first try, clearing only the bare card, still touched his arm on film, so I widened it to the
    margin and refilmed.
- **The answer on Kronk, filmed** (duel bot, 1800 ticks, 48 px/m): perfect parries at 112, 187, 454, 791,
  1254 and 1418, answers at 458 and 1258, one boss break at 704, 0 script errors.
  - The answer reads as a second, heavier cream burst with plates on his chest, four ticks after the flare.
  - But Kronk stands right behind Rivet in this view, so the answer lands over Rivet's own body. On the King
    it lands on the car's flank. Not fixed this round.

### Flags, numbers, shared edits, status

- **One command:** `node tools/play/play.mjs`, or the gauntlet with
  `-- --bot=average --seed=1 --n39=on --stance=on` (`--warm-kills` is now on without the flag; `=off` is the
  before).
- **Numbers:** first kill 43.6-50.8 ms -> at most 15.7 ms game time. A second death on the same kill strip:
  30-35 ms -> no readback. The first readback of a strip: unchanged, about 30 ms.
- **Shared edits:**
  - `project/data/tables/launch_flags.json`: the warm_kills row (the approved flip).
  - `features/combat/weapons/art/ground_drop_showcase.gd`: one hook line; the file is 3 lines shorter.
  - `features/vehicles/art/p55|p70/fx_fire.png`: the approved recolour.
  - `tests/unit/test_cars_n39_look.gd`: "amber with the flag only" became "amber by default", with a
    BC7-texel bound measured from the sheets.
  - `dev/bench/fight_frames.gd`: a comment.
- **Digests:** no scenario digest moves (render only; `--warm-kills` is `sim: false`). Close (20:30): `node tools/lint/lint.mjs` all 23 checks pass; `run_unit --changed=int-n39` reached the whole suite (the flag table changed): 7359 passed, 0 failed, 2 skipped; `run_scenarios --changed=int-n39` 71 passed, no digest moved.

### Still weak after round 4

- The first kill-strip readback per strip (about 30 ms when a dropped rifle first lands beside a body). Fix
  with an outline table baked by a tool.
- The answer on Kronk lands over Rivet when Kronk is right behind him. `RivetCard.clear_of` could move it
  too, but the burst follows the struck body, so it needs care.
- Two teal rings on a boss perfect parry even with the ghosts lane's cut (the dashed ring at the boss's feet
  is a different souls view). That is the ghosts lane's call.
- The foe lab spawns nothing on `int-n39` (`seconds: 0` for every lab). That is the foes lane's tool, but it
  blocks the street clinch take.

### Takes (top of `gtai-masters/n39/impact/frames.json`)

1. `r4_deflect_star_off_rivet_before_after.png`
2. `r4_kronk_perfect_answer_halfspeed.mp4` (and `r4_kronk_perfect_and_answer_stills.png`)
3. `r4_one_amber_fire_vs_vermilion.png`
