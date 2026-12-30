extends GutTest
## n45 (--chase-clean-n45): a called police car stops short of what stands in its way, a roadblock's
## cruisers do not stand in each other nor on somebody, a car is sent to a free piece of lane, and
## the cars somebody left are solid on foot without ever holding Rivet.

const CAM: Vector2 = Vector2(320.0, 320.0)
const POINT: Vector2 = Vector2(340.0, 324.0)
const TUNE: PackedFloat64Array = [0.0, 3.0, 4.0, 6.0, 10.0, 3.0, 1.4, 2.0, 12.0, 4.0, 4.0, 6.0, 8.0]
const DRAWN: Vector2 = Vector2(2.43, 1.05)
const LANE_Y: float = 326.0
const CALLED: int = SimConst.F_PROMOTED | SimConst.F_ENGAGED


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray([]))


func test_a_called_car_stops_short_of_the_one_that_stands_there() -> void:
	assert_lt(_gap_behind_a_parked_car(false), DRAWN.x * 2.0, "without the rule it slides into it")
	var gap: float = _gap_behind_a_parked_car(true)
	assert_gt(gap, DRAWN.x * 2.0 + 0.3, "with it there is air between them")
	assert_lt(gap, 9.0, "and it still comes right up to it")


func test_what_stands_across_the_lane_counts_and_what_stands_beside_it_does_not() -> void:
	var car: Vector4 = Vector4(0.0, 0.0, 1.0, 0.0)
	var behind: float = CruiserRoom.room_to(car, Vector4(12.0, 0.0, 1.0, 0.0))
	assert_almost_eq(behind, 12.0 - 2.0 * CruiserRoom.HALF.x, 0.001)
	var across: float = CruiserRoom.room_to(car, Vector4(12.0, 3.0, 0.0, 1.0))
	assert_almost_eq(
		across, 12.0 - CruiserRoom.HALF.x - CruiserRoom.HALF.y, 0.001, "its nose is in"
	)
	assert_eq(
		CruiserRoom.room_to(car, Vector4(12.0, 4.0, 1.0, 0.0)), CruiserRoom.REACH_M, "a lane on"
	)
	assert_eq(CruiserRoom.room_to(car, Vector4(-6.0, 0.0, 1.0, 0.0)), CruiserRoom.REACH_M, "behind")


func test_a_clear_road_asks_for_nothing() -> void:
	var sim: CitySimRef = _road()
	@warning_ignore("return_value_discarded")
	_send(sim, 290.0, CALLED)
	_step(sim)
	assert_eq(_points(sim).size(), 0)


func test_the_cruisers_of_a_block_do_not_stand_in_each_other() -> void:
	assert_gt(
		_shared(_block(0.0, false)), 0.1, "nose to tail they are longer than the road is wide"
	)
	var apart: Array[Vector4] = _block(CityRoadblock.APART_M, false)
	assert_eq(apart.size(), 2, "still two")
	assert_eq(_shared(apart), 0.0)
	assert_almost_eq(absf(apart[0].y - apart[1].y), CityRoadblock.APART_M, 0.01, "one a lane")
	assert_almost_eq(apart[0].x, apart[1].x, 0.01, "in one line, with no notch to run into")


func test_a_block_waits_until_the_car_on_its_place_is_gone() -> void:
	assert_eq(_block(CityRoadblock.APART_M, true).size(), 0)


func test_a_car_is_sent_only_to_a_free_piece_of_lane() -> void:
	var sim: CitySimRef = _road()
	@warning_ignore("return_value_discarded")
	_send(sim, 300.0, SimConst.F_PROMOTED)
	_step(sim)
	var snap: PackedFloat64Array = sim.snapshot()
	assert_false(CruiserRoom.is_open(snap, Vector2(305.0, LANE_Y), CityDispatch.CLEAR_M))
	assert_true(CruiserRoom.is_open(snap, Vector2(312.0, LANE_Y), CityDispatch.CLEAR_M))
	assert_true(
		CruiserRoom.is_open(snap, Vector2(305.0, 322.0), CityDispatch.CLEAR_M), "other lane"
	)


func test_a_left_car_stops_rivet_and_never_holds_him() -> void:
	var cars: Array[VehicleBody] = [_sedan()]
	var beside: Vector2 = Vector2(0.0, 2.6)
	var at: Vector2 = beside
	for i: int in 60:
		at = RoamCars.past(cars, at, at + Vector2(0.0, -0.1), 0.42)
	assert_gt(at.y, VehicleBody.PARKED_HALF.y, "he does not walk into it")
	assert_lt(at.length(), VehicleService.ENTER_R, "but he is near enough to get in")
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		at = way * 0.2  # it was pushed over him: whichever way he is nearer to, he gets out
		for i: int in 80:
			at = RoamCars.past(cars, at, at + way * 0.1, 0.42)
		assert_gt(at.length(), VehicleBody.PARKED_HALF.y, "out towards %s" % way)


func test_the_car_he_drives_is_not_one_he_left() -> void:
	var svc: VehicleService = VehicleService.new()
	var car: VehicleBody = _sedan()
	svc.cars = [car] as Array[VehicleBody]
	assert_eq(RoamCars.left(svc, Vector2.ZERO).size(), 1)
	svc.driving = car
	assert_eq(RoamCars.left(svc, Vector2.ZERO).size(), 0)


func test_the_switch_is_off_by_default_and_the_umbrella_turns_it_on() -> void:
	LaunchArgs.parse(PackedStringArray([]))
	assert_false(CruiserRoom.on())
	LaunchArgs.parse(PackedStringArray(["--n45=on"]))
	assert_true(CruiserRoom.on())


func test_quest_one_keeps_its_blocks() -> void:
	LaunchArgs.parse(PackedStringArray(["--chase-clean-n45=on"]))
	for quest: bool in [true, false]:
		var ctx: WorldContext = WorldContext.new(
			EventBus.new(), DataStore.new(), SimClock.new(), RngRegistry.new(1)
		)
		autofree(ctx.events)
		autofree(ctx.data)
		var city: CitySystem = CitySystem.new(false)
		city.setup(ctx)
		var heat: CityHeat = CityHeat.new(city)
		heat.quest_meter = HeatMeter.new(ctx.events) if quest else null
		heat.setup(ctx)
		assert_eq(heat.roadblock.apart_m, 0.0 if quest else CityRoadblock.APART_M)
		assert_eq(heat.dispatch.clear_m, 0.0 if quest else CityDispatch.CLEAR_M)


## How far behind the car that stands at x 334 a called one stops, coming at 17 m/s.
func _gap_behind_a_parked_car(rule: bool) -> float:
	var sim: CitySimRef = _road()
	@warning_ignore("return_value_discarded")
	_send(sim, 334.0, SimConst.F_PROMOTED | SimConst.F_PARKED)
	var car: int = _send(sim, 285.0, CALLED)
	for t: int in 420:
		sim.set_obstacles(_points(sim) if rule else PackedFloat64Array())
		_step(sim)
	return 334.0 - CityWallMap.pos(sim, car).x


func _points(sim: CitySimRef) -> PackedFloat64Array:
	var snap: PackedFloat64Array = sim.snapshot()
	return CruiserRoom.points(snap, _rows(snap), [] as Array[Vector4])


func _rows(snap: PackedFloat64Array) -> PackedInt32Array:
	var rows: PackedInt32Array = PackedInt32Array()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] < SimConst.SNAP_PROJ_BASE and int(snap[r + 1]) == SimConst.K_PCAR:
			@warning_ignore("return_value_discarded")
			rows.append(r)
	return rows


func _road() -> CitySimRef:
	var sim: CitySimRef = CitySimRef.new()
	CityRoadMap.paint(sim)
	sim.set_police(TUNE)
	sim.set_heat(2, POINT.x, POINT.y)
	return sim


func _send(sim: CitySimRef, x: float, flags: int) -> int:
	var spec: Array = [SimConst.K_PCAR, x, LANE_Y, 1.0, 0.0, 8, flags, 17.0, LANE_Y, 0]
	return sim.spawn(PackedFloat64Array(spec))


func _step(sim: CitySimRef) -> void:
	sim.step(SimClock.TICK_DT, CAM.x, CAM.y, POINT.x, POINT.y)


func _block(gap: float, taken: bool) -> Array[Vector4]:
	var sim: CitySimRef = CitySimRef.new()
	CityRoadMap.paint_cross(sim)
	sim.set_police(TUNE)
	var rb: CityRoadblock = CityRoadblock.new()
	rb.cars = PackedInt32Array([0, 0, 0, 2])
	rb.delay_ticks = 0
	rb.ahead_m = Vector2(10.0, 90.0)
	rb.apart_m = gap
	if taken:
		var spec: Array = [SimConst.K_CAR, 302.0, 322.0, 1.0, 0.0, 0, 0, 0.0, 322.0, 0]
		@warning_ignore("return_value_discarded")
		sim.spawn(PackedFloat64Array(spec))
	for t: int in 3:
		@warning_ignore("return_value_discarded")
		rb.step(sim, t, 3, Vector2(250.0 + 4.0 * t, 322.0))
	var out: Array[Vector4] = []
	var snap: PackedFloat64Array = sim.snapshot()
	for r: int in _rows(snap):
		out.append(Vector4(snap[r + 4], snap[r + 5], snap[r + 6], snap[r + 7]))
	return out


func _shared(cars: Array[Vector4]) -> float:
	var two: Array[DoctorThing] = []
	for c: Vector4 in cars:
		two.append(DoctorThing.car("c", 8, Vector2(c.x, c.y), Vector2(c.z, c.w)))
	return DoctorThing.shared(two[0], two[1])


func _sedan() -> VehicleBody:
	var kinds: Dictionary[StringName, VehicleProfile] = VehicleProfile.load_all()
	return VehicleBody.new(1, kinds[&"sedan"], Vector2.ZERO, Vector2.RIGHT)
