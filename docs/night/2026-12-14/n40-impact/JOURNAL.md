# n40 impact: JOURNAL

Lane: hits and deaths. Flag `--impact-n40` (also on under `--n40=on`; `--impact-n40=off` wins).
Worktree `gtai-wt/n40-impact`, branch `n40-impact`, cut from `int-n40` `af74b436e`.

## Design note

- **What I saw on main under `--n40=on`** (windowed gauntlet, seed 1, bot average, 2400 frames,
  `--hitch-log`, a timing probe in `GroundDropShowcase._outline`): the n39 `StripReadback` keeps ONE
  strip, and the dropped rifle's own showcase picture is read right after the body's strip, so the
  kept copy is replaced at once. The second death on the same strip read it back again anyway:
  `cop_patrol_smg_stitch` 21.7 ms (frame 479) and 22.6 ms (frame 585), `dead_contractor` 14.4 +
  12.3 ms, `cop_patrol_pistol_snap` 24.6 ms, and 2.2-3.0 ms of polygon trace even when the pixels
  were kept. Eleven lookups, about 110 ms of main-thread work, every one on the frame of a kill.
  On the hitch log: frames 480, 586, 1573, 1628 at 35-50 ms wall.
- **Worst things a player notices in my area:** (1) the kill-frame stutter when a dropped gun lands
  beside a body (the moment a kill should feel heaviest is the one that drops a frame); (2) the
  King's perfect-parry beat crowded under all of n39 (next cycle: refilm, then one flare, one
  deflect, one star, one teal ring); (3) hits on foot in free roam (only if the roam lane lands).
- **Approaches weighed for (1):** keep more strips in memory (an LRU of 35 MB images: memory, and the
  first read stays); read on a worker thread (n39 found the readback not thread-safe here); read
  every strip at load (25 ms each times 166 strips: a 4 s load); trace from the source PNG at
  runtime (the PNGs are not in an export). **Chosen:** an offline bake. `KillOutlineCensus` names
  every strip cell `_outline` can ask for from the data (signature_kills grids, every `*_fall.png`,
  the plan dead strips, the pickup showcase and the ground rifle); a dev scene traces each with the
  same function the game uses (`KillOutlines.measure`, moved out of the shared file) and writes
  `data/generated/kill_outlines.json` (polygons as base64 int16, canonical JSON, md5 per strip).
  At runtime the lookup is a dictionary read and a decode (40-90 us). A miss (a new strip, or a
  size change) falls back to the read, so nothing breaks when art moves; a unit test fails on a
  stale md5 and names the re-bake command.

## Cycle 1 (00:38-01:10): the baked outline table

- Built `KillOutlines` (measure / bake lookup / encode), `KillOutlineCensus`, `ImpactN40` (flag),
  the bake (`node tools/dev/run.mjs bake_kill_outlines --windowed`), the flag row, one hook in
  `GroundDropShowcase._outline` (the trace moved to `KillOutlines.measure`; the shared file is 9
  lines shorter) and one in `FightWarm.attach` (the table parses behind the load).
- **The bake must run windowed.** The plan dead strips (`plan/dead_*.png`) are VRAM-compressed; a
  verification probe in a windowed game (baked vs the live GPU read, every lookup) said `same=true`
  for all eleven lookups only after the probe decompressed like the game does. The bake refuses to
  run headless anyway: a headless run loads another of the import's formats.
- 166 strips, 825 cells, 1.04 MB. Bake 12.7 s.
- **Measured** (same line as the design note, 2400 frames): every lookup baked, 37-87 us each
  (was 2.2-24.6 ms). Hitch frames: 480 41.0 -> 29.4 ms wall (what is left is a pipeline compile),
  586 34.9 -> gone, 1573 50.5 -> gone, 1628 36.1 -> gone, 1572 26.1 -> gone. Frames over 25 ms in the
  run: 36 -> 30; their summed wall 1384 -> 1082 ms. Left: 2317-2318 (script, not an outline: the
  lookup there took 64 us) and the wave-2 cluster at ticks 1402-1491 (script/pipeline, not mine yet).
- Gates: `run_unit --changed` reached the FULL suite (the flag table feeds the LaunchArgs autoload):
  7456 passed, 0 failed, 3 skipped. Lint: gdformat (my test, fixed) and debt-ratchet (fight_warm past
  200 lines: trimmed its header by one line; the dev bake scene: accepted as a deliberate rise) were
  the two reds; every other check ok. No sim code moved (`sim: false`, view only).

## Cycle 2 (01:12-01:40): the King's perfect-parry beat, one picture

- **Filmed under `--n40=on`** (`tools/bosses/take.mjs --boss=king --bot=duel --ppm=48`, seed 1): perfect
  parries at ticks 256, 550, 734, 1028, 1447. Stills 255-262, then the same with `--impact=off` and with
  `--rivet-feel=off` to name every mark. On the beat, from three layers: the impact row's clash flare
  (a long four-point star at Rivet's guard edge), its 30 sparks and 12 focus lines, AND its double ring
  (3 m, 13 ticks); BossParryFlash's nine-point star AND its ring (16 ticks, growing round Rivet's shins);
  Rivet's own blade sweep (rivet-feel, the deflect); the soul chain round the King (teal). Two white rings
  over two more circles (the chain, the King's own thin tell ring at 255-256) is what read as crowded:
  four concentric circles in five ticks, the eye cannot find the contact.
- **Change (flag on only):** `ImpactN40.quiet_ring("perfect")` skips ClashArt's ring for the boss perfect
  row (the street's `perfect_street` row keeps its one ring); `ImpactN40.parry_ring(perfect)` skips
  BossParryFlash's ring on a perfect parry (a plain parry keeps ring and star). Hook lines:
  `clash_art.gd` 1 line, `boss_parry_flash.gd` 1 line + indent.
- **On film (after):** 256 flare and sparks at the guard, the small star at his shins, focus lines; 257
  the chain closes; 259-260 the deflect sweep under the answer's spray at the King's hand. One flare,
  one deflect, one star, one teal ring. The King's own thin ring at 255-256 is his tell (both arms, the
  bossart / duel lanes' drawing), left alone.
- Held frames untouched (owner plays first). Takes: `c2_king_perfect_beat_before_after.png`, `.mp4`.
- Tests: `test_impact_n40_beat` (4). 12/12 with the outline tests.

## Cycle 3 (01:40-01:55): hits on foot in free roam (the roam lane's fight)

- The roam lane landed `n40(roam)` `d1643d80a` on its branch. Applied its diff to my tree only for a
  take (`git apply`, filmed, `git apply -R`; nothing of it committed here): `tools/film/take.mjs
  res://dev/n40_roam/roam_probe.tscn -- --n40=on --roam-take=pin`, frames 1020-1859.
- **How it reads:** the roam fight is drawn by quest 1's `CollectCallView`, so it already carries the
  shared hit feel: FxView (TypeSparks -> ImpactFx), FeelCam + MeleeFeel (camera kick and stop on the
  city view), the kill views and the blood. On film the claw kill reads as in the gauntlet: the cream
  swipe, blood, the officer falls and lies in his pool. Rounds are small amber tracers; a hit on Rivet is
  a small white spark. The city camera is farther out than the gauntlet's, so every mark is smaller, but
  they are sized in metres and stay in proportion to the bodies.
- Nothing to fix on my side tonight: no hook needed, nothing misses. Still: at the city zoom a deflect
  star is about 8 px; if the owner finds the roam fight hard to read, the answer is the roam camera's
  zoom while a pocket is open (the roam lane's call), not bigger marks. Still: `c3_roam_fight_claw_kill_tiles.png`.

## Cycle 4 (01:55-02:35): the rest of the first-kill stutter

- Looked for the next worst hit or death on film (gauntlet take, frames 420-1739, n40 on). Read: the claw
  kill reads (cream swipe, blood fan, the body lies with its pool at the head); a blood blot beside each
  corpse is a little detached but reads as blood. Nothing I would change by eye tonight. What a player
  still FEELS is the first kill: frame 480 (tick 470) stayed a 29-71 ms frame after cycle 1 ("pipeline").
- Cause, verified: a `--verbose` run lists every resource load and its thread. After wave 1 starts, 21
  loads still ran on the main thread around the first kill: `showcase/p70/assault_rifle.png` (the
  dropped rifle's picture), `plan/dead_contractor.png` and `p70/contractor_card.png` (asked when
  GroundDropShowcase measures the body), `p70/rivet_guard.png`, and the cue sounds SoundBank loads on
  first play (`kill_punch_0x`, `blood_spurt_01`, `impact_metal_0x`, `impact_concrete_01`, pistol shots,
  footsteps). `SoundBank.prewarm` exists but nothing calls it. A test with the ground drop switched off
  until frame 700 kept the 480 hitch, so it was not the drop's draw alone.
- **Built** `FirstKillWarm` (kills folder): at FightWarm's attach, with the pass on, a worker is asked
  (`ResourceLoader.load_threaded_request`) for the pickup picture, the quest dead strip and card,
  Rivet's guard strip and every sfx file (80 files, 5.6 MB); the consumers' own `load()` then finds the
  resource loaded. Same resources, same pixels and sounds; only when the load runs moves. FightWarm's
  hook stays one line (`FirstKillWarm.attach`: the outline parse and the ask).
- **Measured:** `--verbose`: main-thread loads after wave 1 starts 21 -> 0. Hitch log, two runs an arm
  (frames 300-900): off 11 / 3 frames over 25 ms (356 / 104 ms summed; frame 480 at 71 / 46 ms, 586 at
  43 / 32 ms) -> on 0 / 2 (0 / 50 ms; two 25 ms frames at 636 and 641). The pipeline at 480 went with
  the loads (an upload in the frame, not a shader). Table: `c4_first_kill_stutter_table.txt`.
- Tests: `test_first_kill_warm` (4). 19/19 with the lane's other tests.

## Cycle 5 (02:10-02:40): quest 1 never had the kill warm at all

- Found while looking for where else the first kill stutters: `FightWarm.attach` is called only from
  `dev/bench/fight_frames.gd` (FightFrames), i.e. by the dev entries (gauntlet, arena, survival, range).
  Quest 1 (`boot/quest1.tscn`, the owner's play line and a shipped mode) mounts none of it, so every
  first kill there decodes its strips and loads its sounds on the kill's frame. `--warm-kills` (on by
  default since the n39 verdict) has done nothing in the game's own fights.
- **Built:** `FirstKillWarm.mount(parent)`: with the pass on, `FightWarm.attach(parent)` (quest 1 keeps
  `session.stage.arena`, the path FightWarm reads). One hook line in `boot/quest1_game.gd` `_casts()`.
  Also added the rounds' hit cells (`GunFxImpactCells`: `impact_dust.png`) to the warm list.
- **Measured** (`--verbose` quest 1 clip to Dock 9, stills 13700-13840, n40 on): main-thread loads after
  "quest1: started" 45 -> 30. Gone from the main thread: the dead strip, the contractor card, the pickup
  picture, the kill / flesh / nailgun / panic sounds. Left: HUD art, Rivet's Gloria strips, the soul's
  pose sheets, the cast portraits (other lanes' first uses, not a kill), and `contractor_hit.png` and
  one cop run strip, which the clip reaches before FightWarm's 20-frame scan (the clip jumps ticks; in
  play a kind stands for seconds before it is hit).
- Not measured as frame times: the quest clip tool steps ticks without real-time frames, so a hitch log
  there means nothing. The load list is the evidence.
- For the director: the roam lane's free-roam fight (`boot/roam_world.gd`) has the same gap; one line
  `FirstKillWarm.mount(<node with session.stage.arena>)` or a `FightWarm` node with its arena would
  close it after the merge. Not done here (their file, their branch).
- Tests: `test_first_kill_warm` 7.

## Cycle 6 (02:25-02:45): the prologue too (the game's first fight)

- `FightWarm.attach(parent, given)` takes an arena (the prologue keeps `stage`, not `session.stage`);
  `FirstKillWarm.mount(self, stage.arena)` is one hook line in `boot/prologue/prologue_game.gd`
  `_open_view`, after the overlays.
- **Measured** (`res://boot/prologue/prologue.tscn -- --bot --seed=1 --n40=on`, 3600 frames, windowed,
  `--verbose` + `--hitch-log`, `--impact-n40=off | on`): main-thread loads during the fight (after the
  view): the warden's hit / attack / fall strips, Rivet's strike and guard strips, `foe_warden_01.wav`,
  the dead strip and card, two cop strips -> none of those left (only the yard's dressing at the load,
  and walk sheets of kinds that stand from the first frame). Frames over 25 ms after frame 60: off 7
  (258 ms summed: 2190 30, 2194 26, 2195 29, 2208 57, 2451 34) -> on 3 (101 ms: 81 and 97 are the
  load, 2194 one 29 ms pipeline left). The first kills of the game (frames 2190-2208, 2451) no longer
  drop frames, except one.
- Tests: related suites 34/34 (fight warm, prologue game, quest 1 campaign / kill feed).

## Cycle 7 (02:45-03:00): one hook for every shipped fight

- Moved the mount from `Quest1Game._casts` and `PrologueGame._open_view` into `CollectCallView._ready`
  (one line, `FirstKillWarm.mount(self, _stage.arena)`): quest 1, the prologue (`PrologueView` extends
  it) and the roam lane's free-roam fight (`RoamWorld.add_view` binds a CollectCallView) all draw
  through that view, so the roam fight gets the warm on merge with no edit to the roam lane's files.
  Net shared edits: `collect_call_view.gd` +1, `quest1_game.gd` and `prologue_game.gd` back to main.
- Re-measured through the new hook: prologue bot, frames over 25 ms after the load 7 -> 0 (only the two
  load frames 81, 97 remain), its fight's strip and sound loads all on the worker; quest 1 clip
  main-thread loads after "started" 45 -> 29.
- Also seen on the robot-mob take (`dev/n39_impact/street_take`, 48 px/m): a violet eight-point star
  outline round the shield robot and a translucent vermilion lane painted on the floor ahead of an
  attacker. Neither is mine (squad / foes / hud); violet is outside the colour law and a floor lane is
  what the combat doctrine says no to. Named in the report for the director.
- The view's own unit tests bind no stage (`test_story_forms`, `test_story_voice`: 5 red in the
  `--changed` run, `_stage.arena` on null). The hook now passes `_stage` and `FirstKillWarm.mount`
  reads its `arena` only when there is one (an unsafe Variant cast was a parse error: fixed with a
  typed Object read). Related suites 33/33; the prologue re-run: the same loads on the worker, frames
  over 25 ms after the load: one (2194, 26 ms pipeline).

## Cycle 8 (02:45-02:55): the answer on Kronk (tried, reverted)

- n39's still-weak: the answer lands over Rivet when Kronk stands right behind him. Built `AnswerClear`
  (walk the answer / riposte burst along Rivet -> boss until its core clears Rivet's card, via an
  `along` direction on `RivetCard.clear_of`), filmed Kronk (duel bot, 48 px/m, ticks 455-463) off | on.
- **On film it changed nothing visible**: in this take Kronk stands south of Rivet and the answer's
  chest point is already just outside Rivet's card plus margin, so nothing moved; what sits on Rivet's
  knees at 459-462 is the perfect parry's own flare still burning (9 ticks from 455) under the answer's
  spray. Reverted (both files back to main, the new file deleted): a move I cannot see is not a fix.
- What the same pair DOES show: cycle 2's ring cut works on Kronk too (top: the perfect row's double
  ring and the parry star's ring over his chest at 456-462; bottom: gone). Still:
  `c8_kronk_perfect_and_answer_before_after.png`. Left over on the beat in both arms: a small white
  dial with a teal needle at his chest (459-462), the duel's own opened read, not an impact mark.

## Cycle 9 (02:55-03:15): no double warm in the dev entries; boss-duel frame times

- `GauntletView` (and the prologue's view) extend CollectCallView, so under n40 the gauntlet got two
  FightWarm nodes (its entry's, via FightFrames, and the view's): every strip list built twice at the
  attach. `FirstKillWarm.mount` now defers one frame and mounts only when no FightWarm in the tree
  already warms that arena; it logs which. Gauntlet: "the entry's own FightWarm warms this fight";
  prologue: "kill warm mounted"; the prologue's frames over 25 ms after the load still one (2194, 27 ms).
- Boss duel frame times (King, duel bot, 900 ticks, `--hitch-log`, impact-n40 off | on, two runs each):
  the take scene's script phase sits at about 15 ms a frame, so frames hover at the 25 ms line and the
  count swings (off 198 / 189, on 53 / 21; summed 7.0 / 6.1 s -> 2.4 / 0.6 s). The slow frames are the
  same ~31 ms in both arms. I do not claim this as a gain: the arm difference is consistent across two
  runs, but I have no cause for it (the ring cut alone draws two arcs fewer for 13-16 ticks a parry).

## Cycle 10 (03:15-03:30): the last pipeline frame at the game's first kill

- After cycles 4-7 the prologue's first kill still had one 26-29 ms frame (2194, cause "pipeline",
  1 pipeline built): a GPU pipeline compiled for a shader first drawn at the death.
- **Built `ShaderWarm`** (kills folder, mounted from `FirstKillWarm.attach` with the FightWarm): a
  CanvasLayer under everything (layer -100) with one 4 px square per hit / death shader
  (`plate_recoil`, `kill_char`, `robot_overload`, `ink_line`) and a `clip_children` pair (the masked
  deaths), at 1 % alpha in the top-left corner, for 3 frames, then freed. Headless: none (nothing
  draws; the dummy renderer's compiler also logs an error on these shaders, which a unit test caught).
- **Measured** (prologue bot, two runs, frames over 25 ms after frame 60): before 81, 97 (load) + 2194
  (27 ms pipeline) -> run 1: 81, 97 + 1166 (29 ms "script", Rivet's first dust beat, not a kill);
  run 2: 81, 97 only. The first kill's pipeline frame is gone in both.
- Tests: `test_shader_warm` (4), 21/21 with the warm suites.

## Cycle 11 (03:30-03:45): the roam fight through the view hook; the keeper chart

- Applied the roam lane's branch diff again for a run only (`git apply`, run, `git apply -R`):
  `dev/n40_roam/roam_probe.tscn -- --n40=on --roam-take=pin`, 2000 frames: the log says "impact: kill
  warm mounted", so their fight gets the warm on merge with no edit on their side. Frames over 25 ms
  after frame 200: 0 with `--impact-n40=off` and 0 with it on (the pin take's kills did not stutter
  on this machine either way): no gain to claim there, no harm.
- Final gauntlet numbers (the whole stack, two runs an arm): off 3 / 3 frames over 25 ms (115 / 124 ms:
  466, 480 at 51-57 ms, 586 at 39-42 ms) -> on 0 / 1 (466, 29 ms). Chart for the owner:
  `c4_first_kill_frame_times.png` (gauntlet and prologue, off | on); frames.json rewritten best first.

## Cycle 12 (03:35-03:50): the first kill's own handler

- Gates while waiting: `run_scenarios --changed=int-n40`: 41 passed (no digest moved).
- Frame 466 (the first kill's frame, 25-29 ms in about half the gauntlet runs) traced with a timing
  probe round `KillView._on_killed` (not committed): the FIRST kill's handler costs 5.1-5.3 ms, every
  later one 0.5-0.8 ms. A second probe: `KillTrackRows.of` parsing signature_kills.json's extra rows
  on first use is 4.7 ms of it.
- **Built:** with the pass on, `FirstKillWarm.attach` parses them at the fight's attach. Measured: the
  first kill's handler 5.1-5.3 ms -> 0.65 ms. Test added (off: not parsed at the attach).

## Cycle 13 (03:50-04:05): the answer takes the beat over (Kronk)

- From cycle 8's film: what sat on Rivet's knees during Kronk's answer was the perfect parry's own flare,
  still burning (9 ticks), under the answer's flare: two four-point stars stacked.
- **Built:** with the pass on, `ImpactN40.over` (called where ImpactFx appends a burst, same line count):
  when an answer lands, any boss `perfect` burst whose flare still burns gets `cut_tick` and ClashArt
  stops drawing its flare from that tick. Its sparks, focus lines and the held frame are untouched.
- **On film** (Kronk, duel bot, 48 px/m, ticks 456-462, off | on): before, 459-461 show two stars (one on
  Rivet's knees, one on Kronk's chest) inside the two white rings; after, one star on Kronk's chest, no
  white rings, the teal chain. `c8_kronk_perfect_and_answer_before_after.png` replaced with this pair.
- Tests: `test_impact_n40_beat` +3 (7); all 16 impact suites 110/110.
- Then the "dial" left on Kronk's chest (cycle 8's note): traced on a zoomed still. It is mine: the
  answer row's cream ring at the ground point, with the soul's teal strike stroke running through it.
  With the pass on, an answer after a boss perfect parry now draws no ring (`ClashBurst.ring_cut`, set in
  `ImpactN40.over`; a street answer after `perfect_street` keeps its ring). Filmed off | on: 459-462 now
  one star, the sparks, the teal stroke and the teal chain; no white circle left on the beat. Test +1.

## Close gates (03:45-03:55, at `ff3df6b3c`)

- `node tools/lint/lint.mjs`: all 23 checks pass. `run_unit --changed=int-n40`: 767 passed, 0 failed,
  1 skipped. `run_scenarios --changed=int-n40`: 41 passed (no digest moved). Report written.

## After the gates (04:00-04:15): quest 1 in real time

- `dev/bench/quest1_frames.gd --from=13000 --frames=1200` (quest 1 fast-forwarded to Dock 9 by the
  scripted pad, then 1200 one-tick frames timed; windowed, contended machine), `--n40=on`, impact-n40
  off | on: frames over 20 ms 6 -> 4 (the two start frames in both; 265 at 24 ms and 279 at 20 ms gone;
  271 and 412 at 23-25 ms in both), max 51.8 -> 41.8 ms (frame 2, the start), p99 14.5 / 14.7 ms. A
  small gain at Dock 9: the fast-forward has already loaded most of what the fight uses before the
  timed frames begin, so this bench cannot show a quest's FIRST kill. No code changed after the gates.

## Director's item (04:00-04:15): the robot waves' arrival hitch

- Play-pass: robot waves arrive with a one-frame 40-61 ms hitch named as `arena_robot_rigs.gd`. Timing
  probe in `ArenaRobotRigs._pose_fighter` (not committed), 90 s gauntlet, seed 1, `--n40=on`: the
  first frame of each new street kind costs `NewFoeCard.show_rig` 37.4 ms (pouncer), 51.5 ms (winch),
  39.8 ms (lobber): `NewFoeCard.setup` does `load("res://features/combat/foes/art/<kind>.png")` on
  the main thread. The first robot rig of a fight also builds in 7.7-9.3 ms (later ones 0.5 ms).
- **Built:** the four new-foe card sheets (`NewFoes.KINDS`) join `FirstKillWarm.paths`, asked of a
  worker at the attach. Probe after: `show_rig` on arrival 0.1 ms.
- **Measured** (frames over 25 ms at the arrival frames, 90 s gauntlet, two off runs, two on runs):
  pouncer 1480: 96 / 73 ms -> 51 / 50 ms; winch 2500: 70 / 58 -> 32 / 35; lobber 3275: 76 / 79 -> 38 /
  41. Whole-run counts swing with the machine (off 264 / 67 frames over 25 ms) and are not compared.
- **What is left is not a load:** the arrival frames are now "flush"-bound (32-51 ms): the rig and card
  build of a new kind and its first draw. Tried drawing each sheet once (a 4 px region, as soon as the
  worker had it) to move a texture upload: no change (50 / 35 / 41 ms), reverted. Stopped there, as
  asked: the rest is a build on the arrival frame, not something a warm-up moves.
- Night off: the new kinds do not spawn; the off-night robot hitch the play-pass also saw is not
  covered by this change (thug / gunner cards go through StreetStrips, which FightWarm already warms).
- Test +1 (`test_first_kill_warm`: the four sheets listed); 23/23 with the warm suites.
- Close gates re-run at `e51c0066e` (04:20): lint all 23 pass; run_unit --changed=int-n40 768 passed, 0 failed, 1 skipped; run_scenarios --changed=int-n40 41 passed.
