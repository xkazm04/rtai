# n37 lane KING: journal

Builder: Claude (Fable 5.2), alone, 2026-12-10 21:59 -> 2026-12-11 10:00. Slot `gtai-wt/n37-king`, branch `n37-king`,
base `df26dcc87`. Brief: `gtai-n37/briefs/common.md` + `king.md`. Takes: `gtai-masters/n37/king/`.

NOTE on times: the cycle headings were first written from my own guess and ran up to an hour ahead of the
shell's clock; they are corrected to the commit times. The steps are shorter than the brief's 60-90 minutes: each is
one change, filmed, tested and committed.

## How to resume (read this first if the context was summarised)
- Tools of this lane, all in this folder: `film.sh` (one take: probe.json, stills, mp4, through the dev entry
  `project/dev/n37_king/king_film.gd`), `sheet.sh` (contact sheet of consecutive stills), `ground.mjs` (the
  grounding number from a probe.json), `snap.sh` (mirror the tree to `build/snap` so `tools/bosses/numbers.mjs`
  can run THERE in the background while the tree is edited: run numbers with cwd `build/snap`).
- NEVER run numbers from the live tree while editing: each fight loads the scripts as they stand (the first
  exploit baseline was thrown away for that).
- The clock in this shell: `date`. Fights are ~1.5 min each headless (contended).
- One heavy job at a time, always `source C:/Users/kazda/kiro/gtai-cap/gov/env.sh`.

## 21:59 start, reading, baseline
- Read both briefs, king.md, brain.md, feel.md, King's code and rows.
- Baseline `n37-base` (duel flags on, seeds 1-3): duel 3/3, 54.1 s, taken 17.2, 0 deaths; humanduel 3/3, 66.1 s,
  taken 152.1, 3 deaths. Identical to feel.md's "after" row (the sim is deterministic). Exploit styles: see below.
- Filmed the on-foot fight at the base (`build/n37/base-p2-stills`, sheets in gtai-masters). What I saw:
  1. His card is ONE drawing per facing. In the 16 m/s dash, the 15 m/s charge and the slam's 6 m leap he stands
     bolt upright and translates: no lean, no hop, no dust. This is the owner's "flying over the floor".
  2. Speed pops: 0 -> 16 m/s in one tick and back (81 pops a minute over 4 m/s per tick).
  3. Rivet's blade shoves him ~1 m per third hit (15 m/s decaying), also in his own tells, and his legs play
     the WALK cycle while he is shoved.
  4. At 16 m/s the walk rows turn ~8 cycles a second (a blur).
- Exploit baseline (run from `build/snap` at the base): orbit 3/3 148.7 s taken 54.0, 0 deaths; hug 3/3 172.8 s taken
  273.3, 6 deaths; kite 3/3 153.3 s taken 133.3. All in `evidence/bosses/n37-base-king.json`.
- Not mine, noted once: `node tools/godot/check.mjs res://features/bosses/king/king_legs_card.gd` (any single King
  file) FAILS on the base too (a class-cycle load order: melee_lethal's static initializer). `quick.mjs` therefore
  reports FAIL for King files with the engine on; `quick.mjs --no-godot` plus the unit run is what I gate on.

## Cycle 1 (21:59 - 23:02, commit times by `date`): he pushes off the street (grounding on foot)
- Sim: `king_stride.gd` + `king.json stride` (accel 70, brake 55, arrive floor 4): velocity kept between ticks, a
  planting step into a tracking tell, a 1 m stumble after the charge. Flag off: no stride block is read and
  `KingMoves.write_state` writes the old 8 bytes (test).
- Render: `king_motion.gd` (modes STAND/WALK/BOUND/SKID/HOP, lean and squash springs, hop arcs),
  `king_footing.gd` (lays it on the rig's torso about the ground point, publishes the lift to the contact
  shadow), `king_ground_fx.gd` (dust, scuffs), legs row forced through `KingLegsCard.META_FORCE`.
- Grounding number (`ground.mjs`, seed 1, 19 s from the step-down): ungrounded 0.641 -> 0.093
  (shove 196/196 -> 29/191 unexplained ticks, run 87/87 -> 8/99, leap 106/106 -> 6/148); pops 81.9 -> 69.8 a minute
  (what is left is Rivet's shove, a 15 m/s kick, and the charge's start).
- By eye (`gtai-masters/n37/king/c1-grounding/`): the charge and the dash now read as a heavy run: a 15 degree lean,
  dust behind each footfall, a stumble. The slam's hop is small when Rivet stands in his face (0.45 of the arc,
  ~10 px at 32 px/m); the tell still has no raised-plates drama on the card. The shove reads as a skid.
- Not better / open: the pose itself never changes (one drawing); the slam tell; no sound for footfalls.
- Tests: test_king_stride (7), test_king_motion (9); `run_unit --changed` 164 passed; scenarios --changed 5 passed.
- Next: cycle 2, the throne-car (it translates toward Rivet whatever its heading and snaps its nose at every
  tell: verified in `KingMoves.brain_step` + `BossTurn.track`).

## Cycle 2 (23:02 - 23:18, commit times by `date`): the throne-car drives on its wheels
- Premise checked in code: `KingMoves.brain_step` let the mover translate the car at Rivet (crabbing), and
  `BossTurn.track` snapped the car's facing to the aim at every tell (the procession has no `turn_dps`).
- Sim: `king_car_drive.gd` (heading, speed, grip, reverse), `KingMoves._drive/_car_tick`, `KingBeats.car_dir`
  now the drive's heading; riders and the depth box follow it. Shared: `brain/boss_brain_moves.gd` `hold` (3 lines,
  identical to n37-kronk's). Also on foot: no tell above 8 m/s (`KingStride.RUN_MPS`).
- Render: `king_car_sway.gd` (squat, dive, roll, idle shake, tyre dust and marks), `KingCarWalls.sway/roof_lift`.
- By eye (`gtai-masters/n37/king/c2-car/`): the spin leaves a black circle on the street and the car turns
  through its headings instead of popping; side-on drives show dust and dotted marks. The sway is small at
  32 px/m (up to 7 px) and I could not judge it from sheets alone.
- Seen, for cycle 3: the reaction rows are not phase-bound: King throws `press_jab` (a 3.8 m cone of his
  plate) from the THRONE in the car phase (ticks 253, 665 of the take). brain.md says "current phase", the
  code (`BossReactions.take`) takes any row.
- Tests: test_king_car_drive (10). run_unit --changed 950 passed; scenarios --changed 6 passed.

## Cycle 3 (23:18 - 23:27, commit times by `date`): strings, breaths, memory, phase reactions
- Premise: baseline humanduel picks on foot were 79 of 89 jab / jab_b / slam (evidence n37-base-king.json).
- Built: `press_crush` row + follows; `king_rhythm.gd`, `king_memory.gd`, `king_wits.gd`; `KingDuel.enter` always
  hands the fight a COPY of the phase's brain block (a breath mutates its gap_s); king.json rhythm / memory /
  phases.*.brain.reactions / phases.on_foot.rhythm; schema.
- Probe (seed 1, from the step-down): picks now royal_charge, crush, slam, sweep, jab, crush, jab_b, slam, ...;
  gaps 56 (chain) to 176 ticks (breath) instead of an even stream.
- Tests: test_king_wits (9). run_unit --changed 1124 passed (bosses.json reaches every boss's tests).
- Numbers: see the table in the next entry (c2 measured while this was built; c3 after the commit).
- c2 numbers (seeds 1-3, from build/snap at df294ed6b): duel 3/3 53.7 s taken 48.1 (base 17.2), 0 deaths;
  humanduel 3/3 62.2 s taken 124.5 (base 152.1). The car now reaches the perfect bot more; nothing broke.

## Cycle 4 (23:27 - 23:36, commit times by `date`): steps with intent (sidestep, cut-off)
- Built `king_steps.gd` + king.json `steps`; KingMotion treats his own step as a bound, not a shove.
- Probe from the step-down, seed 1: humanduel 6 sidesteps, 2 cut-offs, King down at tick 2772, Rivet took 142 with
  1 death in those two phases (harder than before: watch the full numbers); orbit bot: 15 cut-offs, 37 of 40 blows
  still missed (the orbit bot rolls everything; 46 hp taken).
- By eye (c4-steps/): the sidestep reads: Rivet swings, the King is gone to the side with dust, his cone answers.
  Seen for the next cycle: his BLOWS do not show on his body at all (the card is static): the jab, the crush and
  the sweep are only a zone on the floor.
- Tests: test_king_steps (6). run_unit --changed 1130 passed, scenarios 7 passed.

## Cycle 5 (23:36 - 23:44, commit times by `date`): blows and hurts on his body (render only)
- Built `king_plates.gd` (thrown plates per blow style, stars while DOWN), `KingFooting._struck` (rock, coins,
  purse, slump), coins in `king_ground_fx.gd`. No sim change.
- By eye (c5-blows/): the jab is now a plate on a piston reaching Rivet; the sweep is two plates on a bar whipping
  round; the crush pulls both plates back and drives them through. At 32 px/m the plates are ~33 px: readable,
  not loud. Coins on the street after hits read as his wealth being knocked off him.
- Tests: test_king_plates (2) + the fx test. run_unit --changed 1132 passed.
- c4 numbers (f9a9bc145, seeds 1-3): duel 3/3 54.0 s taken 22.8; humanduel 3/3 67.4 s taken 167.4 (base 152.1);
  entropy duel 2.58 -> 3.03, humanduel 2.59 -> 3.12 bits. Exploit rows: see evidence/bosses/n37-c4-king.json.

## Cycle 6 (23:44 - 23:51, commit times by `date`): the car phase answers back
- Built: `bumper_shunt` row + `car.shunt` (tail-first shunt), stall and wear smoke, coins off the car, stars on the
  throne when DOWN, the step-down as a leap with a landing. KingHop split out of KingMotion (size cap).
- By eye (c6-car-fight/): the shunt reads (violet lane off the nose, the car lurches with dust); the step-down's
  arc is hard to see (he mostly slides off the far side of the throne): NOT fixed. The transition smoke is hidden
  behind his card.
- Tests: test_king_car_shunt (3).
- c4 exploit rows (seeds 1-2): orbit 2/2 150.7 s taken 69; hug 2/2 152.9 s taken 246, 4 deaths; kite 2/2 149.1 s
  taken 174, 2 deaths. humanduel deaths 3 in 3 fights (as the base).

## Cycle 7 (23:51 - 00:03, commit times by `date`): the arc
- Looked at a whole filmed human-bot fight (build/n37/c6-full, 71 s): after a death Rivet respawns far off and the
  fight moves onto the plaza; nothing wrong, but a `mid` camera is useless across a respawn.
- Built: `frenzy_slam` (last phase only), the roar and steam (`KingFooting._rage`, `KingPlates._roar`, fx `steam`).
- By eye (c7-arc/): the roar's rings read once thickened; the steam I could not confirm in the 25 s take (the phase
  ended 49 ticks after the turn in that seed). The frenzy slam did not fire in the filmed seed (cooldown 5 s and
  Rivet in his face): UNSEEN on film, proven only by the chain test.

## Cycle 8 (00:03 - 00:09, commit times by `date`): polish seen at 64 px/m
- 64 px/m take (c8-64): the dash and the jab read; a gold plate on a stick hung beside his bust (the rig's arm
  parts under the card): hidden under a card view (KingFooting.HIDE_ARMS).
- Sounds for the marks through BossMusic's AudioService (a second service would steal the listener): footstep,
  ghost_press_land, tyre_screech. Verified only as RMS differences in the movie's audio (film.sh KING_WAV=1);
  NOT heard. If it grates, `KingGroundFx.CUES = {}` silences it.

## Cycle 9 (00:09 - 00:13, commit times by `date`): a parry shows on his plate
- `KingWits.met` (how the blow he recovers from was met), `KingPlates._knocked` (a parried plate swings 1.3 rad off
  its line and sags back), a harder rock of his body; signs (stars, roar) split to `king_signs.gd` for the size cap.
- By eye (c9-parry/parried_jab_64ppm.png): reads at a glance at 64 px/m.

## Cycle 10 (00:13 - 00:17, commit times by `date`): the defeat, and the flag-off look
- The defeat popped from the upright card to a top-down heap in one frame (c7-last sheet). Now a 50-tick beat:
  he reels, sinks and topples with two purses spilling, then lies down (`KingFooting.fallen`, asked by KingRigs).
- FOUND AND FIXED: my render layer (lean, dust, plates, hidden arms) also ran with `--boss-brain` OFF on the old
  on-foot phase. Sim digests never saw it, but the brief says the flag-off game stays as on the base: the whole
  layer is now gated on `KingFooting.armed` (the duel armed).

## Cycle 11 (00:17 - 00:24, commit times by `date`): the slam's tell on his body
- The slam's tell was two 0.5 m accent plates; now both press plates rise over his crown on pistons and come down
  (c11-slam/). Found on the way: his card is drawn ~7 m "tall" by the view's lift scale, so heights for anything
  drawn over him are in that scale; and KingPlates at z 41 was sorted BEHIND him by the rig depth levels (z 900).
- c7 numbers (597f890d9): duel 3/3 56.5 s taken 17.6, 0 deaths; humanduel 3/3 65.3 s taken 158.4, 3 deaths; orbit
  2/2 149.6 s taken 69; hug 2/2 155.6 s taken 296, 5 deaths; kite 2/2 149.1 s taken 158, 2 deaths. Entropy 3.1-3.5.
  NOTE: `instant_n` in the feel block now counts only the LAST phase (each phase builds its own BossReactions), so
  it reads 4-6 where the base read ~30: a telemetry undercount, not fewer reactions.
- Looked at a whole fight under `--boss-cam` (c11-full, 64.6 s, 1 death). Per phase (seed 1): car 19.1 s, idle 9 %,
  longest idle 0.6 s; court 31.8 s, idle 30 %, longest 5.7 s (Rivet's death and his walk back: mean distance
  14 m); last 13.8 s, idle 8 %. The frenzy slam fired once.
  Seen and fixed: tyre marks drew lines across the whole street when the car's heading snapped (the spin started
  from a snap onto the aim): marks are capped at 1.3 m and the spin now turns from the car's own heading.
  Seen and NOT mine to fix: after a death the bot respawns at the boulevard's west edge and the rest of the fight
  is fought in that corner with half the screen off the floor.

## Cycle 12 (00:24 - 00:36, commit times by `date`): the rhythm did not show; now it does
- Measured: over three human-bot fights the King breathed 0, 3 and 1 times: the "rhythm" of cycle 3 was mostly not
  there. Causes, traced tick by tick with the probe (`string`, `breath`, `why` columns): (1) a burst only counted
  CHAINED blows, and most chains break (Rivet steps out of the next row's band, a reaction starts a new one);
  (2) the first free tick was detected as `f.t == 1`, which a daze after a stance break skips; (3) a broken guard
  counted as "press", and both string endings break the guard.
- Fixed: a burst is every blow between two breaths (3 in the court, 4 at the end); the first free tick is seen as
  a state change (`KingWits._freed`); only Rivet under 35 % health makes him press (a broken guard is still
  punished: openings skip the gap). Probe, seed 1 from the step-down: 4 breaths in 50 s, and the charge now comes
  out of the breath's distance (a retreat that sets up a blow).
- Probe also says the fight got longer and Rivet took 176 in 50 s: full numbers next.

## Cycle 13 (00:36 - 00:40, commit times by `date`): the car sheds its riders; reaction telemetry
- The running-board riders are shaken off as phase 1's health goes (35 %, 70 %), with a purse and dust: something
  Rivet does to the car that shows. `KingWits.enter` carries the reactions' telemetry over the phases.
- c13-car take: the spin's circle marks are clean now (no lines across the street).
- Full unit suite at bdff33e73: 6267 tests, 6261 passing, 3 failing, none mine: test_city_cop_fire
  (test_told_rounds_are_bit_exact_native_vs_reference) and test_city_police_run (2 tests), all with "Out of bounds
  get index '6' (on base: 'PackedInt32Array')" in the city sim's native path (dev/sim/police_run_episode.gd:71):
  the slot's DLLs are older than the last native/ commit, as common.md warns. Noted once, not touched.

## Cycle 14 (00:40 - 00:48, commit times by `date`): the breath is a sign
- In a breath he flips a coin beside him (c14 take, 64 px/m: visible, small). Step-down hop raised to 2.4 m of
  drawn height (not re-filmed).
- 00:55 Checked the straight-down view (`--view=top`, c15-top take): the lean about his feet is skipped there (it would
  twist a top-down rig); dust, coins and the thrown plates (gold slabs on pistons) work as drawn.
- c12 numbers (c07f101ad, FIVE seeds for the duel bots): duel 5/5 66.2 s taken 44.7; humanduel 5/5 68.6 s taken
  149.0. The perfect bot now takes 45 (base 17) and needs 66 s (base 54): he is no longer the free one.

## Cycle 15 (00:48 - 01:05): he turns in the sweep
- The existing five facings of his card are a spin for free: in the sweep's active window the card runs once round
  them (c16-spin/, filmed against the hug bot because the human bot parried the sweep on its first tick in seeds
  1-3). This is the best-looking blow he has now.
- land.sh: gate then commit, stops on red (one commit tonight went in with a red test of mine: the pose test did
  not name its view; fixed in the next commit, 2f4cf9d8f).
- 01:00 TRIED AND DROPPED: a hit flash on his card through the rig's own tint (`rig.set_tint`): filmed at 64 px/m, no
  visible change on the court's raw card (frames 149-152 of the take). Removed; a flash would need a shader on the
  card, which is shared cast code. Kept: while DOWN he sways (a rock every 22 ticks).
- c12 exploit rows (seeds 1-2): orbit 2/2 148.3 s taken 81; hug 2/2 156.6 s taken 324, 6 deaths; kite 2/2 141.2 s
  taken 149, 1 death. duel deaths 1 in 5, humanduel 5 in 5.

## Cycle 16 (01:00 - 01:15): his blows throw Rivet
- Premise checked: `BossHook._land` only takes health. Built the shared, opt-in `BossKnock` (+ `knock_m` on
  BossAttack / BossBrainRow / the bosses schema, 3 hook lines in `BossBrain`), King's rows carry it.
- Probe (seed 1, from the step-down): the slam at tick 622 moved Rivet from 1.68 m to 3.34 m off the King in 11 ticks
  (the bot walks back in at once, so less than the row's 2.6 m). On the sheets (build/n37/c18) it is a small shift
  at 32 px/m: felt more than seen. No pose on Rivet for it.
- 01:10 a thrown plate clangs (`clang` mark -> `hit_metal`, on the first active tick of a blow of his body). Not heard.

## Cycle 17 (01:08 - 01:20): the flank against a held guard
- `KingSteps` flank: a hop round a Rivet who holds his guard up (turtle habit), then he strikes off the guard's
  facing. Turtle bot probe: 2 flanks in 70 s, blocked 6 -> 0, taken 189 -> 210. Not filmed (the turtle bot holds
  8 m and the flank needs 4.6 m: it is rare against it; a human who turtles in his face will meet it).
- 01:20 his landings (slam, step-down, the roar's stomps) kick the print's own plate shock (`PlateShock.kick`, 4 px,
  9 ticks: the game's blast effect, no new colour). NOT confirmed on film: the take I cut frames from had no slam
  at the ticks I expected (the sim moved with the knock). If it reads wrong, `SHOCK_PX = 0` turns it off.
- 01:30 Filmed the step-down (c21): he leaves the throne in an arc and lands beside the car; it takes 1.3 s and reads
  floaty (the horizontal part is the base's lerp, shared with the flag-off fight: left alone). He also flips his
  coin while Rivet is down (the wait for the respawn used to be a statue).
- c16 numbers (cafb2c2f1, with the knock, 5 seeds): duel 5/5 59.3 s taken 27.8; humanduel 5/5 63.1 s taken 135.8.

## Cycle 18 (01:35 - 01:55): a blade does not bat him about
- The final takes' grounding number came out WORSE than after cycle 1 (0.163 against 0.093). Two causes: the gauge
  classed his own sidestep / flank / cut-off hops as shoves (fixed: the probe's `stepping` column), and a real one:
  Rivet's blade slid him 20 m in 17 s (the `shove` class), 15 m/s kicks on every third hit.
- Built: `Fighter.shove_k` (shared, default 1) x the blade's `knockback_m` in `PlayerMelee`; King 0.35 on foot, the
  car 0. Same seed, 17 s from the step-down: shove 20 m -> 4 m, pops 88 -> 53 a minute, ungrounded 0.125 (base
  0.641). The numbers will move (he stays in Rivet's reach): measured next.
- 01:52 LANDING MISTAKE, fixed: `land.sh` staged only the King's paths, so edb3c50fe went in without the two shared
  lines it needs (`Fighter.shove_k`, the multiply in `PlayerMelee`); they are the next commit, ac5f95cfa. The tree
  was green throughout (unit 3451 passed, scenarios 45 passed with the shared change: the flag-off digests hold),
  but edb3c50fe alone does not compile. land.sh now stages those two files too.
- c17 numbers (78aa239c0, before the mass change, seeds 1-3 all bots): duel 3/3 59.7 s taken 20.3; humanduel 3/3
  64.8 s taken 159.2, 3 deaths; orbit 3/3 148.3 s taken 81.3; hug 3/3 151.7 s taken 264, 6 deaths; kite 3/3 142.4 s
  taken 138, 2 deaths (`evidence/bosses/n37-c17-king.json`).
- 02:00 DECISION not to generate art tonight: the brief says King has his own art (polish poses and impact), and
  attack cells for a five-facing card would need a consistent sheet, a cut and a new cell switch that I could not
  land and judge on film with what is left of the night. It is item 1 of "next".

## Cycle 19 (02:00 -): the step-down is a jump
- Under the duel he sits through the stall and leaps in the last 0.7 s of the transition (was a 1.4 s float beside
  the throne, seen in the c21 take). The flag-off step is untouched (`STEP_FROM_K`).
- c18 numbers (ac5f95cfa, with the mass change, seeds 1-3): duel 3/3 54.8 s taken 13.9; humanduel 3/3 64.7 s taken
  135.7, 3 deaths; orbit 81.3, hug 264 (6 deaths), kite 138 (2 deaths) as c17 (shooters do not shove him).
  HONEST READING: the mass change (he stays in Rivet's reach) and the knock (Rivet is thrown out of the follow-up)
  both made him EASIER for the perfect bot: taken 44.7 at c12 -> 27.8 with the knock -> 13.9 with the mass; the base
  was 17.2. The human bot is at 136 (base 152). He is again the boss a perfect parrier takes almost nothing from.

## Cycle 20 (02:12 - 02:35): he stops feeding a parrier
- `memory.swap`: a parried jab turns the wind-up reaction into the slam until the memory fades. Measured (seeds 1-3,
  live tree): 0-3 swaps a fight, duel taken 13.6, humanduel 133.1: visible adaptation, no difficulty. Kept.
- What would make a perfect parrier pay is a blow that is neither parried nor walked out of for free: not found
  tonight without breaking a doctrine line (every blow told and answerable). Left as a call for the owner.

## Session 2 (06:30 -, Claude Opus 5.5): the first session died at ~02:40 on a rate limit
- Found untracked: `calls.md` (the owner calls, drafted 02:30: kept, it feeds the report), `report_fill.mjs` (a
  report helper: moved out of the repo), `evidence/bosses/n37-final-king.json` (written 02:51). That file is NOT a
  final measurement: its duel and humanduel rows are cycle 20's (ac893eb9c, live tree), its orbit / hug / kite rows
  are byte for byte c18's (copied, not re-run). Renamed to `n37-c20-king.json` (label `n37-c20`); the real final
  numbers are run at close-out.
- Base -> c20, honestly: the numbers barely moved. humanduel taken 152 -> 133, deaths 3 -> 3, ttk 67 -> 65; duel
  taken 17 -> 14; orbit 54 -> 81; hug 273 -> 264; kite 133 -> 138; entropy ~2.6 -> ~3.1 (duel bots); idle share
  ~0.42 both; humanduel dead stretches >= 2 s 4 -> 8. Most of the night's change is in what is drawn and felt.

## Cycle 21 (06:30 - 07:05): he walks round his own car
- Looked for the dead time: humanduel's >= 2 s calm stretches doubled since the base (4 -> 8). A probe of three
  whole human-bot fights (`build/n37/s2-full-s1..3`, headless, `film.sh --cam=off`) and a calm-stretch scan:
  seed 1 had 13.5 s of calm in four 3 s blocks, all at 35-99 m from Rivet. Cause, read from the probe and verified
  in the code: Rivet died and respawned 98 m down the boulevard; the King stood at (99.9, -20.0) pressed against
  the west box of his own stalled wreck (`KingMoves.WRECK_SOLID`, boxes at (97.7, -19.7), (98.7, -17.7),
  (99.6, -15.8)), dashing in place every 3.5 s, because the engine's mover walks straight at Rivet and the stage
  pushes him back out of the box. The session-1 take `final/full_fight_humanbot_bosscam.mp4` shows it (about 12 s of
  him standing by his throne while Rivet walks in from the left edge). A Rivet who stands behind the car gets the
  same free wall.
- Built `king_detour.gd` (KingDetour): while the straight line to Rivet runs into the wreck (each box as a circle of
  its half diagonal + his radius + 0.25 m), the mover is lent a bent direction for that step (`lend`): the near end
  of the car on his own side, then round to Rivet's side; the end holds until the line is clear. The distance stays
  Rivet's (keep, dash, arrival unchanged); the brain's picks read the real Rivet. Hook: 3 lines in
  `KingMoves.brain_step` + 1 in `write_state` (comments condensed to keep the file at 200 lines).
- Probe after (`s2-det-s1..3`): pinned ticks (idle, > 6 m off, not moving) 728 / 2 / 2 -> 2 / 23 / 3; no other
  cover pins him in any seed. Time with Rivet more than 12 m off 18.7 / 10.5 / 9.8 s -> 10.0 / 9.8 / 9.9 s (what is
  left is Rivet's own walk back from the respawn: the King now meets him halfway). Rivet's damage taken in the
  fight 164 / 129 / 100 -> 170 / 152 / 134; the King falls at 58.8 / 63.1 / 62.5 s (was 67.1 / 64.7 / 62.4).
- Tests: test_king_detour (8, incl. a walk round the car with no stage walls: red without the hook, he walks
  through the car at tick 8). run_unit --changed 3460 passed.
- c21 numbers (12a3d90fa, from build/snap, seeds 1-3, every bot run fresh: `evidence/bosses/n37-c21-king.json`):
  duel 3/3 58.8 s taken 25.1 (c20 13.6, base 17.2), 0 deaths; humanduel 3/3 61.5 s taken 143.2 (c20 133.1), 3 deaths,
  dead stretches >= 2 s 8 -> 4 (base 4); orbit 3/3 143.7 s taken 75.3 (c18 81.3); hug 3/3 143.9 s taken 232.7
  (264), 5 deaths (6); kite 3/3 138.2 s taken 123.3 (138), 0 deaths (2). So: both duel bots pay more (the perfect
  parrier is no longer below the base), the three exploit bots take a little less in slightly shorter fights.
- Takes: `gtai-masters/n37/king/s2-detour/` (before | after at the respawn, boss camera, seed 1, plus one-a-second
  stills). By eye: before, he stands at his throne for all 14 s; after, he leaves the car at once and is trading
  with Rivet by second 8. Side effect, seen: the fight is now fought nearer Rivet's respawn, at the boulevard's
  west end, where the boss camera shows a strip of plaza at the screen's edge (owner call 7 in calls.md).

## Cycle 22 (07:25 -): the sweep answers a circler
- The orbit bot is the weakest answer he has: 75 hp in 144 s, 0 deaths (31 hp a minute; the human bot gets 140).
  On foot only `royal_charge` (weight 1) answered the orbit habit: a locked lane a circler steps out of sideways.
  `turn_sweep`'s own doc says it is "the answer to a Rivet ... circling him at arm's length", but its `answers`
  had no `orbit` key (verified in bosses.json). Added `"orbit": 5` (as hug). A/B on the orbit bot, seeds 1-3.
- Result (`evidence/bosses/n37-c22-king.json`, orbit only): taken 75.3 -> 66.7, fight 143.7 -> 146.5 s. WORSE.
  Picks: sweep 14 -> 19, jab_b 10 -> 6, slam 24 -> 22: the circler rolls out of the 4.2 m ring and the sweep
  took the place of blows that land. REVERTED (bosses.json and the test line back as at 12a3d90fa).

## Cycle 23 (07:35 -): he aims where a circling Rivet will be
- Why the orbit bot gets away (per-attack numbers of the c21 orbit run, `build/snap/build/bosses/king-*/boss-numbers.json`):
  on foot slam 1 landed of 24, jab 0 of 19, crush 0 of 7, charge 0 of 11, and only 1-3 of each were rolled. The
  circler is simply not where the blow lands. Verified in `BossBrain.idle`: a tell begins at `target + vel x lead`
  with the row's lead 0.2-0.45 s, against tells of 0.5-0.9 s: at 6 m/s round him the ring lands metres behind.
- Built `king_lead.gd` (KingLead, king.json `aim.orbit_lead_k` 1.0 + schema): listens to the fight's
  `attack_windup` (emitted inside `begin`, before the brain locks a led tell) and, on foot while the orbit habit
  counts (boss_brain.json floor 0.35), re-aims the tell at Rivet + his velocity round the King x the whole tell
  (the in / out part keeps the row's lead). Only rows that lead (fixed zone from the first tick): the zone is drawn
  where it lands from the start, so it stays told and answerable (stop, or turn back). No shared file touched.
- Tests: test_king_lead (4); run_unit --changed 3464 passed; scenarios --changed 45 passed.
- A/B, orbit bot seeds 1-3 (`n37-c23-king.json`): taken 75.3 -> 90.0, deaths 0 -> 1, fight 143.7 -> 144.0 s. Per
  attack: the coin toss (on foot, his ranged answer to the orbit habit) 3 -> 9 landed of 13-14; the melee rows did
  not move (slam 1 of 27, jab 0 of 18): a circler stays outside their 3-4 m reach. The car rows are identical
  between runs (coin_volley 18 tries / 10 landed both), so the runs are deterministic and the difference is real.
  KEPT.
- FINAL numbers (this build, every bot fresh, `n37-final-king.json`): duel 58.8 s taken 25.1, 0 deaths (as c21: the
  orbit habit never counts against it); humanduel 61.4 s taken 143.2, 3 deaths (as c21); orbit 144.3 s taken 90.0,
  1 death; hug 146.8 s taken 252.7, 5 deaths (c21 232.7); kite 140.5 s taken 150.0, 1 death (c21 123.3, 0 deaths).
- Takes (final build): `final/full_fight_humanbot_bosscam.mp4` (seed 1, 59 s, 1 death), `final/foot_kingcam_32ppm.mp4`
  and the grounding pair against the base (ungrounded 0.641 -> 0.144, pops 81.9 -> 65.9 a minute; session 1's final
  read 0.133: the detour's walking adds a few unexplained walk ticks), `s2-orbit/` (the led coin toss: the cone is
  laid ahead of the circling Rivet, he runs into it, rolls, and the coins land as the roll ends). Session 1's three
  final takes moved to `final/session1/`; `frames.json` reordered, best first.
- SEEN, a cost of cycle 21: in the final full fight, after the death the rest of the fight is fought at the
  boulevard's west end, and for the last ~30 s a third to half of the boss camera's screen is plaza. Before, he
  waited 14 s and the fight went back to the court. I judge the 14 s statue worse for play; the cure is Rivet's
  respawn distance (owner call 7), which is the arena's, shared by all five bosses.

## Close-out (08:18 -)
- 08:18: no new cycle. A sim change needs a fresh numbers run (~25 min) and re-filmed takes before 09:15, which does
  not fit beside a safe close-out. Full lint, full unit suite, full scenarios started; report written meanwhile.
- 08:16-08:29 close-out gates on 94f1fa206: lint all 22 checks pass (3141 GDScript files); full unit suite 6283
  passed, 3 failed (the known native-path tests: test_city_cop_fire 1, test_city_police_run 2), 2 skipped;
  scenarios 71 passed. `calls.md` call 3 brought up to the final numbers, call 8 added (the led aim).
- REPORT.md written beside this journal (session 1's REPORT.draft.md template removed). Lane closed at 08:30.
