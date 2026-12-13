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
