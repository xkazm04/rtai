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
