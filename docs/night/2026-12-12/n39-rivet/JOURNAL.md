# n39 rivet: journal

## Design note

Filmed on the base (kronk duel, seed 1, the `duel` bot, `--defence-pays=on`, 64 px/m, frame by frame,
ticks 96-160 for a perfect parry and its riposte, 205-260 for a perfect roll):

1. A perfect parry is invisible on Rivet. On the contact tick (t113) he is the same standing cell as
   one tick before; the whole reward is the boss lane's split-shield icon and the star burst. The
   riposte that follows (t117-128) is the ordinary claw swing, tick for tick.
2. The timed parry shows LESS than a held block: the guard pose lifts through LOW and MID over 7
   ticks, so a guard raised 2 ticks before contact (the skilled play) never reaches the cross-block.
3. In the boss pitch (p55) the guard pose is a robot 2/3 of Rivet's size: its sheet draws the helmet
   63 px wide, the strike and walk sheets 92 px. He visibly shrinks when he guards (t110 -> t111).
4. The armed walk grid is painted pinker and smoother than the base strip; he changes colour when he
   starts walking with a gun out. Sheet work, not fixed tonight (noted for the report).

Weighed: (a) new generated cells for parry / perfect / counter; (b) the four rows the guard sheet
already has (stand, crouch with claws forward, cross-block, arms flung) driven by what the sim did,
plus procedural lean, slide, pop and a collar glow. Chose (b): the cross-block and the crouch are
already the brace and the counter stance, they only never show at the right moment, and a generated
cell has to match two pitches and five facings by 01:30. One state object (`RivetBeats`) plays one
beat at a time; a view feeds it from the duel's own signals and counters, so squads and bosses get
the same body language and no boss file is touched.

## Cycle 1 (21:57 - 22:40): the defence loop on his body

- `RivetBeats` (state, events) and `RivetBeatPose` (the curves), features/characters: BLOCK, PARRY, PERFECT, READY, WIND, LUNGE, IMPACT, HURT. Pure
  state: lean about the boots (RivetLean's shear), slide, pop/squash, collar glow, guard sheet row.
- `RivetBeatsDraw`: applied by `RivetFrames.step` after the card is placed (fresh every pose, nothing
  accumulates) and by `PlayerGuardView.pose` on the guard pose. Collar glow = a twin sprite that adds
  only the cell's vermilion pixels plus a halo (`rivet_collar_glow.gdshader`).
- `RivetBeatsView` (features/player): `duel.parried` -> PARRY or PERFECT (first 4 ticks of the
  window, the bosses' parry_ticks), `stance.tally.broke` -> READY (through a roll: PERFECT pop on the
  ball, then READY), his swing out of READY -> WIND -> LUNGE, `tally.finished` -> IMPACT, guard
  counters -> BLOCK, hp lost -> HURT along `hurt_dir`.
- Guard pose under the flag: placed again last in the frame, and x1.5 in p55 (defect 3).
- Flag `--rivet-feel` (experiment, default off, sim true: reserved for the input change of a later
  cycle; everything so far is render only). On under `--n39=on`, `--rivet-feel=off` wins.
- Trap: a class `RivetFeel` already exists under dev/rivet_arsenal; mine is `RivetBeats`.
- Trap: the session scratchpad is shared by the ten builders (another lane overwrote my sheet.py);
  helpers and sheets now live under the worktree's ignored `build/n39/`.

Filmed after (same take, `--rivet-feel=on`): t111-112 the guard stands at his size; t113-116 the
cross-block snaps up at once, popped and leaning into the crane, collar white-hot; t117-122 the
swing pulls back and leans through; the collar stays lit through the answer. It reads without the
icon. Not seen yet: the READY crouch (the bot swings on the first free tick), HURT, BLOCK.

## Cycle 2 (22:40 - ): the rest of the list, filmed; hurt and block weights

Filmed a human-style duel (kronk, seed 2, `humanduel`, 64 px/m), flag off | on, at the ticks the
probe names: the heavy magnet slam (t392, 22 hp), a blocked stomp (t516), a perfect roll (t946), a
perfect parry read by the human bot (t1047).

- Heavy hit, base: NOTHING on his body. He takes 22 hp at t392 and starts a claw swing at t393 as
  if untouched (the strike cell outranks the hit cell; even alone the hit is one cell for every
  direction). On: t393-398 he is sheared away from the magnet, upright again by t399. Reads.
- Perfect roll, on: the ball pops and its stripes flare at t948-952; out of the roll the collar
  stays lit through READY into the answering swing (t966-992).
- Human perfect parry, on: cross-block, popped, collar white-hot t1048-1058, then the swing.
- Boss pitch colour pop: the unarmed walk / run / knock grids (p55 rivet_walk8, rivet_run8,
  rivet_knock) average (117, 76, 59) where every other p55 sheet is about (92, 63, 44): he turns
  pink copper whenever he walks with the claw out. The p70 grids are within 10 %.
- Tool: `project/dev/rivet_motion/frame_grab.tscn` saves a png per frame of any dev scene (a
  movie writes ~1.5 fps here, pngs ~8 fps); ffmpeg makes the clips.
- HURT and BLOCK now carry a weight: a round tips him 0.35 of what a 20 hp slab does, so a burst
  of police fire rattles him without throwing him about.
- Street check (dev/duel, the melee yard, seed 7, `--bot-style=duel --stance=on`, 32 px/m, every
  frame 380-900, off | on diffed): a riot baton parried at f612. Off: he stands in his idle cell,
  the star burst is all there is. On: f612-620 the cross-block is up, popped, collar white-hot,
  then the swing leans through. The street pitch's guard pose is already his size. A shield
  robot's shove at f818 squashes him back (BLOCK).

## Cycle 3 (22:58 - ): the counter's input

Checked the cancel and buffer windows around the defence loop in the code and the tests:
- roll out of the guard: taken (PlayerGuardInput: a roll press lowers the guard the same tick);
- guard out of a swing: taken (a guard press cancels the swing at any phase);
- finisher out of the guard: taken when a broken foe is in reach and in the aim cone;
- a boss riposte press on the parry's recovery tick: kept (n38 x-defence);
- **melee press under a held guard with nobody broken in reach: eaten.** The press is masked and
  nothing happens; `test_boss_riposte` writes it down (guard | strike -> 0 swings, then release,
  then strike). After a parry the natural input is "still holding block, hit attack".

Built (sim, `--rivet-feel`): the press swings. The guard gives way that tick and stays down while
its button is only held; a new guard press raises it (and cuts the swing short, as a guard press
always did). Rejected: letting the held guard come back by itself after the cut (mash attack under
a held guard and every swing would end in a fresh parry window: defence with no timing). The
guard's hash gains one byte only once a press went through, so flag-off tapes are unchanged.
Tests: `test_guard_strike` (off: lost; on: swings, stays down 90 ticks, re-press blocks and cuts;
umbrella on / lane flag off wins; flag-off hash size).
Gates after it, flag off: `run_scenarios.mjs --changed` 40 passed (no digest moved),
`run_unit.mjs --changed` 2459 passed, 0 failed.

## Cycle 4 (23:12 - 23:20): his weight, a heavy blow, the pink walk; one tape for before | after

- Sheet grade: the three bright p55 grids are multiplied to the other sheets' mean (per channel
  0.79 / 0.83 / 0.75). Filmed (t388-391, t966-976): he no longer turns pink when he walks with the
  claw out; the walk is still a little lighter in its highlights (paint style, not a tint).
- A blow of 15 hp or more flings his arms wide (the guard sheet's STAGGER row) for 10 ticks, unless
  one of his own swings is playing (the sim keeps that swing, so the cells keep it too).
- His weight: the figure leans the way he accelerates (into a start, back off a stop, into a
  turn), eased 22 % a tick, capped at 0.20 m at 0.6 of his height (about 8 degrees). Strikes and
  the roll keep their own shapes.
- The flag turned out to move the fight once the input half landed (the bots press attack under
  the guard), so a before | after at one seed no longer matched tick for tick. `--rivet-feel=draw`
  plays the body without the input half: before = off, after = draw, one tape.

## Cycle 5 (23:20 - 23:36): the answer is the swing that lands; death

- Paired the riposte frame by frame (kronk seed 1, off | draw, t112-139). The wind-up and lunge
  played on the blade chain's FIRST cut (t117, 1 hp), and the cut that takes the opening (t129,
  21 hp) came after the lunge beat had run out: the heavy swing was the wrong one. Now every swing
  while the opening is live is an answer (open_left counts the opening down; a missed cut goes
  back to the stance), and the opening closes when the answer lands.
- The answer is heavier: pulls back 0.12 m and squashes 12 % in the wind-up, comes 0.20 m forward
  and 8 % bigger in the cut, and on the landing the figure HANGS on its contact cell for 5 ticks,
  14 % bigger, with a shudder, collar at full (t129-133 on: one cell; off: the cells run on).
- Death, base (press bot, kronk seed 1, t765): standing at t764, the sprawl cell at t765, nothing
  between. On: he lands stretched (130 %), squashes to 86 % in 5 ticks, settles by tick 14, and the
  collar gutters twice and goes dark. Still one cell: a real fall needs drawn cells.
- Not seen on film: the READY crouch. Every bot swings or walks inside the opening, so the stance
  showed only as the lean and the pulsing collar (t966-976). Unit-tested; the owner sees it by
  standing still after a perfect parry.
- Still there on the base and with the flag: one frame of the idle / walk cell between two chained
  claw swings (t117, t125, t134).

## Cycle 6 (23:36 - 00:04): masters, and a ghost that was not one

- The first hit-reaction master showed a pale figure behind Rivet at t392-399. I took it for a
  second drawing of him and chased it: logged what the rig shows (nothing but the card after the
  first tick), then paired the frames at 4x. It is Kronk's claw, lying behind him, uncovered when
  the blow tips him (the base hides it behind his upright body). No defect; the caption says so.
- What the log did show: on the hit's own tick the broken guard's STAGGER row and a strike card
  are both visible in the tree. I did not check the card's alpha, so whether the base ever draws
  him twice is NOT established. Under the flag no guard row is drawn while one of his swings runs
  (first cut: the rig's strike clip; corrected in cycle 9 to the combo's phase).
- Lesson kept: pair the frame against the base at 4x before naming a cause; a sheet at 0.3
  scale had me fix the wrong thing twice.
- Masters built (gtai-masters/n39/rivet, frames.json): the perfect parry and the answer (normal
  and 1/6 speed, plus two contact stills), the 22 hp slam (normal, 1/6, still), a riot baton
  parried in the street (normal, 1/6), 20 s of the melee yard with the whole flag on.
- The 20 s street take, looked at in crops every 6 frames: nothing breaks; the cross-block at the
  parry (f616) reads at 32 px/m; his own weight in the turns is small there (a 3-4 px shift of
  the helmet), I could not call it out by eye at normal zoom.

## Cycle 7 (00:04 - 00:08): the dodge roll's ends; the umbrella

- The roll popped in as a full-size ball and popped out as a standing cell. Now the ball starts
  14 % small and grows over 5 ticks (he tucks in), and he lands 16 % low and 6 % wide, upright in
  8 ticks. A beat the roll earned (the perfect dodge's pop, the stance after it) is not cut by
  the landing. Filmed under `--n39=on` (kronk, duel bot, seed 1): t251 the ball is small, t252-253
  it grows; t254 the slam passes through it and the stripes flare white through t262. The
  landing itself fell outside the stills (unit-tested).
- `--n39=on` alone turns the lane on (that take: 0 script errors, perfect roll logged at 254; the
  fight differs from the draw-only tape because the bot's attack-under-guard presses now swing).

## Cycle 8 (00:08 - 00:21): no guard needed; the claw chain's idle frame

- The beats view hung off the guard view, so a pilot without a guard (legacy controls) got none
  of it. Attached for every pilot now: a hit, a roll, his death and his weight are his body's
  with or without a guard. Smoke runs, headless, 900 frames, `--n39=on`: gauntlet with
  `--controls=legacy` and with `--controls=wheel --stance=on`: both exit 0, SCRIPT ERROR 0.
- The READY crouch only when his hands are bare: the guard rows draw bare claws, and a crouch over
  a gun or a blade would take the weapon out of his hands for a second.
- The one-frame walk cell between two chained claw swings: the bare claw's strike clip now holds 3
  ticks past its recovery (the blades have held 6 since n16). Filmed (kronk seed 1, t114-137): the
  frame at t125 is gone; the one at t134, after the answering blow's hang, is still there (the
  finisher cuts its swing short by another path). Half fixed.
- The showcase reel (film.mjs chapter:katana) is not covered: its bot has no pilot. Off | on of
  that chapter is pixel-identical (181 frames diffed), so the blades and guns were not judged
  under the flag tonight. `film.mjs quest1` fails on this tree with the flag or without it in my
  one try ("Identifier not found: LaunchArgs" in dev/frames/quest1_clip.gd, a -s script): not
  mine, not chased; quest 1 itself goes through the same ArenaRigs attach as the gauntlet.

## Cycle 9 (00:21 - 00:41): looked at normal zoom, found my own regression

- The READY crouch: tried to force it onto film with a throwaway local patch; the bot's swing
  starts inside the PERFECT beat, so READY never held. Still not on film.
- His weight, paired off | draw in the yard (f516-546, 32 px/m): the helmet goes 3-5 px into a
  turn for a few frames and comes back; it does not wobble. Reads only side by side.
- Filmed the perfect parry at the game's own 32 px/m for the first time (everything before was
  64) and the cross-block was GONE: a standing gun cell with a lit collar at t113-116. A per-tick
  log gave the cause: "no guard row over a strike" (c8e7499ba) asked the rig whether a strike clip
  was running, and a swing the guard cancels leaves its clip running; the 3-tick claw hold
  (e58ef0a3f) stretched that clip over the parry. Both zooms were broken from e58ef0a3f on; the
  masters were built before it and show the right thing. Fix: the rows give way only to a swing
  that is running in the sim (the combo's phase). Re-filmed at 32 and 64 px/m: guard stand
  t111-112 at his size, cross-block with the white collar t113-116, swing from t117. It reads at
  32 px/m.
- Lesson kept: film at the zoom the owner plays at before the last commit, not only at 64.

## Close (00:41 - 01:15)

- Masters rebuilt on the final code (00:41 - 00:54): the same ten files, same ticks.
- Last code: the guard row override applies to the drawn Rivet only (a ghost form's rig keeps its
  own rows: a heavy hit would otherwise have sprawled a ghost body's parts for 10 ticks), and a
  comment that claimed a sheet measurement I had only inferred now states what was measured.
- Gates on the final tree (00:56 - 01:13): lint 22 of 22, `run_unit --changed=main` 2480 passed
  0 failed, `run_scenarios --changed=main` 40 passed (no digest moved with the flag off).
- After the gates, no code: one more master at the arena's own 32 px/m
  (`parry_counter_play_zoom_before_after.mp4`), where the before | after is starkest (the base
  guard is a small robot beside Kronk). Looked for a plain roll to film the landing squash
  (humanduel seed 2, t120-380, every third tick): the bot never rolls there. Not on film.
- The dodge bot does roll (kronk seed 1, draw tape, t105 and t237). Start: the ball is clearly
  small at t105 and full by t107. Landing: he comes out at t127 a little low and wide and is
  upright by t131; faint, and he is already firing. If it should read, it needs about twice the
  squash; not changed after the gates.

# Round 2

Start 01:25. Lint on the round-1 tree: 20 of 22; the two red checks are not mine (`debt-ratchet`:
the squad lane's `arena_squad.gd` 203 -> 211, named in round2.md; `tool-tests`: five
`tools/lib/snapshot.test.mjs` cases, red under the governor's `GTAI_SNAPSHOT_KEEP_MIN=15`). The
`RivetBeats` curve split the round-1 session was cut in is not needed: `rivet_beats.gd` is 183
lines, `rivet_beat_pose.gd` 132, lint has nothing on them.

## R2 cycle 1 (01:25 - 01:55): his body next to the other nine lanes

Filmed under `--n39=on` alone: a Kronk duel (duel bot seed 1; humanduel seed 2, 64 px/m), a
gauntlet wave (duel-style bot, seed 7), and the arena at its own zoom. Every beat now writes a
log line (`rivet: beat PERFECT at 424`), which is how the films find their ticks.

What clashed, and what was done:
- **A flare on his chest hid the reaction it answers.** A 22 hp slam (t112): the impact layer's
  1.2 m flare, ring and 18 sparks sat on his torso for the 6 ticks my HURT lean is largest. I had
  read that frame as a parry until the beat log said HURT. Now the flare is seated on the side
  the blow came from (`RivetBeatPose.struck_at`, one hook line in `hit_spray.gd`): filmed
  t113-120, the star is at his struck hip and the body thrown the other way is in the clear.
- **The parry's contact point was on his body.** The duel reports a turned blow at his body's
  edge, so the star, the impact flare (1.7 m on a perfect parry, held 9 ticks) and the sparks all
  sat on the brace. Under the flag the point is at arm's length toward the blow
  (`RivetBeatPose.clash_at`: `duel.gd`, `boss_stance.gd`, `player_deflect.gd`, one line each).
  Filmed (humanduel s2, t424-429): cross-block, popped, collar lit, fully readable, the flare
  and the double ring beside him between the two bodies.
- **Attack pressed on the parry's own tick erased the parry.** With the input half on, the bots
  (and any player who mashes) start the swing the tick the parry lands, and the swing's cells
  took the figure: no cross-block at all. Now the brace holds 3 ticks (parry) or 5 (perfect)
  over a swing; an answer pressed behind it winds up when it lets go (log: PERFECT 424, WIND 429).
- **The counter's hang never played against a boss.** Under `--duel-stack` all five bosses answer
  a perfect parry themselves (`boss_duel.json` perfect = own): no shared opening, no finisher
  signal, so WIND / LUNGE ran and IMPACT never came. Now his first swing that lands inside an
  opening he earned is the answer (`CombatArena.damaged`).
- **The pop against the held frame:** no fight. The impact layer freezes the sim on the contact
  tick, and PERFECT's first tick is its peak (16 % pop, collar at full), so the held frame holds
  the peak for 9 frames and the pop decays after it.
- **The collar glow under the look pass:** reads (white-orange on the lit collar at t425-435 and
  through READY at t460-467). READY's pulse is loud at 64 px/m (the stripes go candy-white).

The counter stance, on film at last, staged: `frame_grab` takes `GTAI_GRAB_OPEN=<frame>` and
tells the view a foe was opened; in the arena with no bot he drops into the crouch, claws
forward, for the 66 ticks. It also showed the next defect: at the arena's own zoom the crouch
row is drawn about 1.5 x his bare-handed idle cell (helmet 38 px against 25; a strike cell is
32). His sheets disagree on scale; the x1.5 fit of round 1 was matched to the armed cells only.

Not seen under n39: a parry by the `duel` bot (it took the hits in 420 ticks), a street parry
(the gauntlet's default has no `--stance`), the answer's hang (built after the takes).

## R2 cycle 2 (01:55 - 02:31): one meaning of "perfect"

Read the three definitions in the code before building:
- the defence economy (`BossDefence`): `ParryTiming.fresh(4)`, the first 4 ticks of the stance
  parry window (which opens after 18 ticks down OR at once after a landed parry; a broken guard
  coming back counted); dodge: the first 5 ticks of the roll's invulnerable frames;
- my beats: the same call with my own constant 4;
- the souls (`SoulAnswer`): its own counters: 12 ticks after 24 down, never after a break, one
  per raise; it watched the deflect and block counters, so a TIMED parry under `--stance` never
  paid a soul (that blow never reaches the block counter); dodge: any of the 13 invulnerable
  ticks, a vault's included;
- the impact layer: "perfect" = the shared boss opening was earned. Under `--duel-stack` every
  boss answers a perfect parry himself, so in the owner's build its perfect flare only ever
  fired on a stance break;
- the squad's answer and the new foes' answers have no timing of their own (any turned contact;
  the 8-tick stance parry window).

Built: `perfect.json` (one row) and `Perfect.timed(kind, age)` (the one function).
- parry: met inside the first **4** ticks of a fresh raise (the tick it came up is 0). Fresh =
  the guard was down **24** ticks before it and did not break since its last raise. Nothing
  waives the wait. One raise gives one perfect parry (contacts of the same tick share it).
- dodge: crossed inside the first **5** ticks of the roll's invulnerable frames.
The age lives on the guard (`PerfectTiming`, every `PlayerGuard` has one, with or without
`--stance`); every contact the guard turns calls `land()`: a deflected round, a blocked blow, a
boss's blocked blow, a timed parry. Chose the souls' rule for freshness (the only one that
holding, mashing and tapping cannot arm) and the bosses' 4 and 5 ticks (tightening the souls
changes a one-night-old answer; loosening the bosses would change every boss fight's length).

Which numbers changed for whom:

| consumer | before | now | hook |
|---|---|---|---|
| defence economy (`BossDefence`; under `--duel-stack` the boss's own reel) | first 4 ticks of the stance parry window; armed after 18 ticks down OR by a landed parry; a broken guard's return counted; dodge 5 | 4 ticks; armed after **24** down; **no waive**; **not after a break**; one per raise; dodge 5 (same) | 3 lines in `boss_defence.gd` |
| the souls' answer | 12 ticks after 24 down; deflects and blocks only (a timed parry never paid); dodge: any of 13 invulnerable ticks, a vault's too | **4** ticks after 24 down; a timed parry counts; dodge: the first **5** ticks of the roll | `soul_answer.gd`: `parried()` reads the guard's count (13 lines -> 4), one call |
| the impact layer | perfect = the shared boss opening was earned (never under `--duel-stack`) | perfect = Perfect: a boss that answers himself and the street too (a deflect or block with no duel is polled) | `clash_watch.gd`: 3 lines in `_on_parried`, a 9-line `_street()` |
| Rivet's beats | 4 ticks of the stance window, timed parries only | Perfect; a perfect deflect or block without `--stance` pops too | mine |
| the squad's parry answer | any deflect or block (it never saw a timed parry) | every turned contact, timed parries too (`PlayerGuard.turned()`); no perfect tier | 1 line in `squad_parry.gd` |
| the new foes' parry answers | the stance parry window, their own 1.6 s stagger | unchanged, no line touched: they had no timing of their own. A perfect one also breaks their stance through the street rule | none |

Their tests: all green. Three test lines changed, none of them an assertion's meaning: the
souls' two helpers (`guard.deflects += 1` became
`guard.strain(0.0, true)`: the block has to go through the guard for the guard to count it) and
one line of `test_boss_defence` (`_guard.parry.fresh(4)` is `Perfect.parry(_guard.perfect)`;
`ParryTiming.fresh` is gone so nobody can time a perfect there again). The squad's tests poke
the counters directly and pass untouched (`turned()` adds the timed parries to them).
`ghost_n39.json` answer.window_ticks 12 -> 4 (a mirror; `test_perfect` holds the mirrors of
both tables equal to the row). `boss_bot_duel` still reads `boss_defence.json` parry_ticks (4).

Hash: `PerfectTiming` is written into the guard's state only once a sim consumer asked
(`asked()`: BossDefence at a parry, the souls every tick, the street's pay), so a tape with
every flag off hashes as before; a view never asks.

The street's pay (`PerfectStreet`, sim, behind `--rivet-feel`): the attacker of a perfectly
parried blow or round is held open 72 ticks (swing, tell and burst ended) when within 16 m; with
`--stance` his stance breaks outright (finisher on). Not a boss, not a boss's add.

Gates for the commit (`259c80e06`, 02:31): `run_unit --changed` 7042 passed, 3 failed: the
squad's parry tests, because my first re-point read a counter their tests do not move; fixed
(`PlayerGuard.turned()` adds the timed parries to the two counters they poke), then the 14
consumer and Perfect test files green (86 tests). `run_scenarios --changed`: 63 passed, flags
off, no digest moved. The pre-commit lint passed all 22 after one definition-order fix.
Lesson, twice in one hour: a gate that runs in the background reads the tree as I edit it (one
scenario run failed on a half-written file, one was thrown away). No project edits while a
Godot queue of mine runs; staged edits wait in `build/n39/stage_in/`.

## R2 cycle 3 (02:07 - 02:45, beside cycle 2): the cells the parts cannot make

Generator: 3 of 12 images used. One 5 x 4 sheet per pitch, in the guard sheet's own layout
(five facings by four rows) so it drops into the same draw path: arms thrown open (a perfect
parry), a hit from the front, falling, landing on his back. Refs: the pitch's guard sheet on
chroma green and the camera guide. Both first takes came back as clean grids with the right
robot, claw and drill on the right sides, visor dark on the ground, and the collar a rigid
striped ring. p70's first take drew his head a fifth smaller than the sheet beside it
(rejected, kept in masters/art); the second take with the proportions spelled out is used.
`tools/art/rivet_beat.py` keys the green, finds the twenty figures, levels the deflect row's
dome width with the guard sheet's standing row (p55 x0.651; p70 x0.717 measured, x0.75 used:
his head still reads a little small at the measured value), puts the soles on the baseline and
levels the colour means to the guard sheet (p55 green x0.93; p70 within 4 %).

Wired: `PlayerGuardPose` draws rows past STAGGER from `rivet_beat.png` (same grid, same figure
scale, so the same placement); `RivetBeatRows` says which row a beat takes and in which facing:
- PERFECT: the deflect row (a plain parry keeps the cross-block), so a perfect parry is now a
  different silhouette, not the same block bigger and lit;
- a heavy hit (15 hp or more) from his front half: the hit row, drawn in the facing that looks
  at the blow (it bends away from it); from behind he keeps his own facing and his arms fly;
- death: 5 ticks falling, 7 on his back, then the sprawl cell he keeps (its squash waits for
  it); drawn facing the blow.

Filmed under `--n39=on` (Kronk, humanduel seed 2, 64 px/m) and what it showed:
- t425: the deflect cell came out three times his size. The sheet was not in `RivetRes.X15`
  (the guard sheet is drawn at 1.5 x resolution); added. Then: arms thrown open, collar lit,
  the flare and double ring beside him, held 9 frames by the impact layer. It reads as its
  own move.
- t426-447: **Tonnage stood on the duel.** With one definition the souls' answer now sees a
  timed parry, so a perfect parry in a boss duel with an add in reach is answered by the riding
  soul's strike: Tonnage's whole body stamped beside Rivet, over him and the boss, for exactly
  the 22 ticks the parry had opened (the reel, READY, the counter: unseen). Under my flag the
  souls' STRIKE stays out of an arena where a boss stands (`PerfectStreet.duelling`, one hook
  line in `soul_answer.gd`); the refund and the teal ring on Rivet still pay. Re-filmed: deflect
  t425-429, the teal ring closing on him (thin, hides nothing), his swing from t430, the hang
  at t443.
- My round-1 fit of the boss-pitch guard pose was wrong. A cell log (`GTAI_GRAB_CELLS=1` on
  the frame grabber: sheet, cell and drawn scale of every Rivet card) and the sheets' own
  helmet chords: his standing strip 46 px, the guard sheet 45, walk8 53, run8 52, strike 53-56,
  all drawn at one scale. So the guard was never "2/3 of his size": it has the standing strip's
  head, and his walk, run and strike grids draw the head 1.17 x wider. Round 1 compared two
  stills cropped at different zooms and set x1.5, which made every guard row 28 % bigger than
  his own swings (the staged crouch showed it: helmet 38 px against 25 idle). Now x1.15: the
  rows match the grids he guards out of. Re-filmed in the arena: crouch and idle have one head.
  Left as found, for a repack: in the boss pitch his head grows 15 % when he starts to walk
  (every standing strip, armed or not, against the 8-direction grids). The street pitch's
  sheets agree with each other (65-68 px everywhere).
- Death (press bot seed 1, t665): the fall plays, but he died on Kronk's magnet under a flare
  with the camera moving; no clean film of it yet.

## R2 cycle 4 (02:31 - 02:52): can the street's perfect parry be farmed?

Measure: `node tools/dev/run.mjs perfect_take --bot=average --seed=<n> --waves=3
--guard-bot=<pattern> -- --rivet-feel=on` (the shipped gauntlet bot, headless, three waves of
cops; its guard hand replaced by a pattern, its roll taken away; `PerfectTakeLog` counts).
The gauntlet's default has no `--stance`: the perfect parries here are deflected rounds.

First with the rule as committed (4 ticks of a raise after 24 down):

| guard hand | seed | ticks | turned | perfect | attackers opened | hp lost |
|---|---|---|---|---|---|---|
| hold (never lets go) | 3 | 3627 | 2 | 0 | 0 | 77 |
| mash (4 up, 4 down) | 3 | 5129 | 11 | 0 | 0 | 95 |
| the shipped bot (raises 10 ticks ahead, to be safe) | 3 | 2904 | 15 | 0 | 0 | 46 |
| **tap: blind, 4 up / 24 down** | 3 | 3726 | 6 | 5 | **5** | 96 |
| **tap** | 5 | 3000 | 6 | 6 | **6** | 76 |
| late: a person, 3 ticks ahead, off by up to 5 | 3 | 2999 | 17 | 1 | 1 | 66 |
| late | 5 | 2582 | 13 | 2 | 1 | 24 |
| sharp: 2 ticks ahead, off by up to 2 | 3 | 2788 | 13 | 2 | 1 | 46 |
| sharp | 5 | 2409 | 10 | 5 | 5 | 25 |

Holding and mashing earn nothing, as built. But a blind rhythm at the rule's own edge (every
raise fresh, 4 ticks of every 28 covered) opened 5 to 6 attackers a run where a person's late
read opened 1: in a gunfight the rounds are dense enough that luck beats reading. It could be
farmed. No timing rule can tell a lucky tap from a read on the tick it lands, but a blind
tapper WHIFFS nearly every raise and a reader does not. So the definition gained one line: **a
fresh raise that turns nothing doubles the wait before the next fresh one (48, then 96 ticks)
until the guard turns a round or a blow again.** The same runs with it:

| guard hand | seed | turned | perfect | opened | hp lost |
|---|---|---|---|---|---|
| tap, 4 up / 24 down | 3 | 7 | 0 | **0** | 106 |
| tap | 5 | 4 | 1 | **1** | 44 |
| slow: blind at the new edge, 4 up / 96 down | 3 | 2 | 2 | 3 | 187 |
| slow | 5 | 1 | 1 | 1 | 68 |
| late | 3 | 17 | 1 | 1 | 66 |
| late | 5 | 13 | 2 | 1 | 24 |
| sharp | 3 | 13 | 2 | 1 | 46 |
| sharp | 5 | 10 | 5 | 5 | 25 |

No blind pattern now out-earns a reader: the old rhythm drops to 0-1, the slowest blind rhythm
gets 1-3 while taking two to three times the damage of the late bot (it stands unguarded 96 of
every 100 ticks), and the readers are untouched (1 for the late bot in about 45 s of fighting,
1-5 for the sharp one). What the measure does not say: a late person gets about one opening a
wave, which is little; and every "perfect" here was a round, not a blow (the gauntlet bot does
not guard blows without the duel style). The consumers' tests stayed green with the whiff line
(99 tests in 13 files).

## R2 cycle 5 (02:52 - 03:00): the street on film, his boots

- The gauntlet under `--n39=on` alone (sharp bot, seed 5, the game's own zoom): a round met at
  tick 516. The deflect cell (he is seen from behind there: arms flung open, collar lit), the
  impact layer's star and focus lines held 9 frames, the shooter up the street sparking in his
  stagger, then the souls' teal ring closing on Rivet. All four lanes' answers fire in the
  street from the one event. The star sat on his right half; the clash point is now 0.8 m past
  his edge (was 0.55): re-filmed, it is at his shoulder and the figure is clear.
- His boots (`RivetSway.boots`, `RivetDust`): a sprint (over 8 m/s) that stops inside 6 ticks or
  reverses kicks dust streaks the way he was going; a start out of standing kicks a smaller
  puff behind his heel. First film: nothing to see (3 streaks 2 px wide under the look pass).
  Doubled the size: the start puff reads at the game's zoom (f642-652) and is gone in 14 ticks.
  The skid is unit-tested and NOT on film: the gauntlet bot never sprints.

Gates for this commit (03:01 - 03:16, no edits meanwhile): `run_unit --changed` 7056 passed,
0 failed; `run_scenarios --changed` 63 passed, flags off, no digest moved.

## R2 cycle 6 (03:16 - 03:36): what the rule did to the bosses; the perfect roll; smoke

- Boss fights under `--duel-stack=on` with the single definition, the unify lane's own
  measure (`tools/bosses/numbers.mjs --bots=duel,humanduel --seeds=1-2 --quit=9000
  --game-flag=--duel-stack=on`), against its round-1 table: Kronk duel 50.6 s (was 50.5),
  humanduel 56.5 s (56.5), deaths 0 and 2 (same); King duel 50.1 s (50.1), humanduel 51.6 s
  (51.6), deaths 0 and 2 (same). The tighter freshness (24 down, no waive, not after a break,
  the whiff line) changed none of the eight fights.
- The perfect roll had lost its pop under `--duel-stack`: a boss that answers a perfect roll
  himself sends no opening signal. `RivetBeatGuard` (the guard and defence counters, moved out
  of the view, which was at its 200 lines) reads `BossDefence.perfect_dodges`: the ball pops
  and the opening is his again. Unit-tested; no bot rolled perfectly in tonight's takes, so it
  is not on film in round 2.
- A staged hit (the frame grabber's new `GTAI_GRAB_HIT=<frame>:<hp>:<x>,<y>`: the film tool
  deals the damage, the reaction is the game's), 22 hp from his right-rear while he stood
  bare-handed in the arena: thrown left with his arms out, the impact layer's star on the
  struck side, upright by the 12th tick. It reads.
- The duel bot (Kronk seed 1): deflect at t418, then 28 ticks of READY (t424-452) with a gun in
  his hand: collar pulsing, no crouch (bare hands only), then the answer and its hang at t455.
- Smoke, headless, 1800 frames each, `--n39=on`: quest 1, the prologue, the main menu, the
  gauntlet (legacy controls; `--stance` with the duel style), the arena with Servo and with
  Torque, the melee yard: all exit 0, SCRIPT ERROR 0.

## R2 cycle 7 (03:36 - 03:56): the fall on film, masters, and what the whiff line costs

- Staged takes (the frame grabber's `GTAI_GRAB_HIT`: the tool deals the blow, the game reacts),
  off | on in the arena:
  - a kill from his right at frame 60. Off: standing, then the sprawl, one frame apart. On: he
    topples away from the blow for 5 ticks, lies on his back for 7, then the sprawl. The two
    fall cells came out 15 % bigger than the sprawl they end on (they took the guard fit);
    they now keep the standing strip's size, like the sprawl. Re-filmed: one body, three
    stages.
  - 22 hp from his front at frame 60: the hit cell, drawn facing the blow and bent away from
    it, sheared the way it travelled, the impact star on the struck side.
  - the street pitch's fall is NOT on film: the gauntlet and the melee yard end the run two
    frames after his death in a dev take, so only the boss pitch's cells were judged falling.
    (The street pitch's deflect cell is in the gauntlet take.)
- **The whiff line has a price I did not see in the table.** The humanduel bot's parry at t424
  (Kronk seed 2, `--n39=on`) was PERFECT before the whiff line and is a plain PARRY with it.
  Cause, from the beat log and the input half of my own flag: the bot raises the guard, then
  presses attack under it before the blow comes; the guard gives way to the swing (round 1's
  attack out of a held block), so that fresh raise turned nothing: a whiff, and the next wait
  is 48 ticks. A person who guards early and then swings out of it pays the same. Under
  `--duel-stack` alone (no attack out of block) the eight measured boss fights kept every
  perfect parry they had (9 to 13 a fight) and their lengths. Left as it is, and written up as
  a call: it is the same line that stops the blind tap.
- Masters rebuilt for round 2 (`gtai-masters/n39/rivet`, `frames.json` best first): the boss
  perfect parry (duel bot seed 1: base parry t113 beside the `--n39=on` deflect t418, each
  side aligned on its contact), the same at the arena's own zoom, the street perfect parry in
  the gauntlet, the fall, the front hit, the staged counter stance, the new rows beside the
  guard sheet, the farm table. The three round-1 clips that showed the guard rows at the wrong
  x1.5 were removed.

## R2 cycle 8 (03:56 - 04:02): the roll's ends

- The roll's landing was the faint one of round 1 (16 % low under a figure that is already
  firing). Now 24 % low and 9 % wide for the same 8 ticks, and his boots answer: a puff behind
  him where he pushes off, a bigger throw of dust where he lands. Filmed at the arena's own
  zoom (dodge bot, Kronk seed 1, `--n39=on`, t103-134): the ball leaves a puff at t106 that
  stays where he was; at t126-134 he comes out low with dust at his boots. Small at this zoom,
  and it reads as weight, not as an effect.
- Considered and left: levelling his boss-pitch sheets in code (his walk, run and strike grids
  draw his head 12-15 % bigger than every standing strip, armed or not: pistol strip 48 px
  against 51-58 in its walk grid). Either the grids come down (he gets smaller in most of a
  duel) or the strips go up (every gun's muzzle and held prop moves with them). Both change his
  size on screen under the owner's eye, so it is a call, with the numbers, not a night fix.

## R2 cycle 9 (04:02 - 04:16): the claw chain, and blows in the gauntlet

- The one-frame walk cell between chained claw swings was back in every take (a cell log of
  the duel bot's chain: strike, strike, `rivet_walk8` for one frame, strike; twice in 20
  frames). Round 1's 3-tick hold never held: the bare claw's clip is ended by its reel-in
  (`RivetStrike.reeled_in`, a fixed number of ticks past the last cut) whatever the clip's own
  hold says. Under the flag the reel-in waits for the hold, the claw holds with a gun in the
  other hand too (the duel kit's usual state; round 1 tested bare hands only), and an answer's
  hang adds its 5 ticks. Cell log after: strike cells from f508 to f543 without a break, then
  the run. Looked at as stills (f514-547): one flow. `run_unit --changed` 7062 passed.
- The gauntlet bot that guards BLOWS (`--bot-style=duel`, presses 4 ticks ahead, off by up to
  5), three waves, with the final rule: seed 3: 21 turned, 1 perfect, 1 opened (18 / 0 / 0 with
  `--stance`); seed 5: 14 turned, 0. So a shipped person-like bot gets at most one street
  opening in three waves. It is a rare reward as built; whether that is right is the owner's
  call on the 4 ticks.

## Close, first pass (04:16 - 04:42)

Gates on the tree at `f7f828567`, nothing edited while they ran:
- `run_unit --changed=main`: 7062 passed, 0 failed, 2 skipped.
- `run_scenarios --changed=main`: 63 passed, flags off, no digest moved.
- `lint`: 21 of 22; red: `tool-tests`, five `tools/lib/snapshot.test.mjs` cases. Checked: 8 of
  8 pass with `GTAI_SNAPSHOT_KEEP_MIN` unset, 5 fail with the governor's 15. Not mine.
Then `test_perfect_consumers` (4 tests: the impact layer hears a perfect parry with and
without a duel and never twice, a late parry stays plain, the souls and the squad see a timed
parry): green. REPORT.md is the night's one report.

## R2 cycle 10 (04:42 - 04:50): the street pitch, and a clinch

- The street pitch's hit cell, staged in the melee yard (22 hp from his right while he stood
  with his back to the camera): the cell that faces the blow, thrown left, the flare on the
  struck side, upright by the 12th tick, the same size as his idle (the street sheets agree).
- Batons: the melee yard under `--n39=on --stance=on` with the duel-style bot. Seed 7: 5
  perfect parries in 33 s, each followed by the answer and its hang; seed 3: 1 perfect and 4
  plain; seed 5: 1 and 2. So against blows a person-like bot reaches the perfect parry often;
  against gunfire in the gauntlet rarely (the table).
- Filmed that clinch at the game's zoom: the attacker stands a metre away, so the star, the
  impact flare and the sparks were all on Rivet and the deflect cell showed one arm. The cell
  is now drawn above everything while its brace lasts (5 ticks and the held frames): his head
  and shoulders stand in front of the impact flare. The base's 8-point parry star (another
  layer) still sits on his legs; the impact lane's switch to the small star is its round-2
  work. Checked against Kronk (t418-419): the deflect in front, the souls' ring passing behind
  him, nothing else changed.

# Round 3 (Opus, finish)

Started 13:04. The tree held two uncommitted edits: the journal's corrected cycle times and the
report's hash for `2c96bdb87`. The pose fit for the fall and the staged-hit tool named as the
cut-off step are already in `fef658b69` (`player_guard_pose.gd`, `frame_grab.gd`). Committed
the two edits as they were.

Round-2 list against the journal: 1 done (R2 cycles 1, 5, 10; counter stance staged on film);
2 done (`259c80e06`, `1eb7fcfef`); 3 done (`259c80e06`, `00b99049d`, the farm table); 4 done
(3 of 12 images: deflect, directional hit, two fall cells per pitch); 5 partly: the claw chain
(`f7f828567`), the p55 guard scale (x1.15, `00b99049d`), lean and skid (round 1-2) are done.
Open: blades and guns under the beats (never judged; the rows draw bare claws), a footfall bob
(not built), the skid on film. Those three, in that order.

## R3 cycle 1 (13:04 - 13:40): a weapon in his hand, his boots on film, no bob

- **Blades and guns under the beats.** Staged in the gauntlet (`--start-loadout=weapon_pistol`,
  bot average seed 5, the frame grabber's 22 hp at frame 541 from behind while he walked and
  shot): f542-557 the arms-flung guard row, bare-handed: the pistol vanished for 16 ticks and his
  facing snapped from profile to the back, then both came back. Now, while a weapon is out
  (`rig.gun_out`, any gun or blade), a heavy hit keeps his armed cell and the lean, slide and
  the impact flare carry it. Re-filmed: the pistol stays in his hand, he is thrown forward along
  the blow in profile. A weaker picture of the hit than the arms-flung row, but one body. The
  deflect keeps its row (the base's guard pose drops the weapon already), the fall too (he drops
  it). Test: `test_rivet_beat_rows` (an armed heavy hit keeps his cells, the push stays, the fall
  still plays).
- **The skid on film, and it had never fired.** A new staging hook, `GTAI_GRAB_STEER` (the
  frame grabber holds the stick and named actions over frame spans), and a position log per
  saved frame. A staged sprint right, a dead stop, a sprint left, a reversal: skids 0, starts 0.
  His position tick by tick: a dead stop sheds 0.6 m/s a tick (9.3 to 0 in 15), the reversal
  and the sprint start 0.4 a tick. Round 2's rule wanted all but 35 % of a sprint gone in 6
  ticks (it needs 11) and 3 m/s in 6 ticks from standing (2.4): its unit tests fed step changes
  the sim never makes. Now: a sprint that sheds 3 m/s within 8 ticks or turns round skids; 2 m/s
  from standing within 8 is a start; letting go of sprint with the stick held (to the 6.75 walk)
  is not a skid. Re-filmed: start f105, stop f156, start f196, reversal f244, each kicks its
  dust. The streaks are small and grey at the game's zoom: weight, not an effect. Test:
  `test_rivet_boots` gets the measured curves (stop, start, reversal, sprint let go).
- **Footfall bob: not built** (decision line): the owner asked twice for less bounce (n11, n31).
- Masters: `r3_armed_hit_slow_before_after.mp4`, `r3_skid_stop_and_reversal.mp4`,
  `r3_skid_cells.png`.

## R3 close (13:50 - 14:15)

Committed `585af6b69` (the hook's lint: 22 of 22). Gates on that tree: `run_unit --changed=main`
7068 passed, 0 failed, 2 skipped; `run_scenarios --changed=main` 63 passed, flags off, no digest
moved. The round-2 list is done: items 1-4 in round 2, item 5 finished here (blades and guns
under the beats, the skid on film and fixed, the bob declined by decision). REPORT.md is the
night's one report; `frames.json` carries the round-3 takes. Nothing of mine is running.

# Round 4 (verdict)

Fresh Claude Opus 5.5 session, 18:07. The owner approved every call (all "keep"). Brief order:
1. one size in the boss pitch; 2. guard and deflect keep a held weapon; 3. film the counter stance
and the blades under the beats; 4. the claw chain's idle frame after a finisher, the guard's own
scale factor; 5. `--n39=on` now implies `--stance=on`: a gauntlet wave under the umbrella alone.

## R4 cycle 1 (18:09 - 18:30): one size in the boss pitch

- **Sheet census** (every sheet's alpha figures, helmet = 90th percentile chord of the top fifth,
  silhouette = sqrt of the area, in sheet px at one drawn scale; then x the pitch's height / 110 / res
  for metres). p55: standing strip helmet 50, guard 50, armed strips 51-56; walk8 59, run8 58, armed
  walk grids 60; figure height 159 (strip) against 165 (grids). Silhouette bare 81 against 97
  (x1.20). p70 agrees with itself: helmet 73-78 everywhere, silhouette 110-113. In p70-equivalent
  units the p55 grids are 5 % over the street, the p55 strips 13 % under. Looked at side by side
  (`gtai-masters/n39/rivet/r4_one_size_boss_pitch_cells.png` is the in-game version): the p55
  strips are a slimmer build with longer legs, not a smaller copy; the grids are the street's build.
- **Decision**: his size is the grids'. Every p55 one-row card is drawn x1.15 (`RivetFit`, one
  number): helmet within 2 % of the grids', standing figure about 10 % taller (the legs). Previewed
  x1.0 / 1.10 / 1.14 / 1.17 beside the walk cell first; 1.14-1.17 read as one robot, 1.10 still
  small-headed. A draw scale on the card, not RivetRes.of: that density also maps the muzzle,
  foot-pad and recoil tables in sheet px, and every published point (HeldMuzzle, the smear) is
  card-local, so it rides the card's scale.
- Hooks: `rivet_frames.gd` (the card scale line), `rivet_thrust.gd` (two lines), `move_cells.gd`
  (one), `player_guard_pose.gd` (FIT gone: the guard and every beat row take RivetFit, the fall rows
  too: they end on the standing strip's sprawl cell, now x1.15 as well). Brief item 4's "guard
  sheet's own factor" is folded in here.
- Filmed Kronk humanduel seed 2, `--n39=on --stance=on --warm-kills=on`, `--rivet-feel=off | on`:
  off, the standing cell at t384/t472 is the small pink figure between big-headed walk and strike
  cells; on, every standing, guard, walk and strike cell has one head. Masters:
  `r4_one_size_boss_pitch_slow_before_after.mp4`, `r4_one_size_boss_pitch_cells.png`.
- Test: `test_rivet_fit` (base 1.0; p55 1.15 under the flag and the umbrella; explicit off wins;
  a grid keeps its size). Selected tests 30/30.

## R4 cycle 2 (18:30 - 19:25): a guard that keeps a blade

- Staged in the gauntlet (no bot): `--start-loadout=weapon_<w>`, the frame grabber presses
  `weapon_next` at f200 and holds `guard` f300-440 (`GTAI_GRAB_STEER`), and a new staging hook
  `GTAI_GRAB_PERFECT=<frame>` tells his view a perfect parry landed. Base: the weapon goes the
  moment the guard comes up, not in the beats: `ArenaRigs._gun_shown` stows any weapon while the
  guard blocks attack, and the rows draw bare claws.
- Tried first, his own armed cells (round4.md: code poses on existing parts first). A gun's
  reload strip (gun tucked at the chest): reads as a reload, and it is a paler, taller sheet
  than his eq cells. A blade's wind-up cell: reads as the strike's tell and snaps his facing from
  his back to profile. Both filmed worse than the bare guard; reverted.
- Then the held part (the weapon's own painted sprite in RivetHeldView, hidden while the card owns
  the weapon) placed in the guard pose's pincer: a table per pitch, row (lift, crouch, cross-block,
  deflect) and facing, read off the sheets on a 20 px grid; the angle from the row and the side
  the pincer is on; drawn over the pose. Three fixes on film: the part's cream paper rim (child
  sprites) hidden; its print material dropped (a pale cut-out); a rust tint (the parts are painted
  pale for the old top-down look). A 1.6x size took the katana past his helmet: back to 1.0.
- Guns: the street pitch's held part is a top-down view; raised in the pincer it read as a canister.
  So guns keep the base (stowed under the guard, which also holds his fire); blades keep the blade
  (`pilot.wielding()`). Filmed katana and chainsaw at p70: the blade goes down (lift), across
  (crouch), up (cross-block); the staged perfect deflect throws it out with the collar white.
  p55 anchors are measured but not filmed (the arena take runs its own Rivet bot; the loadout
  did not come out in the staged run).
- Masters: `r4_blade_guard_slow_before_after.mp4`, `r4_blade_guard_cells.png`.
- Test: `test_rivet_guard_prop` (rows, the pincer and its mirror, drawn over the pose, the part's
  own look back off the guard, flag off inert).

## R4 cycle 3 (19:25 - 19:35): the counter stance and the beats with a blade, filmed

- Staged in the street (gauntlet, no bot, `--n39=on --stance=on --warm-kills=on`): the counter
  stance at f320 (`GTAI_GRAB_OPEN`), a 22 hp blow from his left at f400 (`GTAI_GRAB_HIT`), bare
  and with the katana. Bare: the crouch row for the 65 ticks, collar lit; the blow throws his arms
  with the impact flare on the struck side. Katana: the blow keeps his katana cell (round 3's
  rule holds), but the counter stance was only a collar glow: the crouch was bare-handed only.
- Fix: a held blade takes the crouch too (`RivetBeatsView`: posed = bare or a blade out); the
  crouch row now carries the blade raised in the pincer (cycle 2's prop). Re-filmed: crouched,
  collar lit, blade up, then the hit on his katana cell.
- Masters: `r4_counter_stance_and_hit_street.mp4`, `r4_counter_stance_and_hit_cells.png`.

## R4 cycle 4 (19:35 - 20:15): the claw chain after a finisher

- Real waves, no staging: the gauntlet, `--bot=average --bot-style=duel`, `--n39=on --stance=on
  --warm-kills=on`, the frame grabber logging every frame's cell without pngs (new: no
  `GTAI_GRAB_OUT` = the cell log alone) plus, for the hunt only, the combo's hit, tick and
  finisher state. Seed 3, three waves: no finisher (two perfect parries, one answer whose hang
  held its strike cell into his run: clean). Seed 5, five waves: six finishers, two chains.
- Cause, in the log: a finisher cuts its swing short (`StanceFinish.step`: tick_in 12 -> 25, the
  combo ends the next tick) while his drawn claw clip runs on. Bare-handed that is fine (the
  strike cell holds until the next finisher, f1007-1014). With a gun carried the combo's end gives
  the gun back (`ArenaRigs`: claws only while the melee is busy), and the card showed the gloria's
  aim cell for 15 frames between two claw finishers (f4974-4988).
- Fix (`RivetGuardProp.claw_clip`, one hook line in `arena_rigs.gd`): under the flag the claw keeps
  the stage while his drawn claw strike runs. Same seed again: the follow-through holds to f4980,
  he runs to the next foe with the gun out, the next finisher at f4989. The general seam (after an
  ordinary claw swing he shows his idle cell during the sim's recovery) is n33 04h's reel-in, the
  drawing following the sim: left as decided.
- Brief item 4's second half (the guard sheet's own scale factor) went in cycle 1.
- Master: `r4_finisher_chain_cells.png` (after; the before is the cell log above).

## R4 cycle 5 (20:15 - 20:30): a real wave under the umbrella; the fall in the boss pitch; close

- `--n39=on` implies `--stance` here only with `--boss` (DuelStack.imply): the unify lane's round-4
  change brings the street; my waves ran `--n39=on --stance=on --warm-kills=on`, which is what the
  umbrella will give. Seed 3 (3 waves): 2 perfect parries, 9 blocks, 11 hits; seed 5 (5 waves):
  4 perfect parries, 1 timed parry, 6 finishers. Filmed seed 5 f4930-5010, unstaged: the deflect
  row f4948-4959 under the impact layer's held frames, the souls' ring, the finisher chain.
  Crowded (the base's 8-point star on his legs, debris over him) but it reads.
- The boss pitch fall after cycle 1's fit: a staged kill (Kronk arena, `GTAI_GRAB_HIT=300:999`):
  the fall rows draw at the fitted scale (0.664 with the beat's pop) and land on the sprawl at
  the same factor. One size through his death too.
- Masters: `r4_street_wave_perfect_to_finisher.mp4`, `r4_street_wave_perfect_cells.png`;
  `frames.json` has round 4 on top.
- Images: 0 of 8 used (see the report: generated gun-guard cells are a call).
- Gates on `6e927e83a`: lint 23/23; `run_unit --changed=int-n39` 7362 passed, 0 failed, 2 skipped;
  `run_scenarios --changed=int-n39` 71 passed, flags off, no digest moved. Nothing of mine running.
