# n40 roam: journal (Claude Opus 5.5, worktree `gtai-wt/n40-roam`, branch `n40-roam`)

## Design note

What I saw on main under `--n40=on` (n39's `pin_probe --chase-pin=out`, 30 s, headless, and n39's
`r4_pin_get_out_fight.mp4`): the crew of two cruisers gets out, Rivet gets out, and the "fight" is 24
knockdowns in 12 s. In the free-roam World Rivet on foot is the city's camera focus steered by the stick at
25 m/s (`CitySystem.FOCUS_SPEED`), so every touch is a sprint tackle; the World has no hp, no weapon, and
its loop input is the idle `InputSource` (nobody can even walk it by hand: no `LiveInput` is wired). The
cops' rounds stop on his body and hurt nothing.

Worst three a player would notice: (1) the fight on foot is a scrum with no stakes; (2) getting out of a
pinned car leads to nothing you can win or lose; (3) free roam has no hands at all.

Weighed: (a) a pocket that hands Rivet's control to an arena only while a fight is on (two Rivets to keep
in step, a hand-off mid-stride); (b) the free-roam World under the flag composed like the gauntlet on the
city block: the arena's player Rivet (`ArenaStage` + `StagePilot`, wheel controls) always on foot, the
city following him (as quest 1 and the arena's city block do), the cars seating him, quest 1's
`CollectCallView` with the cast rigs drawing the fight on the World's own `CityView`; and the police
taken over as squad fighters only while a fight pocket is open (sim cop out, arena fighter in at the same
spot, given back when the pocket ends). Chose (b): one Rivet, the gauntlet's exact combat (claw, guard,
timed parry, roll, the stance book under the n39 night), the squad brain the squad lane shapes, and the
glue in a new boot file (`boot/roam_world.gd`) because features may not name boot classes.

## Cycle 1 (00:40 - 01:30)

- Built: `features/roam_fight/` (`RoamFight` switch, `RoamStage`, `RoamPocket`, `RoamCops`),
  `boot/roam_world.gd` (composition: stage, pilot with wheel controls, live input, the view and cast),
  hook lines in `boot/world.gd` and `boot/city_vehicle_world.gd`; flags `--roam-fight` and the dev
  family `--roam-`; `dev/n40_roam/roam_probe.tscn` (pin / chase takes; the gauntlet's test player has the
  stick while a pocket is open).
- First run: the bot's first press deployed Dent and the car bomb killed all four officers in a tick; with
  Dent locked, the Hauler stomp did the same. Decision: free roam takes the story's ghost locks
  (quest 1's `acts_done`), and the probe's bot fights without souls by default (`--roam-souls=on` for
  the souls lane) so the take shows the claw, the guard and the parry.
- Pin take now (seed default, `--n40=on`, bot `average`): pinned at 14 s, out at 17.9 s, pocket opens
  with 4 officers at 17.8 s, the fight lasts 10 s: Rivet 100 -> 92.8 hp, 2 deflects, 4 claw kills, the
  pocket won; a fifth officer walking in 13 s later opens a second pocket (won). Before: 24 knockdowns,
  0 hp lost, nobody hurt, ever.
- Looked at `build/roam/takes/pin_v1.mp4` (9 frames): the street drawn as before, Rivet's cast rig on the
  pavement among blue officers, the dead in blood by the cruisers, the HUD (cash, "unarmed", four locked
  soul slots). It reads as the gauntlet's fight in the city.

## Cycle 2 (01:20 - 02:05)

- Gates on cycle 1: lint 23/23 at the commit (`d1643d80a`), `run_scenarios --changed=int-n40` 57/57 passed
  with the flags off (the diff reaches `boot/world.gd`, so every scenario ran): no digest moved.
- Worst thing on the numbers: Rivet could not lose. Between hits he repaired (CombatArena's repair runs in
  the free roam always; the gauntlet holds it while a wave is live), so the pin's three pockets ended at
  100 hp. Built `RoamCombat` (the stage's arena, GauntletCombat's swap): no repair while a pocket is open.
  Pin take after: 3 pockets, 18 officers, Rivet 100 -> 75.7 hp.
- The chase take did not chase: Rivet stood on the Toner Room's door alcove (west is a wall), moved 0.9 m.
  Now off the sidewalk south, then west for 2 s. With 5 s of sprint he simply escaped (heat drained to 0,
  no fight): also a result, the foot escape works.
- Then the street cops stood off at 15-25 m and shot him (57 street rounds handed over in 30 s) while the
  pocket waited for one to come within 8 m: the pocket now opens when a sim cop SEES him within 14 m (a
  patrol pistol's reach; `CitySimBackend.cop_sees`). Chase take after: the pocket opens 7 s in and is one
  running fight for 33 s at wanted 3 (26 officers taken in, patrol, riot and SWAT), 22 kills, 19 deflects,
  Rivet 100 -> 58 hp, 4 still standing at 40 s.
- The heat held while he fought (the officers in the pocket left the sim, so the sim's cops no longer saw
  him and the heat drained mid-fight): the heat's `also_seen` now also answers true while a pocket is open.
- Camera: the World snapped its rig to the car mode at boot and never switched; `RoamCam` eases it to
  `on_foot` (32 px/m, quest 1's and the gauntlet's fight scale) when he stands, `car` when seated.

## Cycle 3 (02:05 - 02:40)

- Filmed with `tools/film/take.mjs` (720p, the dev probe, `--n40=on`): `pin_after.mp4` (16 s from the crew
  out) and `chase_after.mp4` (28 s from tick 330). Looked at sheets and full frames: Rivet's cast rig on the
  pavement at quest 1's 32 px/m, the four officers out of the cruisers in the same blue rigs before and after
  the takeover (no visible pop at the hand-over), the claw kills in blood, the cruisers of wanted 3 pulling
  in mid-fight with riot shields and SWAT, bodies piling round them, the hurt edge when he is hit.
- The flag-off take (`--roam-fight=off`) hangs in take.mjs's undrawn pre-roll (the World's prewarm awaits
  drawn frames, the flag-on path does not reach it the same way); stopped my two Godot pids, refilmed it with
  `--settle` (draws the pre-roll).
- Mirrored what quest 1 mounts over its fight onto the free roam (they were missing): `CombatOverlays`
  (enemy bars, damage numbers, Rivet's hurt edge), `ViewPitchQuest` (the tilted view's pitch ease) and
  `StageAudio` (every gun, the hit, the claw; windowed only).
- The probe now counts the stance book's timed parries (`Duel.parried`) and the lowest hp.

## Cycle 4 (02:25 - 02:45): the numbers over seeds and hands

`roam_probe`, `--n40=on`, 50 s, the gauntlet's test player on BotHand profiles (no souls):

| take, bot, seed | kills | rounds turned (guard) | perfect | timed melee parries | lowest hp | pockets won / open at end |
|---|---|---|---|---|---|---|
| chase average 1 | 26 | 23 | - | 0 | 54.4 | 1 / open |
| chase average 2 | 10 | 11 | - | 0 | 76.0 | 1 / open |
| chase average 3 | 25 | 16 | - | 0 | 52.0 | 2 / open |
| pin average 2 | 20 | 17 | 3 | 0 | 78.4 | 0 / open |
| pin average 3 | 13 | 12 | 1 | 0 | 72.4 | 2 / closed |
| chase novice 1 | 27 | 23 | 6 | 0 | 26.8 | 0 / open |
| chase novice 2 | 12 | 13 | 4 | 0 | 24.4 | 1 / open |
| chase expert 1 | 22 | 21 | 2 | 0 | 65.2 | 1 / open |

(perfect: the guard's fresh-raise turns, `PerfectTiming.landed`, counted from the 4th row on.) Nobody lost in
50 s; the novice hand ends a quarter of his hp from it. At wanted 3 the pocket never ends: the patrol and the
cruisers keep sending officers (16-29 taken in 50 s), so the way out is to run (40 m for 3 s).

What hurts him (chase average 1, `hurt_by`): riot batons 28.8 hp, pistols 14.4, SWAT rifles 3.6. The police
do swing; the bot never times a parry (the stance book's window is armed: `PlayerGuardInput` arms it, the
riot baton is parryable); it raises the guard against rounds, not against the baton's wind-up. A player who
reads the raised arm would parry: that is the take's honest limit, the bot's hands, not the fight.

The route map round the pocket costs 4-6 ms to rebuild each time he moves 16 m from its centre (a small hitch;
watch it).

## Cycle 5 (02:45 - 03:15): the cars are solid

- A novice-hand chase of 120 s went down at 70 s (pocket lost, 5 officers back on the street, heat 0, he
  wakes at the Toner Room: the lost path works). Filmed it (`chase_goes_down.mp4`) and looked: for most of
  the take Rivet was NOT VISIBLE: wedged under a parked van with three cruisers parked over him (the heat's
  dispatch parks at the last-seen point, i.e. on him). Cause: as the stage's fighter he is pushed out of the
  city's cells and the service's cars, never the sim's own cars (before, he was the city's focus and traffic
  drove through him, which nobody saw at 25 m/s).
- Built `RoamCars`: each tick the stage takes the sim's cars within 30 m; Rivet and the pocket's officers are
  pushed out of each car's drawn box (VehicleBody.PARKED_HALF turned to its heading), then out of the cells
  again. Tests for both.
- Same seed and hand after: 9 short pockets won in 120 s, 45 officers, 13 perfect turns, lowest hp 72.4, no
  death: being stuck in the car knot was what killed him. A loss is rarer now; it still exists (the novice
  run before the fix and the code path in the tests).

## Cycle 6 (03:00 - 03:20): stakes after the car fix

- With the cars solid nobody lost: novice hands survived 120 s at wanted 3 (lowest hp 59-72 over seeds 1-3);
  only a pin novice run (seed 2, before the next change) went down. Cause: the pockets at wanted 3 come in
  small waves (1-4 officers), and in the few seconds between waves the repair ran.
- Changed when the repair runs (RoamPocket.holds_repair): it waits while a pocket is open OR a street cop
  sees him (the heat's sight). Out of their sight he repairs as everywhere. No value changed.
- 60 s, after: chase average 1: 65.2 hp (was 100 at the end with the repair between waves), chase novice 2:
  68.8, pin average 2: 48.4, chase average 3: 30.4. The hp he loses now stays until he breaks the line.
- A lost street fight is said: `RoamNotice` puts "Knocked flat by the police. You come to where you started;
  the heat is off." (`ROAM__WOKE`, en.po) on quest 1's notice line when he wakes.

## Cycle 7 (03:20 - 03:40): the takes on the current build

- Refilmed the chase (`chase_fight.mp4`, average hand, 28 s): Rivet in the open among the cruisers of wanted 3,
  never under them; bodies piling round the cars.
- Filmed the loss on the current build (`goes_down.mp4`, pin, novice hand, seed 2, death at tick 4203): worn down
  next to the cruisers under the red hurt edge, the death beat, he comes to at the Toner Room and the notice line
  reads "Knocked flat by the police. You come to where you started; the heat is off."
- Masters: `gtai-masters/n40/roam/` (68 MB), `frames.json` best first.
- The dead of the pockets stayed in the arena's list all session (45 after 120 s at wanted 3, every one a body
  rig and a squad pass each tick): `RoamPocket.prune` drops the dead lying past 90 m from Rivet (past the
  bubble's inner ring, off any screen), in place (views hold the list). Same chase after: identical numbers.
- `main.tscn --n40=on` alone (no drive-start) boots clean (45 s, 0 script errors).

## Cycle 8 (03:40 - 03:55): gates, then the parry on film

- Gates at `21250f823`: `node tools/lint/lint.mjs` all 23 checks pass; `run_unit.mjs --changed=int-n40` 1392
  passed, 0 failed (39 allowlisted leaking scripts); `run_scenarios.mjs --changed=int-n40` 57 passed.
- The take still had no timed parry (the bot never times one). Added a scripted hand to the probe
  (`--roam-parry=on`, dev): over the bot's stick it keeps the guard down through a blow's wind-up and raises it
  fresh, facing the blow, its last 3 ticks (inside the stance book's 8-tick window). The first try parried
  nothing: the bot's claw presses on the same ticks kept the guard from rising; it now drops melee and fire
  for those ticks. Chase, 60 s: 5 timed parries (3 inside a second at ticks 977-1033), riot batons 0 hp
  (21.6 without), Rivet ends at 98.8 hp (65.2 without). Defence pays.
- Filmed (`parry_the_batons.mp4`, 8 s): the riot cops with shields close round him by the cruisers, the
  parry flare on the third baton, the cop thrown off.
- Counted the route-map rebuilds before changing anything about them: 2 in the 60 s chase (5.4 ms the last).
  Rare; left as is (still weak, in the report). `RoamPocket.telemetry` compacted to keep the file at 200 lines.
