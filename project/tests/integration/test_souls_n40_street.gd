extends GutTest
## n40 souls in the real gauntlet street with its parked cars: Dent's one press, aimed down the
## road at a knot, throws the nearest curb car into it; the car's curb box leaves the walls and
## the street rebuilds its route map; the same input twice ends in the same state; with the
## flag off the car stays parked behind its box.

const PRESS_TICK: int = 30
const TICKS: int = 70
const REACH: float = 8.0
## The knot down the road from Rivet (+x).
const KNOT: Array[Vector2] = [Vector2(8.0, 0.4), Vector2(8.6, -0.6), Vector2(7.4, -0.3)]

var _actions_before: Array[StringName] = []


func before_all() -> void:
	_actions_before = InputMap.get_actions()


## A street session adds its actions to the InputMap: take them out again (no leak).
func after_all() -> void:
	for action: StringName in InputMap.get_actions():
		if not _actions_before.has(action):
			InputMap.erase_action(action)


func after_each() -> void:
	SoulsN39.forced = -1
	SoulsN40.forced = -1
	GauntletCars.mode = &""


class Pad:
	extends InputSource
	var stage: ArenaStage

	func sample(tick: int) -> TickInput:
		var actions: PlayerActions = stage.pilot.actions
		var bits: int = 0
		if tick == PRESS_TICK:
			var forms: GhostForms = stage.pilot.ghosts.forms
			bits |= 1 << actions.bit(GhostNumberKeys.action(forms.table, &"dent"))
		bits |= PlayerCommand.pack_aim(Vector2.RIGHT, actions, REACH)
		return TickInput.new(bits, 0, 0)


## The parked car nearest `at`.
func _nearest(cars: GauntletCars, at: Vector2) -> VehicleBody:
	var best: VehicleBody = null
	for car: VehicleBody in cars.parked.values():
		if best == null or car.pos.distance_to(at) < best.pos.distance_to(at):
			best = car
	return best


## The cops down the road from Rivet.
func _knot(arena: CombatArena) -> void:
	for off: Vector2 in KNOT:
		var cop: Fighter = arena.squad_ai.spawn_member(arena, arena.rivet.pos + off, &"patrol_cop")
		cop.pos = arena.rivet.pos + off


## One run: where the car ended, whether its box still stops a round, the hash.
func _run(flag: int) -> Dictionary:
	SoulsN39.forced = 1
	SoulsN40.forced = flag
	GauntletCars.mode = &"on"
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var pad: Pad = Pad.new()
	var run: GauntletRun = GauntletRun.new()
	run.seed = 24
	var session: GauntletSession = GauntletSession.open_street(bus, data, run, pad)
	pad.stage = session.stage
	var arena: CombatArena = session.stage.arena
	var car: VehicleBody = _nearest(session.cars, Vector2(13.0, 0.0))
	var parked: Vector2 = car.pos
	arena.rivet.pos = Vector2(parked.x - 2.0, 0.0)
	session.pilot.ghosts.forms.apply_locks([&"dent"] as Array[StringName])
	session.pilot.ghosts.transform_unlocked = false
	_knot(arena)
	var map_before: GuardRouteMap = arena.guard_map
	for i: int in TICKS:
		session.step()
	var inside: float = parked.y - signf(parked.y) * 0.6  # the box's road half, off the curb
	var walls: ArenaWalls = session.stage.walls
	var across: bool = walls.blocks(
		Vector2(parked.x - 3.0, inside), Vector2(parked.x + 3.0, inside)
	)
	var out: Dictionary = {
		"hash": session.world.loop().state_hash(),
		"moved_m": car.pos.distance_to(parked),
		"wreck": car.state == VehicleBody.State.WRECK,
		"box": across,
		"map_rebuilt": arena.guard_map != map_before,
		"blasts": session.pilot.ghosts.deploy.dump.car_bomb.blasts,
		"kills": arena.kills,
	}
	session.close()
	bus.free()
	data.free()
	return out


func test_dent_throws_the_street_car_into_the_knot_and_its_box_goes_with_it() -> void:
	var first: Dictionary = _run(1)
	var wreck: bool = first["wreck"]
	var moved: float = first["moved_m"]
	var blasts: int = first["blasts"]
	var box: bool = first["box"]
	var rebuilt: bool = first["map_rebuilt"]
	assert_true(wreck, "the car went up: %s" % first)
	assert_gt(moved, 3.0, "it left the curb")
	assert_eq(blasts, 1)
	assert_false(box, "no box left at the curb")
	assert_true(rebuilt, "the street rebuilt its route map")
	var again: Dictionary = _run(1)
	assert_eq(again, first, "the same input, the same state")


func test_with_the_flag_off_the_car_stays_behind_its_box() -> void:
	var plain: Dictionary = _run(0)
	var wreck: bool = plain["wreck"]
	var moved: float = plain["moved_m"]
	var box: bool = plain["box"]
	var blasts: int = plain["blasts"]
	assert_false(wreck, "%s" % plain)
	assert_eq(moved, 0.0)
	assert_true(box, "its box still stops a round")
	assert_eq(blasts, 0)
