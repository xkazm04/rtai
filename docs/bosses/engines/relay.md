# Relay Run

Drive this Godot developer mission with `node tools/dev/field.mjs play 02`. The scene lives in
`project/dev/field/relay/game.tscn`. Its course has a start, skill checks and an ending independent of
the campaign. The game host manages pause, retry and pointer restoration.

## Play

Recover the missing relay before the train reaches the terminus. Tag 18 orange or red carriers en route.
Red ones lose their faceplate on contact and need a second pulse. Mint carriers give back charge and up
to 27 shell points. Jump the low striped bars. Steer around the arrow stacks or spend three cells to
lower one. Break the seven yellow keys on the final blue carrier, then keep holding the magnetic link
with the core in view. A brief slip leaves eight ticks of slack. If your shell reaches zero, the train
runs out of track, or you open the relay too early, retry from the first gangway.

| Action | Mouse and keyboard | Default Xbox layout |
| --- | --- | --- |
| Look | Mouse | Right stick |
| Sidestep and adjust pace | A/D and W/S | Left stick |
| Send EMP or hold link | Left click | RT |
| Jump | Space | B |
| Lower a targeted stack | Right click | LT |
| Recenter | R | R3 |
| Rewind in mint band | E | A |

The coil has ten cells. Continuous use empties it, while resting between tags recovers charge.
After discharge, tap once while the pointer is inside the mint band. This refills the spool early
and doubles the next outbound pulse, enough to split a red carrier in a single hit.
A mistimed attempt locks out the shortcut for that discharge. The automatic refill still works.
Opening a stack leaves a banked double pulse intact. The blue counter on the launcher reports live
charge. It turns red at two cells and gold on a successful rewind. The stationary battery dial
appears when the charge is low or empty. Narrow viewports and reduced motion keep it visible
throughout the run.

## Reusing the motion

`RelayCommand02.sample` reads mapped actions and buffered mouse motion. `RelayPilot02.steer` writes the same command
type. `RelayRun02.advance` is the only gameplay step. Give it one command per 60 Hz tick. The view consumes
its results immediately. A frame can be displayed later without changing the order of animation cues.

- `RelayGesture02.advance` combines walking, airborne motion, landing, charge, retrieval and a per-pulse
  impulse. The tray, support wrist and pressure fingers settle independently. Their tick guard prevents
  duplicate impulses on redraw. A pulse remains available as soon as its gameplay cooldown expires.
  The squeeze closes the index finger, retracts the launch rails and lifts the four cooling shutters.
  Subsequent pulses in a burst build extra kick until the springs return to rest.
- `RelayMagnet02.grip` gives each hand a socket and orientation. For a new tool, put both sockets
  in its resting frame and draw it under the same sprung parent. `RelayArmature02.pose` solves each
  wrist against its handle and delegates the elbow to `RivetArmIK3D.elbow` in the shared field
  folder. Give the solver the shoulder, wrist, outward bend direction and two link lengths.
  The three knuckles and opposing thumb carry independent child hinges. During retrieval the
  left hand projects the core onto its reach plane and curls its fingers around the lower rim.
- `RelayCassette02` supplies the detachable left handle. `RelayGesture02` exposes extraction,
  finger spread, airborne arc, rotation and seating as fractions of one rewind. `RelaySpool02`
  keeps the reel on the solved palm between extraction and release, then catches it before
  closing the hand. A successful shortcut accelerates the remaining animation. Reduced motion
  shortens the throw and suppresses the turn.
- `RelayWake02` batches depth-tested strokes, beads and rings into a single transient surface.
  Its `path` method inverts perspective along a line. As a result a bolt covers the same visible
  fraction each tick on a nearby crate or a distant relay. Supply the camera to `begin`, author
  widths as a fraction of depth, and call `finish` once after all strokes.
- `RelayCurrent02.CONTACT` gives the visual transit in ticks. The mission commits the tag
  immediately. The displayed count, hit marker, flinch, metal response and relay keys wait
  for contact. A miss fades without an impact, a shield flashes cyan, a broken carrier scatters
  hot shards, and a powered pulse opens a second pressure ring. `RelayDashboard02.sync` samples
  counters each tick even if the host skips rendering a frame.
- `RelayRoute02.Flight.tag` records handedness, point of contact, tick, charge and ordinal. `RelayCarrier02`
  animates the hanging crate, pilot pod, claws and fans around the unchanged target. Couriers
  look at Rivet and flinch as the aim crosses them. Three ticks after contact, the struck
  assembly separates once. The chassis tumbles under gravity and
  sheds its arms nine and eighteen ticks later. A red plate inherits lateral motion, which keeps
  it clear of the second pulse. A boost carrier releases its pack and leaves.
  On the last courier, `RelayCore02` ejects each lost key from its rotating mount.
- `RelayStock02` shares castings between intact robots and debris. Use `RelayScrap02.toss` with a mesh, the mount's
  world transform, a velocity, an angular velocity and the contact radius. `RelayFall02.step` takes the
  carriage displacement for the tick. Debris tumbles, rebounds against deck or belt, shrinks near
  the camera, and retires in at most 102 ticks. The oldest of 72 slots is reused first.
  This is visual debris with no input, damage or route authority.
- `RelayTrails02` batches short glints and deck sparks into one mesh. The stronger cyan effect stays
  on the link. Reduced motion suppresses the glints, camera roll and speed overlay, softens
  the shoulders and limits debris. Hit reaction independently controls the stagger.
- The occasional barcoded packing slip uses `Loc.t` on a `RELAY__` key. The matching
  `@joke` variant follows the host's session choice.

## Art direction

The ivory pincers, hinge bolts and hazard cuffs follow the existing
`project/features/characters/art/d5/rivet/claw_grip.png` and
`project/features/characters/art/d5/portraits/rivet_neutral.png`.
The shell meter draws the game's own `project/features/characters/art/view/p55/rivet_bust_card.png`.
The meshes are procedural. The hand shader applies a stable sky fill,
metal edge highlights and tool-local wear so a camera turn does not drag scratches over a plate. The shipping labels, popped invoice, torn wiring and halo make the
consequences specific to the sorting line.

[Matthew Boehm's animation talk](https://www.gdcvault.com/play/1024319/Animation-Bootcamp-The-First-Person)
informed the decision to express character through the moving grip within the existing action window.
[Ryan Duffin's slides on first-person animation](https://media.gdcvault.com/gdc2013/slides/822362Duffin_Ryan_Giving%20Purpose%20To.pdf#page=14)
suggested staging the delayed free hand below the reticle.
[Riot's visual effects guidance](https://www.riotgames.com/en/artedu/visual-effects)
and [discussion of clarity](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)
informed the short impact, silhouette changes and restrained secondary sparks.

## Verification

Run the following from the repository root. Review and film use the same commands as the headless
pilot. Benchmark the live window separately because encoding adds overhead.

```powershell
node tools/tests/run_unit.mjs --select=test_studio_relay,test_relay_response
node tools/dev/field.mjs check 02
$env:RTAI_FIELD_TICKS='1,14,24,25,26,27,31,34,518,531,598,3999,4096,4124'
node tools/dev/field.mjs review 02
node tools/dev/field.mjs bench 02
node tools/dev/field.mjs film 02
```

Look in `build/field/02/` for the outcome, PNGs, pacing and film. The controller case in
`project/tests/unit/test_studio_relay.gd` runs a second route through the actual input map.
`RelayPadRoute02` injects the shipped joystick axes and buttons, misses the first rewind,
then times a second and uses its double pulse on a red shield. The test restores the action
map afterward. These are synthetic inputs, so also try the grip and timing on a physical pad.
For a manual check, hold RT or left click until the counter reads zero. Let the reel fall back
into the palm on its first turn, then hit A or E inside the mint band on the next. Fire again
immediately. The next pulse can split a red shield before the fingers finish settling.
Repeat with reduced motion enabled.

For frame review, use ticks relative to mission start at 60 Hz.

| Route | Ticks | What to inspect |
| --- | --- | --- |
| Pilot | 1–17 | The left fingers close around the live spool |
| Pilot | 24–31 | Counter holds until 26, the carrier comes apart at 27 |
| Pilot | 515–536 | The plate leaves before the second pulse hits |
| Pilot | 4079–4125 | The left hand leaves the grip and catches the core |
| Controller | 118–194 | Empty, extract, turn, catch and reseat |
| Controller | 450–504 | The second rewind succeeds at 485 and a gold pulse fires at 504 |

The test in `project/tests/unit/test_relay_response.gd` covers the projected travel, hit and miss
lifetimes, delayed counter, moving trigger and shutters, cartridge transfer, early powered shot and
sight clearance. For a visual replay of the controller path, install `RelayPadRoute02` after the
shipped actions, call `send(state)` immediately before each `game.advance(false)`, then release the
pad. Yield one engine frame after each injected jump so the next edge is distinct.
