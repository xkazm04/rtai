# Dockstrike · the radio blockade

Run `node tools/dev/field.mjs play 08` in the repository root. The host can
return a mission result to a caller. The prototype changes no campaign data.

## Play

Hold the western robot forge and destroy the military transmitter in the east
before the 105 second deadline. The first order starts the clock. The blue walls
intercept direct rounds aimed through them. Trucks can lob shells over them.
Pull a unit out of the landing area while a rocket is still in flight.

Each pump that you do not own feeds a mortar and adds 41 percentage points
of armor at the transmitter. Trace its pipe to the corresponding amber light
above the radio. Capturing both exposes the radio. An EMP centred on the
radio bypasses both defenses for 238 ticks, even if the army has the pumps.
Already launched shells keep flying. Raid with the fast gunners during the
jam or build forward sentries and escort the howitzers under cover.

| Order | Mouse and keyboard | Controller |
| --- | --- | --- |
| Select | Click a robot or drag a box. Hold Shift to extend the group | Left stick moves the reticle. Press or drag with A |
| Move or focus fire | Right click ground or an enemy | X |
| Add to route | Shift + right click | Hold Y and press X |
| Select by portrait | Click one or right click to select its whole class | A or X over a portrait |
| Select every mobile robot | Space | B |
| Rally new recruits | Click the forge, then a point on the street | A on the forge, then A on the street |
| Build or use EMP | Click a command or press 1 through 4 | Point at a command with the reticle and press A |
| Place a sentry or EMP | Click the target. Right click to cancel | A to place, X to cancel |
| Zoom | Wheel or Page Up and Page Down | Shoulder buttons |
| Pan when zoomed | Move to a field edge or click the overview | Move the reticle to the edge of the field |

Hover a portrait to see that robot's range. To plan a raid, pick the gunners,
right click a rally point, then hold Shift and right click the pump and radio
in turn. Each robot can queue six more orders after the active one. A new
order without Shift replaces the route. If a target is destroyed before the
squad reaches it, the next order takes over.

A pair of gunners costs 45 scrap. A howitzer costs 70. Its splash can punish a
column but a moving target may leave the impact point. The forge queues up to
four purchases and reserves room for them against the fifteen-robot limit.
Recruits normally join the selection. With a rally flag up, new units go
straight to it without joining your current squad. Pick a lane before the first
purchase or redirect the next batch during assembly. Right click or press X to
cancel a change. Select the forge twice to clear the flag.

The army reads strength in each lane and can
send a column to the weakest one. Red chevrons warn which approach it chose.

For a balance check run `node tools/tests/run_unit.mjs --select=test_dock_orders,test_dock_tactics,test_dockstrike`.
This covers the one-order rush, aiming with a moving camera, input events arriving
within one tick, blocked spawns, formation orders, full queues, lost
targets, control of the pumps and a full siege.
The mouse test flanks north, rallies just inside the near lip of the pump,
then targets the radio and jams it. Clicking on a soldier instead selects
that soldier as the focus target. Clicking on a mortar focuses the entire
radio emplacement, even if its pump has disabled the gun.

## Build a different map

- `lanes.gd` owns the navigation grid, rubble, pump footprints and cover. Both
  teams use the same path query. Rebuild the grid when structures fall or rise.
  Set the visible markers from those positions. Keep the three approaches open.
- `piece.gd` steers ahead along a clear stretch of the path. Separate mobile
  units while walking as well as at rest so tanks and squads can meet at a
  choke point. Check intermediate footprints and the final position.
- `battery.gd` assigns threats to the two mortars. Their coverage and strength
  come from the same pump and EMP state as the pipes, header and armor readout.
- `front.gd` runs the 60 Hz simulation. Units contest each pump within 88
  logical pixels. A team with a majority captures a neutral pump in 132 ticks.
  Capture takes twice as long against an occupied meter. An owned pump pays
  four scrap per second over the passive three and permits forward sentries.
- `orders.gd` validates the price, population and site before charging the
  player. Sentries cost 65. EMP jams a 124-pixel area for almost four seconds
  and needs 17 seconds to recharge. Both the player and pilot use those checks.
- `fire.gd` commits each artillery destination at launch. A shell keeps flying
  if its shooter dies. The view reconstructs trails and debris from hit times.
  The simulation never reads back from the view or its zoom.
- `scope.gd` converts between map and screen. The pilot moves the camera to
  show its decisions. Manual players control zoom and pan. Reduced motion
  suppresses automatic zoom and impact shake.
- `report()` records remaining forge and radio health, casualties, spawns,
  orders, pulses, mortar rounds, damage absorbed by armor or walls, scrap and time
  holding pumps. A second held pump contributes one more pump tick per tick.

Use `node tools/tests/run_unit.mjs --select=test_dockstrike,test_field_board`
for coverage. Run `node tools/dev/field.mjs check 08` for the accelerated
fight. `review 08`, `film 08` and `bench 08` exercise the same orders.

The field's `ensemble.gd` plays original cached samples and per-scene instruments
through the game music bus. Create an AudioService before mounting it. Advance
the score on mission ticks. The march gains a new part per controlled pump and
the radio sounds a warning as each wave is dispatched.

The original bridge repair concept remains in the first gallery. This combat
pass uses the [plaza and unit sheets](../../../art_src/dock_quay.manifest.json),
[effects sheet](../../../art_src/dock_aftermath.manifest.json)
and [district props](../../../art_src/dock_outskirts.manifest.json).
The overview and attack map assume one bounded battlefield. Test travel and
reinforcement time again before using this for a scrolling campaign map.
