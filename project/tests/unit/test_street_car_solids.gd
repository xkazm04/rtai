extends GutTest
## StreetCarSolids (--street-wrecks-n45): a car on the gauntlet street is solid where it is drawn
## and nowhere else; with the switch off the street is as it was.

const ON: String = "--street-wrecks-n45=on"
const OFF: String = "--street-wrecks-n45=off"
const SPOT: Vector2 = Vector2(15.0, 0.0)
const RADIUS: float = 0.35

var _actions_before: Array[StringName] = []
var _sessions: Array[GauntletSession] = []


func before_all() -> void:
	_actions_before = InputMap.get_actions()


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions_before.has(id):
			InputMap.erase_action(id)


func after_each() -> void:
	for s: GauntletSession in _sessions:
		s.stage.pilot.ghosts.deploy.dump.fling.car = null
		s.close()
	_sessions.clear()
	LaunchArgs.parse()


## The street with one car of its first block left, and that block's other props gone.
func _open(flag: String) -> GauntletSession:
	LaunchArgs.parse(PackedStringArray(["--street-cars=on", "--n40=on", flag]))
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var run: GauntletRun = GauntletRun.new()
	run.seed = 3
	var s: GauntletSession = GauntletSession.open_street(bus, data, run)
	_sessions.append(s)
	return s


## A parked car of the first block, taken off its kerb and laid on SPOT as a wreck by Dent.
func _thrown(s: GauntletSession, angle: float) -> VehicleBody:
	var car: VehicleBody = s.stage.vehicles.cars[0]
	@warning_ignore("return_value_discarded")
	DentCurbGap.on_stage(s.stage, car.pos)
	car.pos = SPOT
	car.head = Vector2.from_angle(angle)
	car.soul_hijacked = true
	car.state = VehicleBody.State.WRECK
	return car


func _step(s: GauntletSession, ticks: int) -> void:
	for i: int in ticks:
		s.step()


func _pushed(s: GauntletSession, at: Vector2) -> float:
	return s.stage.walls.push_out(at, RADIUS).distance_to(at)


func test_off_a_thrown_wreck_is_air_as_before() -> void:
	var s: GauntletSession = _open(OFF)
	var car: VehicleBody = _thrown(s, 0.6)
	_step(s, 30)
	assert_false(StreetCarSolids.on())
	assert_true(s.stage.walls.moving.is_empty())
	assert_almost_eq(_pushed(s, car.pos), 0.0, 0.001)


func test_a_thrown_wreck_stops_steps_rounds_and_routes_where_it_lies() -> void:
	var s: GauntletSession = _open(ON)
	assert_true(StreetCarSolids.on())
	var kerb: Vector2 = s.stage.vehicles.cars[0].pos
	var car: VehicleBody = _thrown(s, 0.6)
	_step(s, 30)
	var side: Vector2 = car.head.orthogonal() * 2.5
	var map: GuardRouteMap = s.stage.arena.guard_map
	assert_gt(_pushed(s, car.pos), 0.9)
	assert_true(s.stage.walls.blocks(car.pos - side, car.pos + side), "a round")
	assert_false(map.clear_line(car.pos - side, car.pos + side), "a way")
	assert_gt(map.route(car.pos - side, car.pos + side).size(), 1, "a way round it")
	assert_almost_eq(_pushed(s, kerb), 0.0, 0.001, "nothing is left at the kerb")
	assert_false(s.stage.pilot.motion.vault.probe.clear_at(car.pos, RADIUS), "no vault into it")


func test_a_pushed_car_takes_its_box_along() -> void:
	var s: GauntletSession = _open(ON)
	var car: VehicleBody = s.stage.vehicles.cars[0]
	var kerb: Vector2 = car.pos
	car.pos += Vector2(6.0, 0.0)
	_step(s, 2)
	assert_almost_eq(_pushed(s, kerb), 0.0, 0.001)
	assert_gt(_pushed(s, car.pos), 0.9)


func test_a_car_cleared_away_leaves_no_wall() -> void:
	var s: GauntletSession = _open(ON)
	var kerb: Vector2 = s.stage.vehicles.cars[0].pos
	s.stage.vehicles.cars.remove_at(0)
	_step(s, 2)
	assert_almost_eq(_pushed(s, kerb), 0.0, 0.001)
	var wreck: VehicleBody = _thrown(s, 0.0)
	_step(s, 3)
	assert_gt(_pushed(s, SPOT), 0.9)
	s.stage.vehicles.cars.erase(wreck)
	_step(s, 2)
	assert_almost_eq(_pushed(s, SPOT), 0.0, 0.001)
	assert_true(s.stage.arena.guard_map.clear_line(SPOT + Vector2.UP * 2, SPOT + Vector2.DOWN * 2))


func test_a_car_in_dents_hands_is_not_solid() -> void:
	var s: GauntletSession = _open(ON)
	var car: VehicleBody = _thrown(s, 0.6)
	car.state = VehicleBody.State.INTACT
	s.stage.pilot.ghosts.deploy.dump.fling.car = car
	_step(s, 3)
	assert_almost_eq(_pushed(s, car.pos), 0.0, 0.001)
	s.stage.pilot.ghosts.deploy.dump.fling.car = null
	_step(s, 3)
	assert_gt(_pushed(s, car.pos), 0.0, "let go of, it lies on the street")


func test_a_man_under_a_landing_car_is_pushed_out_step_by_step() -> void:
	var s: GauntletSession = _open(ON)
	var arena: CombatArena = s.stage.arena
	var man: Fighter = arena.squad_ai.spawn_member(arena, SPOT, &"patrol_cop")
	man.pos = SPOT + Vector2(0.3, 0.2)
	@warning_ignore("return_value_discarded")
	_thrown(s, 0.0)
	var worst: float = 0.0
	for i: int in StreetCarSolids.SWELL_TICKS + 4:
		var from: Vector2 = man.pos
		s.step()
		worst = maxf(worst, from.distance_to(man.pos))
	assert_lt(_pushed(s, man.pos), 0.05, "he is out")
	assert_lt(worst, 0.4, "and was not thrown")


func test_a_man_who_walks_into_a_cars_end_goes_round_it() -> void:
	var s: GauntletSession = _open(ON)
	var arena: CombatArena = s.stage.arena
	var car: VehicleBody = s.stage.vehicles.cars[0]
	var end: float = VehicleCover.HALF.x + RADIUS
	var man: Fighter = arena.squad_ai.spawn_member(arena, car.pos, &"patrol_cop")
	man.pos = car.pos - Vector2(end, 0.0)
	var e: EnemyAgent = arena.squad_ai.mind_for(man).agent
	var slip: StreetCarSlip = StreetCarSlip.new()
	for i: int in 240:
		e.vel = Vector2(2.0, 0.0)  # he wants to go on, whatever stands there
		man.pos = StreetCarSlip._kept(arena, man.pos + e.vel * SimClock.TICK_DT, RADIUS)
		slip.step(arena, [car] as Array[VehicleBody])
	assert_gt(man.pos.x, car.pos.x + end, "past the car after 4 s")


func test_parked_cars_keep_their_boxes_and_nothing_else_is_added() -> void:
	var s: GauntletSession = _open(ON)
	var plain: GauntletSession = _open(OFF)
	_step(s, 5)
	_step(plain, 5)
	assert_true(s.stage.walls.moving.is_empty())
	assert_eq(s.stage.walls.boxes, plain.stage.walls.boxes)


func test_the_pieces_never_reach_out_of_the_hull() -> void:
	for i: int in 24:
		var x: Vector2 = Vector2.from_angle(TAU * i / 24.0)
		var frame: Transform2D = Transform2D(x, x.orthogonal(), SPOT)
		for box: Rect2 in StreetCarSolids.pieces(frame):
			for corner: Vector2 in [
				box.position,
				box.end,
				Vector2(box.position.x, box.end.y),
				Vector2(box.end.x, box.position.y)
			]:
				var local: Vector2 = (frame.affine_inverse() * corner).abs()
				assert_lt(local.x, VehicleCover.HALF.x + 0.02)
				assert_lt(local.y, VehicleCover.HALF.y + 0.02)
