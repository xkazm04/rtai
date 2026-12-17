# Silent Manifest · tactical stealth

Rivet needs two records from a guarded freight terminal and a way off the pier.
The loud lift pulls the crew toward the landing. The service duct opens on
the opposite flank. Both approaches allow either order of theft. Shooting
through the crew, slipping past it and sacrificing a porter at the press
leave different records for the campaign.

## Play the job

Run `node tools/dev/field.mjs play 06`. The usual field host handles the
return to the board. Planning is untimed. Each deck gives Rivet two pistol
rounds. He carries seven hull points across the whole job.

| Intention | Mouse and keyboard | Controller |
|---|---|---|
| Move or queue a station | Click a clear spot, a device or its marker. WASD or arrows override the route. | Left stick or D-pad |
| Dash | Hold Space or Shift while moving | Hold B |
| Operate a nearby device | E | A |
| Survey the deck and project a patrol | Hold Tab | Hold RB |
| Attack | Click a guard, or press R for the nearest viable target | RT or R3 |
| Reserve a shot on overwatch | 1 | Y |
| Chime | F suggests and throws. Hold right click to aim, release to throw, left click to cancel. | X for the suggested distraction |
| End turn, or cancel the queued walk during a patrol | C or the last button | LB |

Every activation opens with two action points. Each buys 4.2 m of quiet
movement at 4.78 m/s. Partial movement carries between destinations in the
same turn. A dash travels 1.64 times as far per point at 8.15 m/s and makes
noise. Spend a complete point for a shot, a cut, a chime or an operation.
A station order waits through the enemy phase if Rivet cannot pay on arrival.

A red hatch marks current sight. Preview a walk to see its cost, the first
turn break and exposure on the first leg. A shield indicates nearby cargo.
The gun needs a clear line within 8.6 m. A frontal hit removes one armour
segment, a flank removes two. At 1.82 m or closer the same order closes
the shears, spends no round and stays quiet. Overwatch ends the turn and
takes the first available attack. A patrol that never enters range
leaves the ammunition intact.

## Rules another mission can use

Keep the logic in `project/dev/field/silent/` independent from its camera
and ink treatment.

* `sectors.gd` authors entrances, obstacles, stations and closed walks.
  `deck.gd` indexes each roof once. A stack affects navigation, sight and
  projectile clearance. Check access from both entrances to every required
  terminal. A prop fading for a camera still blocks the actual shot.
* `run.gd`, `orders.gd` and `motion.gd` separate untimed planning from active
  play. A step advances perception. A patrol gets 98 movement ticks.
  Attack poses pause patrol movement. `shot.gd` raises the weapon, fires
  at tick 19, applies the hit at 24 and ends the panel at 55. A sufficiently
  certain guard can fire back once per patrol phase. Incoming fire deals
  two damage or one when a crate shields Rivet from that direction.
* `watch.gd` coordinates suspicion and the shared alert. The third report
  closes the docks. A live alert has 162 exposed ticks before lockdown.
  Break sight for 63 active ticks to escape. Touching a guard who can see
  Rivet also ends the attempt. A chime recharges in 369 active ticks.
* `dispatch.gd` takes one snapshot at 0.56 certainty. A free colleague
  can investigate. The message expires after 163 active ticks and stays
  at that location. A second decoy within 2.64 m sends at most one free
  porter. The first call can pull a whole group. Every deck has its own
  patrol memory.
* `future.gd` projects End Turn while stationary on survey or button hover.
  A private copy of the active patrol runs through the actual order resolver
  over shared, read-only deck geometry. Its arrows and warning answer a
  specific question. What happens if Rivet waits here? Keep the copy in
  sync with navigation, perception and dispatch changes. The path preview
  in `plan.gd` only knows current sight. Later legs can encounter a new patrol.
* `recall.gd` owns the optional terminal. An ordinary operation diverts the
  crew for 504 active ticks. Hold Dash for the final 29 ticks to scrap the
  closest living porter and cut that diversion to 283. Releasing Dash before
  completion spares the porter. Movement cancels the operation. The press
  lands 42 ticks after commitment. `scrapped` is separate from combat `downs`.
* The host reads `advance(pilot)`, `outcome` and `report()` in `game.gd`.
  Preserve the deck, record and route counts, reports, escapes, incoming
  and outgoing shots, cover saves and press choice when adapting the job.
  These are observations. Rewards belong to the enclosing quest.

## Illustration and verification

The helmet uses `RivetShell3D` and the ID card reuses
`project/features/hud/art/portraits/rivet.png`. Hand-built meshes, strokes
and shaders supply the rest of the new treatment. `ink.gdshader` prints
the live view with two-tone hard shadows, hatching and paper grain.
`wax.gdshader` keeps striped sight sectors translucent. `lettering.gd`
draws the angular headings and impact words. `burst.gd` uses the real hit
clock. `debris.gd` projects fluid and metal fragments into the same scene.
Reduced motion keeps the tactical camera, removes the attack zoom and
substitutes the short result caption for the animated burst.

Run `node tools/tests/run_unit.mjs --select=test_silent_tactics,test_silent_routes,test_studio_silent,test_field_crossing`.
The tests compare projected and actual patrols and check route cancellation,
directional cover, both terminal choices and dispatch expiry. The quiet path
takes the duct, steals both records and uses two chimes to leave with every
porter alive and zero sightings. `node tools/dev/field.mjs check 06` follows a
different run through the lift, overwatch, return fire, a close cut and the
compressor. Neither run measures a new player's ability to discover those choices.

[Game AI Pro on perception and awareness](https://www.gameaipro.com/GameAIPro2/GameAIPro2_Chapter28_Modeling_Perception_and_Awareness_in_Tom_Clancy%27s_Splinter_Cell_Blacklist.pdf)
informed the separation of sight, sound and social knowledge.
[Klei's stealth design session](https://www.gdcvault.com/play/1021920/Designing-Procedural-Stealth-for-Invisible)
informed the question of what information the player needs to plan around
a patrol. All distances and timings above are local tuning choices.
