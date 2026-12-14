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
