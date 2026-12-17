# Blackout Overpass

Run `node tools/dev/field.mjs play 10` in the repository root. Rivet flies a twin jet
through a storm over the expressway. The host owns pause and retry. This mission keeps
its score in the current session.

Down 16 interceptors and survive the first minute. The amber countdown tells you when
the squadron leader can enter. Destroy the jet marked **ACE** before the 100-second
clock runs out. Losing all seven hull sections ends the sortie.

| Action | Mouse and keyboard | Default Xbox layout |
| --- | --- | --- |
| Climb, dive and bank | WASD or arrows | Left stick or D-pad |
| Aim independently | Mouse | Right stick |
| Hold for cannon fire | Left click or E | RT or A |
| Launch a locked missile | F or right click | X or LT |
| Roll clear | Space or Ctrl | B |
| Toggle instruments | R | Right stick click |

Steer to line up a target, or aim the gun separately while dodging. E returns the
sight to forward fire. On a controller the sight recentres shortly after you release
the right stick. The jet maintains forward speed and levels its wings when you let go.
The flight envelope keeps you clear of the buildings and the bridge decks.

## Read the fight

- A small cross marks the gun direction. Gold brackets show the selected target and
  its armour. Keep aiming at the same pilot for 0.3 seconds. Blue brackets mean the
  missile is ready. The missile gauge also turns blue and the brackets gain
  a second stroke at the corners. Holding the launch button fires on lock.
  A missile takes six of a standard interceptor's seven armour points.
- The red chevron and charging sound warn you that a pilot is lining up a strafe.
  At the screen edge the chevron points towards that pilot. Destroy the jet
  before release to prevent that attack. Once rounds are in flight, break
  away from the firing line or roll just before impact. Some pilots lead their shots,
  so reverse your turn on a change-of-heading warning.
- A roll protects you for 39 ticks and recharges after 119 ticks. Release the control
  before the next roll. A roll through incoming fire earns 100 points.
- Each four kills without taking a hit restore one missing hull section. Keep hunting
  after the first 16 for more points and a chance to repair before the ace arrives.
- The ace has 34 armour points, leads every shot and makes a rolling break at half
  armour. The upper-left instrument tracks its health. Compact mode leaves the gun
  sight, horizon, threat cues and critical hull warning visible.

## Engine

The stable field ID is `10` and the adapter is `project/dev/field/mail/game.tscn`.
The engine keeps the existing `Mail` class prefix. To reuse it, construct `MailFlight`
and call `advance` once per 60 Hz tick with a `MailControls`. Check `outcome` for
`win` or `loss` and call `report()` for the combat totals. The simulation requires
no scene nodes or physics bodies.

- `MailChart` owns the flight envelope, formation paths, pace and mission timing.
  `MailSquadron` schedules each attack. `MailInterceptor` carries a pilot from
  formation through a strafe and breakaway.
  A downed pilot cannot attack again. Each slot holds a falling wreck before the
  replacement enters. The leader uses a distinct manoeuvre and livery.
- `MailFlight` chooses the closest normalised aim error. Player weapons resolve on the
  firing tick. Tracers show the path. An enemy salvo resolves after a 39-tick delay
  against its stored aim point. Steering and `MailRoll` can both defeat that shot.
- `MailPilot` writes ordinary steering, cannon, missile and roll commands.
  `MailPadRoute` injects the same decisions as controller events in a test host.
  `MailControls.target` converts screen aim into a camera ray for the manual route.
- `MailAirframe` lofts both aircraft from painted cross-sections. `MailWing` adds
  the swept panels, fins and pylons. The rear wing panels pivot with steering
  at the same chord station as the hinges on the mesh.
  `MailWake` uses their attachment points to
  place tracers, smoke and debris on two `MailStreaks` surfaces. `MailNozzle`
  builds the segmented turbines and the jets of hot gas leaving them. Nearby
  blasts light the enamel and canopy as the aircraft pass. A hard turn forms
  sheets of condensation above the swept wings. Smoke thins over the target.
  `MailFleet` poses the opposing formation. `MailChase` banks the horizon less than
  the airframe. Reduced motion keeps the horizon and field of view stable, hides
  wingtip wakes and suppresses the full visual roll. Combat timing remains identical.
- `MailPort` fixes the buildings, elevated railways, bridges and piers in the
  world. `MailBlock` groups repeated meshes in 520 m sections for culling.
  `MailCourse.center` and `road.gdshaderinc` share the approach to each span so
  the traffic stays on the tarmac. `MailDistrict` selects scenery by distance.
  The clock hand, train timetables, crane hoists and suspended cabins on
  `MailLoop` use the flight clock. `MailProjector` moves the lamp heads and
  the same light catches the wings. `MailGauges` keeps the controls legible
  against lightning and explosions.
- `MailHorizon` projects the clouds, draws lightning and adds wind-driven rain.
  The shared `dev/field/lens.gd` supersamples the 3D scene on eligible desktop
  viewports. HUD and input use the original canvas. `MailSound` synthesises the
  turbine and wind in memory and uses the shared mixer for weapons and music.

## Flight path

The first trip through town passes the following districts. The ground speed
changes during a roll, so the distance to each landmark is the reliable cue.

| Metres from start | Landmark |
| --- | --- |
| 0 to 664 | Observation wheel, arched hotels, promenade and high railway |
| 664 to 1590 | Suspension bridge, station clocks, ocean liner and revolving beacons |
| 1590 to 2410 | Foundries, tipping ladles and a mill carrying glowing billets |
| 2410 to 3290 | Stepped hotels and illuminated carp and egret signs |
| 3290 to 4140 | Harbour cranes, moored freighters and low sun |
| 4140 to 5010 | Power station and cooling towers |
| 5010 to 6240 | The avenue and elevated clock of the night terminal |

The city continues past the terminal for late encounters with the ace. The
A02 concept guided staging. Meshes, decals, animated effects and the turbine
loop are procedural. Nine original AI-generated source images provide the
cloud layer, surface finishes, facade details and signage. See
`art_src/mail_light.manifest.json` and `art_src/mail_harbor.manifest.json`
for prompts, source hashes and review status.
The game does not load the concept painting.

### Building the waterfront

The first twenty seconds use the same path as the playable sortie. No camera
cuts or separate cinematic geometry enter the live mission. To build another
stretch, keep longitudinal placements in metres along negative Z.

1. Reserve the frontage in `skyline.gd` before inserting a large landmark.
   The rounded hotels in `palace.gd` share the same arched-window atlas as
   the footbridge and steamer. `galleria.gd` maps one UV unit to one window.
   Put the trim and balcony rails on the steel mesh so they stand clear of
   their reflected interiors at an oblique angle.
2. Build the underpass, roof, bridge bracing or vehicle as an indexed assembly
   once. `MailBlock` instances each static assembly in its district and keeps
   the materials of each surface. Moving pieces belong on their own pivots.
   For example, `lido.gd` uses the real track height for the upper train,
   `depot.gd` turns each second hand at its dial and `tide.gd` rotates the
   opposing light cones with the lamp housings.
3. Allow for the entire roll about the aircraft centre and for camera travel.
   In the current span all placements within 40.5 m of the centre line should
   stay below −15.5 m or above 32.5 m. Test the final transformed vertices on
   both sides, including alternate headings on the return reaches. Make sure
   the bridge cables terminate inside the anchors at both ends.
4. Use the same tick clock for machines, material movement and reflected light.
   The rolling mill in `haul.gd` carries a hot slab every 20 m. Its vertex shift
   and the pool of light below it use the same travel speed. The ladle, mould
   and turning wheel in `casting.gd` share a local frame. Keep the two reserved
   bays free of high-rises and test the conveyor against the road height.
5. Keep moving cargo outside the hoist support structure. In `berth.gd` the
   trolley turns around at the outer quay above the apron, before it reaches
   the legs of the gantry. The longer cable run on the landward side lowers a
   container close to the apron. The shorter run clears the stacked cargo and
   the tops of the tanks on both ship variants.

For a short capture, take the opening 20 seconds of the regular `film 10`
output. That continuous pass covers the promenade, bridge and first furnace.
The rest of the map and final ace fight remain playable.

## Verify

```powershell
node tools/tests/run_unit.mjs --select=test_studio_mail,test_mail_controls,test_mail_scenery,test_field_harbour,test_mail_waterfront
node tools/dev/field.mjs check 10
$env:RTAI_FIELD_TICKS='1,35,138,307,365,411,469,535,620,744,780,840,931,980,1106,1190,1450,1777,2100,2363,3120,3580,3901'
node tools/dev/field.mjs review 10
node tools/dev/field.mjs film 10
node tools/dev/field.mjs bench 10
```

Look in `build/field/10/` for the mission totals, stills, recorded flight and pacing.
Measure pacing separately from movie encoding. The tests cover missed and timed
defences, weapon tracking, repair, the leader's arrival, timeout, replay and the
controller action map. Scenery checks cover the crossing approaches, wing clearance,
bridge mesh clearance, crane travel, wheel motion and the location of the clock. Additional routes
compare intermittent digital steering, continuous movement with independent aim and
firing without steering. Those scripted runs cannot establish comfort on physical
hardware.

At the 1280 × 800 reference size the live 3D pass draws 2112 × 1320 samples
with 2× MSAA. Use `node tools/dev/field.mjs play-stills 10` to inspect the
play settings. The offline review and film passes use 2560 × 1600 samples.
The HUD uses the original viewport in either case.
