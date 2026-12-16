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
Opening a stack leaves a banked double pulse intact.

## Reusing the motion

`RelayCommand02.sample` reads mapped actions and buffered mouse motion. `RelayPilot02.steer` writes the same command
type. `RelayRun02.advance` is the only gameplay step. Give it one command per 60 Hz tick. The view consumes
its results immediately. A frame can be displayed later without changing the order of animation cues.

- `RelayGesture02.advance` combines walking, airborne motion, landing, charge, retrieval and a per-pulse
  impulse. The tray and wrist springs settle independently. Their tick guard prevents duplicate
  impulses on redraw. A pulse remains available as soon as its gameplay cooldown expires.
- `RelayMagnet02.PORT` and `RelayMagnet02.STARBOARD` describe the two grip points. To fit a new prop, place the
  sockets in the prop's resting frame and draw it under the same sprung parent. `RelayArmature02.pose`
  places the palm, opens two jaws around a hinge, and solves an analytic elbow on each side.
  During the final link the left jaw opens, projects the core onto the reachable plane, and
  grips its lower edge as it arrives. Impact opens the jaw briefly before a second impulse
  settles it back on the handle. Keep the shoulder-to-wrist distance within the two links'
  reach, and keep the bend pole off that axis.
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
The meshes are procedural. The shipping labels, popped invoice, torn wiring and halo make the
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
node tools/tests/run_unit.mjs --select=test_studio_relay
node tools/dev/field.mjs check 02
$env:RTAI_FIELD_TICKS='1,24,31,34,518,531,3999,4096,4124'
node tools/dev/field.mjs review 02
node tools/dev/field.mjs bench 02
node tools/dev/field.mjs film 02
```

Look in `build/field/02/` for the outcome, PNGs, pacing and film. The controller case in
`project/tests/unit/test_studio_relay.gd` runs a second route through the actual input map.
`RelayPadRoute02` injects the shipped joystick axes and buttons, misses the first rewind,
then times a second and uses its double pulse on a red shield. The test restores the action
map afterward. These are synthetic inputs, so also try the grip and timing on a physical pad.
For a manual check, run the spool dry, let the first rewind expire, then try the shortcut on
the next discharge. Check the two opposing pincers open and close cleanly, the powered hit ejects
a red plate, and a miss leaves the target assembly intact. Repeat with reduced motion enabled.
