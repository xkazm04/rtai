# d40 frames: journal

Opus 5.5, 2026-12-14 from 09:07, worktree `gtai-wt/d40-frames` (branch `d40-frames`, from main `b347063fa`).

## Design note

- On main the game's own fights never warmed their kills: the n40 warm (FirstKillWarm, ShaderWarm, the baked
  outlines, the kill rows parse) sat behind `--impact-n40` (off). Measured on main, windowed: the prologue's first
  kills drop 3 frames (26-47 ms, two runs alike), quest 1 at Dock 9 13 frames over 25 ms (25-44 ms).
- The play-pass's stutter-by-node (n40 tooling) names the rest, night on or off: `arena_robot_rigs.gd` 42-55 ms as
  a robot wave arrives (a rig and card built on the spawn frame), `draw: fx_ground.gd` 26-40 ms (the ground FX's
  first dropped gun reading a kill strip back from the GPU for its outline: the baked table fixes the ones it
  holds, but only with `--impact-n40`), `character_rigs.gd` 16-30 ms, the King's opening.
- Chosen, in order: (1) the warm parts on by default through one gate (`ImpactN40.warm()`, following
  `--warm-kills`), the look cuts stay flagged; (2) the robot rig and card built ahead / pooled, after a probe
  names the cost; (3) what the ground FX still redraws on a kill once the outlines are baked; (4) the King.
- Every change here is timing only: headless (scenarios) runs none of it, so no digest may move.

## Cycle 1 (09:07-): the kill warm on by default

- Read: VERDICT (impact call 1, shared call 3), n40 impact and tooling REPORTs, the play-pass's
  stutter-by-node addendum (`gtai-masters/n40/tooling/02_gauntlet_stutter_by_node.txt`).
- The n40 warm parts all asked `ImpactN40.on()` (`--impact-n40`, default off): `FirstKillWarm.mount`
  (the hook that gives quest 1, the prologue and free roam a FightWarm), `FirstKillWarm.ask` (the cold
  files), the kill rows parse, `ShaderWarm`, and `KillOutlines.baked` (the dropped gun's outline without
  a GPU read). Built `ImpactN40.warm()`: follows `--warm-kills` (on by default since n39), tests set
  `mode`. The look changes (the boss perfect beat's rings, the answer's star) stay behind `--impact-n40`.
- Before arm = `--impact-n40=off` (main's b347063fa exactly: impact off, `--warm-kills` on); after = no flag.
- **Prologue** (`boot/prologue/prologue.tscn -- --bot --seed=1`, windowed, `--fixed-fps 60`, 3600 frames,
  `--hitch-log`), frames over 25 ms after frame 120, run 1: off 3 (2190 27 ms, 2208 47 ms, 2451 30 ms: the
  game's first kills, all "script") -> on 0 at the kills ("kill warm mounted" in the log); the on run had one
  346 ms "game" frame at 849 (plus its present at 848), before any fight: machine noise or a load? run 2 decides.
- Prologue run 2: off 3 again (2190 26, 2208 46, 2451 28 ms) -> on **0**. So run 1's 849 frame was the machine.
- **Free roam** (`dev/n40_roam/roam_probe.tscn -- --roam-take=pin`, 2400 frames, windowed, after frame 200):
  off 0 (as n40 impact found: the pin take's kills do not stutter on this machine).
- **Quest 1** (`dev/bench/quest1_frames.gd --from=13600`: Dock 9's fight, 1200 one-tick frames, windowed,
  vsync off): off 15 frames over 25 ms (two at the start, then 579-736 at 25-44 ms: Dock 9's kills).
- Free roam on: 0 (so 0 -> 0: no gain to claim, no harm).
- Quest 1 on: frames over 25 ms from frame 30: off **13** (430 ms summed; Dock 9 579-736 at 25-44 ms) -> on **2**
  (584 32 ms, 678 33 ms; 65 ms summed); p99 27.5 -> 13.5 ms, max 54 -> 33 ms. One run an arm (the machine was
  at 50-100 % CPU from the other lanes; the prologue's two runs an arm agreed to the frame).
- No digest can move: every path is a load's timing (worker requests, a table parsed earlier, a 1 %-alpha
  4 px square under everything for 3 frames, the same outline polygons from the baked table). The scenarios
  run headless, where none of it runs (TextureThreads and ShaderWarm are off headless).
- Unit: the warm suites 40 / 40 (new test: on by default, `--warm-kills=off` and `--impact-n40=off` turn it off).

## Cycle 2 (09:55-10:10): a gun picked mid-fight no longer stutters his first run with it

- Gauntlet, 5 waves, seed 1, bot average, night off, windowed `--fixed-fps 60`, 5400 frames, `--frames`
  (StreetStrips' cold-load list) + `--hitch-log` + a local timing probe in `ArenaRobotRigs` (not committed).
- **Found:** the worst script frames of the run were not robots: Rivet's drawn strips for a gun he gains
  mid-fight (the pick card's machine pistol, flamethrower, chainsaw) decoded on the main thread the first
  frame he ran / walked / stood with it: `rivet_run8_eq_<gun>` 29-33 ms, `rivet_walk_eq_<gun>` 13-16 ms, the
  equipped strip 2 ms; frames 2282 / 2288 (34, 47 ms), 2828 (67 ms), 3678 (46 ms). Cause in code:
  `RivetStripWarm.warm` runs once in `RivetHeldView._ready` with the guns carried at the load.
- **Built** `CarryWarm` (`features/combat/kills/carry_warm.gd`, a node under RivetHeldView, one hook line):
  each frame it looks at the carry's slots and the guns on the ground (WeaponPickups) and asks a worker for
  the strips of each gun it has not seen (RivetStripWarm.paths, raw id and WeaponArtKey). A ground gun warms
  before he walks over it; a picked one during its draw.
- **Measured** (one run an arm, same seed, the machine at 60-100 % CPU from the other lanes): main-thread
  strip decodes after the load **13 (153 ms) -> 0**; frame 2288 47 ms -> under the log's line, 2828 67 -> 37 ms
  ("flush", the machine's level in that stretch: waves 4-5 sit at 30-50 ms flush frames in both arms, the
  contention n40 tooling also saw), 3678 46 ms -> under the line.
- The robot probe: the war machine's arrival (wave 5, frame 3868): rig build 11-18 ms + its first pose
  4-6 ms inside `ArenaRobotRigs`; the hitch frame (3869) was 55-60 ms, so most of it is elsewhere: next.

## Cycle 3 (10:10-10:25): the n40 robots' first slump; CarryWarm's own frame

- Gauntlet night on (`--n40=on`), seed 1, 5 waves, windowed, `--spans` + the probe: the arrival rig builds
  are 11-18 ms (pouncer wave 2), but the robots' worst frames were later, on a NOT fresh rig, inside the
  card: pouncer 30.1 ms (2383), winch 27.4 ms (3313), lobber 19.8 ms (3842). Cause: `NewFoeDown.texture`
  `load()`s `<kind>_down.png` on the frame a new kind first slumps broken (n40 foes' drawn slump). Fixed:
  `FirstKillWarm.paths` lists the four down cards when `NewFoesN40.on()` (asked of a worker at the attach).
- My own regression: `carry_warm.gd` cost 14.95 ms on frame 3312 (the pick card's gun: ~28 `exists` + ~12
  `load_threaded_request` calls in one frame). Now a queue drained inside 1.5 ms a frame.
- Also seen (spans, not yet touched): `draw: gauntlet_floor.gd` 29.6 ms on frame 2233 (wave 2's robots
  arrive), and late in wave 5 a sustained `draw: fx_ground.gd` 6-12 ms + `draw: wheel_readout_view.gd`
  12-17 ms (HUD, not mine) a frame with spans on.

## Cycle 4 (10:25-10:50): the wave's arrival frame: the street's step and the robot's rig

- The night-on spans run named the arrival frame of wave 2 (2233, 52 ms summed): `draw: Node2D in
  gauntlet_floor.gd` 29.6 ms, i.e. GauntletFloor's held child redrawing all three blocks of the street's
  window (frontage, ground marks, n39 prop shadows, furniture) because the window stepped one block as the
  wave began; and the robot's rig built that frame (probe: 11-18 ms, pouncer at wave 2 night on, war machine
  at wave 5 night off).
- **Built** `GauntletFloorBlocks` (features/gauntlet, new): one item per block per layer under three layer
  items in the old order, so a window step draws only the block that came in (a view change or a perspective
  eye still redraws all). GauntletFloor keeps the west extension and the gate barrier on its held child and
  hands the blocks over (shared edit: 7 lines -> 2).
- **Pixel identity:** `tools/film/take.mjs gauntlet --unit=tick --from=2080 --frames=150` (seed 1, night on,
  through the step at tick 2098), before (patch reversed) | after: **150 of 150 frames byte-identical** (JPEG md5).
- **Built** `RobotRigSpares` (features/arena, new): FightWarm's `_warm(kind)` (next wave's kinds, kinds
  standing) names a kind; for a machine kind (enemies.json `machine` / `body: robot`) ArenaRobotRigs builds one
  hidden spare rig a frame at a time, never within 120 frames of that kind's last take or build; the arrival
  takes it (moved to the end of the children, as a fresh add_child). Same build call as before.
- **Measured** (spans, night on, seed 1, one run an arm, the machine busy): `draw: Node2D in gauntlet_floor.gd`
  max 29.6 -> 0.29 ms; `arena_robot_rigs.gd` max 31.5 -> 10.0 ms (the slump load of cycle 3 and the arrival
  builds both gone; the probe saw no rig build over 3 ms on an arrival); `carry_warm.gd` max 15.0 -> 2.2 ms.
  Frames over 50 ms 25 -> 4, over 33 ms 172 -> 144 (noise-heavy). The robot and floor frames left the
  12-worst list; what is on it now: `world.gd` (the sim step) 32-62 ms, `type_hint_pip.gd` 43 ms, and a
  sustained `draw: wheel_readout_view.gd` 12-17 ms late in wave 5 (HUD: not mine; for the director).

## Cycle 5 (10:35-10:50): the ground FX's steady redraw; the spare built off the fight

- Night-off spans (after cycle 4): `draw: fx_ground.gd` p99 11.6 ms, max 14.4 ms, mean 1.8 ms through the
  flamethrower waves: FxGround redraws every frame (its dropped rifles follow Rivet's place) and re-issued every
  fire scorch (FightScorch: up to 24 hashed blotches of ~100 draw calls each) in that redraw.
- **Built** `FxGroundScorch` + `FxGroundScorchMark` (features/fx, new): each scorch mark its own item, printed
  once, re-printed only while it fades (FightScorch's strength, same formula), kept in the marks' order; the
  layer is FxGround's first child, so the old order holds (rifles, scorch, residue, scuffs). FxGround: 4 lines.
- **Pixel identity:** `take.mjs gauntlet --unit=tick --from=2850 --frames=240` (night off, seed 1, the
  flamethrower's char on the street in frame), before | after: **240 of 240 frames byte-identical**.
- Night off also showed `arena_robot_rigs.gd` 31 ms at a frame inside wave 4: the war machine's spare being
  built mid-fight (FightWarm names wave 5's kinds during wave 4). The spare is now built only while no hostile is
  alive (the wave break, the pick card), never mid-fight.
- **Measured** (night-off spans, same seed; the machine quieter at 10:50 than at 10:30, so whole-run counts are
  not comparable, the node rows are): `draw: fx_ground.gd` p99 11.6 -> 0.24 ms, max 14.4 -> 0.69 ms (the held
  scorch items: p99 0.65, max 9.7 on a frame many fade together); the war machine's arrival takes its spare
  (probe: rig 0.0 ms, the rest 3.1 ms); `arena_robot_rigs.gd` max 31.0 -> 11.5 ms (the spare's build, now in
  the wave break). The 12 worst frames of the run: the first soul deploy (`ghost_deploy_view.gd` 57 ms,
  night off: souls' own warm is behind `--souls-n40`), then nothing over 32 ms summed.

## Cycle 6 (10:50-11:00): the King's opening

- `KingWarm` (n40 bossart: every png of his art asked of the loader's threads when his view first runs) was
  behind `--bossart-n40` (off), so main's King still decoded his sheets on the frames a pose first asked.
  Now on by default with the kill warm (`KingWarm.on()`: `ImpactN40.warm()`, or the bossart flag; an explicit
  `--bossart-n40=off` / a forced BossArtN40 is the before). Shared edit: `features/bosses/king/king_warm.gd`
  (the gate, 7 lines), and its test.
- **Measured** (dev arena, King, boss bot, 900 frames, windowed `--fixed-fps 60`, `--spans`, one run an arm):
  `king_body_view.gd` `_process` max **92.6 -> 26.0 ms** (frame 0 93 -> 8 ms), p99 5.4 -> 1.9 ms; the
  opening's frames over 25 ms summed 2156 -> 1778 ms.
- What is left of the opening, named: (a) frames 6-61 at 25-45 ms: the arena floor's held child redrawn on
  every frame of the boss pitch ease (ViewPitchEase -> `ViewMode.set_pitch` -> `revision`), its props 16-20 ms a
  redraw, 3-6 ms with `--look-n39=off`: the n39 pen-stroke prop shadows. gfx fixed exactly this on its branch
  (`fbf8663f6` "prop pen shadows are built once, not on every frame of the boss pitch ease"), so not touched
  here. (b) frame 31 (114 ms summed): `character_rigs.gd` 28 ms + `king_body_view.gd` 26 ms (the riders' and
  his rigs' first full pose and the car's first blow) + `prop_occlusion.gd` 24 ms at frame 30.

## Cycle 7 (11:00-11:10): the first soul press

- After cycles 1-6 the worst frame of a night-off gauntlet was the first soul deploy: `ghost_deploy_view.gd`
  56.7 ms (the soul's rig built and its sheets loaded inside the deploy view's `_process`, every street fight).
  n40 souls fixed it behind `--souls-n40` (GhostRigCache + GhostDeployWarm). Now on by default with the kill
  warm (`GhostDeployWarm.on()`; an explicit `--souls-n40=off` / forced SoulsN40 is the before); the rest of the
  souls pass stays flagged. Shared edits: `ghost_deploy_warm.gd` (+7, the gate), `ghost_deploy_view.gd` (the
  condition on one line).
- **Measured** (night-off spans, seed 1): `ghost_deploy_view.gd` max **56.7 -> 0.7 ms**; the warm's own cost
  is 43 ms at frame 0 (behind the load).
- **Not byte-identical**, said plainly: take A/B through the first deploy (frames 1600-1799, `--souls-n40=off`
  | default): 69 of 200 frames differ, all inside one ~40 x 90 px box on the soul's body, almost every pixel by
  under 30 levels (22 pixels over 30 at worst); side by side the crops are the same picture (a kept rig's
  hoses and sway carry state a fresh rig starts without). Kept: the deploy reads the same and its 57 ms is gone.
  Crops: `gtai-d40/frames-work/soul_crops.jpg` (left before, right after).

## Cycle 8 (11:05-11:15): a second of stutter after every weapon switch

- Night-off spans after cycle 7: a run of frames at 42-48 ms summed, each `draw: wheel_readout_view.gd`
  20-23 ms, for the second the wheel readout shows after a switch (the bot switches often; a player does too).
  Probe in its `_draw` (removed): the names 0.1 ms, the target 0.0 ms, the four rows' type pips 7-11 ms.
  Cause: `DamageReadout.read` called `WeaponTable.shipped()` twice per read (`death_kind`, `raw_hp`), and
  `shipped()` opens and parses weapons.json on every call: eight parses a frame for the wheel, two more for
  `TypeHintPip`.
- **Built:** `DamageReadout.weapons()`, the table parsed once per cadence profile, read only (shared edit in
  `features/combat/damage/damage_readout.gd`, +14 lines; the sim never calls the readout: TypeHint pips, the
  range and the pick card do).
- **Measured** (night-off spans, seed 1): `draw: wheel_readout_view.gd` max **23.5 -> 2.7 ms**, p99 9.4 -> 1.8;
  `type_hint_pip.gd` p99 3.6 -> 0.8 ms. Test: one parse, values equal to a fresh parse.
- Honesty note on cycle 1's quest 1 numbers: on the chart the "after" run's whole floor sits at ~8 ms against
  ~14 ms before: that run had a quieter machine. The kill spikes (579-736) are the claim; re-measured back to
  back below.
- **Quest 1 re-measured back to back** (11:07-11:15, two pairs, `--impact-n40=off` | default): frames over 25 ms
  from frame 30: 4 -> 2 and 5 -> 3 (139 -> 67 ms and 157 -> 97 ms summed); p99 20.0 -> 15.9 and 18.1 -> 17.1 ms.
  Frames 664 / 668 (31-36 ms) are gone in both pairs; 584 and 678 (32-36 ms) stay. So cycle 1's "13 -> 2" was
  mostly the machine: the honest gain at Dock 9 is about two hitches of 30-36 ms. The chart uses pair 1.

## Cycle 9 (11:15-11:35): quest 1's two hitches left at Dock 9

- Quest 1 bench with `--spans` and the strip list (two dev lines kept in `dev/bench/quest1_frames_run.gd`:
  NodeSpans attaches after the fast-forward; the output carries `StreetStrips.stats()`): the frames left
  (584, 678: 32-36 ms) were `character_rigs.gd` 27-32 ms, inside it Rivet's drawn strips decoding cold:
  `rivet_run8_eq_gloria` 24 ms, `rivet_walk_eq_gloria` 12 ms, `rivet_run8_eq_assault_rifle` 22 ms,
  `rivet_walk_eq_assault_rifle` 12 ms and five small ones.
- Cause: CarryWarm read only the carry's slots and ground items; quest 1 never puts its guns there (the story's
  Gloria is held through `pilot.hold`, the guard's rifle is an arena `rifle_drops` pickup; slots stayed empty).
  Now it also sees the gun in his hand, the wheel's guns (`carry.first_seen`) and the assault rifle when a rifle
  drop lies on the ground. Log line `frames: carry warm: <gun>'s strips asked`.
- After: the bench's main-thread strip decodes 17 (157 ms) -> 5 (76 ms, all at the bench's frames 0-8, the cops'
  walk sheets right after its fast-forward: a bench artifact, in play they load with the quest) and **0 frames
  over 25 ms** from frame 30 (p99 16.5 ms).
- **Measured back to back, two pairs** (before = this tree with the cycle-9 CarryWarm change reversed and
  `--impact-n40=off`, i.e. main's quest 1; after = the tree as committed): frames over 25 ms from frame 30
  **5 -> 0 and 4 -> 0** (157 / 124 ms summed -> 0), p99 15.6 -> 13.7 and 15.2 -> 12.3 ms. Chart: pair 4.

## Cycle 10 (11:15-11:20): the King's frame 31

- Probes in his view (removed): frame 32 was KingWarm's poll collecting a batch of sheets (5-7 ms) and
  `KingRigs._place` 16 ms: `KingArt._swap` `load()`ing his p55 card strip on the frame the combined view's art
  key swaps p70 -> p55 as he engages; KingWarm had asked only the view's opening pitch (p70).
- **Built:** KingWarm also asks the combined view's boss pitch (`ViewPitch.boss_art`, once), and its poll
  collects inside 1.5 ms a frame.
- **Measured** (dev arena, King, boss bot, 900 frames, spans): `king_body_view.gd` max **26.0 -> 6.1 ms**;
  frame 31 summed 114 -> 75 ms. Left on 30-32: `character_rigs.gd` 22 ms (the cast's cards re-dressed at the
  art swap), `prop_occlusion.gd` 22 ms (frame 30), `vehicle_stage_cards.gd` 12 ms, and the floor's pitch-ease
  redraw that gfx fixed on its branch.
- Then `--frames` in the King's arena named what `character_rigs.gd` 22 ms was: Rivet's own bare strips at the
  boss pitch's art, cold on the swap frame (`rivet_run8.png` 22.8 ms at frame 32, `rivet_walk8.png` 24.3 ms
  at 228, `rivet_frames.png`). **Built** `WarmArts` (features/combat/kills, new): the view's art and, under the
  combined view, its boss art; FightWarm's Rivet strips and CarryWarm's gun strips are asked for both.
- **Measured:** the arena's main-thread strip decodes 4 (49 ms) -> 0; `character_rigs.gd` max **22.3 -> 1.6 ms**;
  frame 31 summed 75 -> 51 ms (left: the floor's ease redraw (gfx's branch fixes it), `vehicle_stage_cards.gd`
  8 ms, `rivet_held_view.gd` 8 ms; `prop_occlusion.gd` 23 ms at frame 30).

## Cycle 11 (11:25-11:45): final runs; a picked gun's held art

- Final night-on gauntlet (spans, seed 1): the 10 worst frames summed 26-37 ms besides the load frame, the
  first `rivet_held_view.gd` 20.2 ms (frame 4463): `RivetHeldView._swap` `load()`s the gun's held part at the
  view's pitch (HeldPitchArt, `held_55/<gun>.png` and its small cut) on his first frame holding a picked gun.
  CarryWarm now also asks those (loader cache; strips still through StreetStrips), one list per gun per art a
  step. After: `rivet_held_view.gd` max **20.2 -> 7.1 ms**.
- Prologue final (cycle 1's claim against everything since): off 2190 36, 2208 66, 2451 35 ms; on, two runs
  alone: **0 and 0** frames over 25 ms. (A first on-run overlapped my own unit test run and showed 8 frames of
  "flush"/"present": the machine, not the build; re-run alone twice.) Roam pin, default: 0 frames over 25 ms.

## Cycle 12 (11:48-12:00): every boss's engage frame: the parked cars' atlas

- Gates first (11:38-11:48): `run_unit.mjs --changed=main` 1895 passed, 0 failed; `run_scenarios.mjs
  --changed=main` 42 passed (no digest moved).
- Kronk and Torque duels (spans + `--frames`, 900 frames): frame 31 of every boss arena is the pitch swap;
  `vehicle_stage_cards.gd` 49 ms (Kronk), 21 ms (Torque): `VehicleCards.atlas()` `load()`s the parked cars'
  card atlas at the boss art (`vehicles/art/p55/traffic_cards.png`) on that frame. No cold strips otherwise
  (Torque: the robot thug's sheets at frames 0-7, the load).
- **Built:** `WarmArts.ask_boss_atlas()`, called from the kill warm's attach (`FirstKillWarm.attach`, one
  line): the boss art's car atlas asked of the loader's threads when the fight opens.
- **Measured** (Kronk, same run shape): `vehicle_stage_cards.gd` max **49.2 -> 1.6 ms**; frame 31 left the
  worst list. What is left on frame 30 in every arena: `prop_occlusion.gd` 22-33 ms (arena look, gfx) and the
  floor's pitch-ease redraw (gfx `fbf8663f6`).

## Close (12:00-12:40)

- `smoke.mjs --quick` on this tree: PASS (headless 43, windowed 8, bosses 5; one headless night-on outlier,
  krump, not drawing code). Gates at `baae1bdf7`: `run_unit --changed=main` 1896 passed, 0 failed;
  `run_scenarios --changed=main` 42 passed; `lint` all 23 checks pass. Keepers in `gtai-masters/d40/frames/`
  (`frames.json`, three pngs). Report: `REPORT.md` beside this journal. Nothing of mine left running.
