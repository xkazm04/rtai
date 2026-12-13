extends GutTest
## Night n39 police cruisers, the two driving rules (sim, under CarsN39.on()): a bend on the trail
## is braked for, and a ram is followed by a beat of dropping back before the next one.


## An empty free-roam city: the cruisers act only where the port says so.
class City:
	extends VehicleWorld

	func open_city() -> bool:
		return true


func after_each() -> void:
	CarsN39.override = ""


func _service(bus: EventBus) -> VehicleService:
	CarsN39.override = "on"
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	svc.world = City.new()
	return svc


## Rivet seated and wanted, his car put at `at` doing `vel`, and one cruiser registered by hand.
func _hunt(svc: VehicleService, bus: EventBus, at: Vector2, vel: Vector2) -> VehicleBody:
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	car.pos = at
	car.vel = vel
	car.head = vel.normalized()
	bus.wanted_changed.emit(2)
	var cop: VehicleBody = svc.spawn_parked(
		VehiclePursuit.KIND, Vector2.ZERO, Vector2.RIGHT, VehiclePursuit.ART
	)
	svc.night.pursuit.cars.append(cop.id)
	svc.night.pursuit.cursor[cop.id] = 0
	return cop


func test_a_cruiser_slows_for_a_bend_on_the_trail() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var cop: VehicleBody = _hunt(svc, bus, Vector2(100, 60), Vector2.DOWN * 15.0)
	var pursuit: VehiclePursuit = svc.night.pursuit
	for k: int in 26:  # he drove east along y 0 to x 100, then south
		@warning_ignore("return_value_discarded")
		pursuit.trail.append(Vector2(4.0 * k, 0.0))
	for k: int in range(1, 15):
		@warning_ignore("return_value_discarded")
		pursuit.trail.append(Vector2(100.0, 4.0 * k))
	cop.pos = Vector2(20, 0)
	cop.vel = Vector2.RIGHT * 20.0
	pursuit.cursor[cop.id] = 6  # the trail point just ahead of it
	assert_true(pursuit.drive(cop, svc))
	assert_gt(pursuit.drive_by.throttle, 0.5, "a straight trail ahead: on the throttle")
	cop.pos = Vector2(86, 0)
	pursuit.cursor[cop.id] = 22
	assert_true(pursuit.drive(cop, svc))
	assert_lt(pursuit.drive_by.throttle, 0.0, "the corner 14 m ahead: braking down to its speed")


func test_a_cruiser_eases_off_after_a_ram_then_comes_again() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var cop: VehicleBody = _hunt(svc, bus, Vector2(50, 0), Vector2.RIGHT * 8.0)
	var pursuit: VehiclePursuit = svc.night.pursuit
	cop.pos = Vector2(45.5, 0)
	cop.vel = Vector2.RIGHT * 9.0
	assert_true(pursuit.drive(cop, svc))
	assert_lte(pursuit.drive_by.throttle, -0.3, "bumper to bumper: it lifts")
	cop.pos = Vector2(38, 0)
	assert_true(pursuit.drive(cop, svc))
	assert_lte(pursuit.drive_by.throttle, -0.3, "and keeps dropping back for the beat")
	for t: int in VehiclePursuitDrive.BACKOFF_TICKS + 1:
		pursuit.track(svc)
	assert_true(pursuit.drive(cop, svc))
	assert_gt(pursuit.drive_by.throttle, 0.0, "then it comes again")


## A street with sim cars on it: `cars` holds VehicleWorld.CAR_STRIDE records.
class Traffic:
	extends VehicleWorld
	var cars: PackedFloat64Array = PackedFloat64Array()

	func cars_near(_at: Vector2, _radius: float) -> PackedFloat64Array:
		return cars

	func add(at: Vector2, mps: float) -> void:
		cars.append_array([cars.size(), 0.0, at.x, at.y, 1.0, 0.0, mps, 0.0])


func test_a_cruiser_swerves_round_slow_traffic_and_brakes_only_for_a_wall_of_it() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var road: Traffic = Traffic.new()
	svc.world = road
	var cop: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, Vector2.ZERO, Vector2.RIGHT, 8)
	cop.vel = Vector2.RIGHT * 24.0
	var go: Vector2 = Vector2(0.0, 1.0)
	assert_eq(VehiclePursuitAvoid.around(cop, svc, go), go, "an empty road: the stick as it was")
	road.add(Vector2(20, 0), 24.0)
	assert_eq(
		VehiclePursuitAvoid.around(cop, svc, go), go, "a car ahead at its own speed is no obstacle"
	)
	road.cars.clear()
	road.add(Vector2(20, 0.3), 8.0)
	var round: Vector2 = VehiclePursuitAvoid.around(cop, svc, go)
	assert_ne(round.x, 0.0, "a slow car ahead: the wheel toward a free line")
	assert_gte(round.y, 0.0, "and no brake: it goes round")
	road.cars.clear()
	for y: float in [-2.4, 0.0, 2.4]:
		road.add(Vector2(13, y), 0.0)
	assert_lt(
		VehiclePursuitAvoid.around(cop, svc, go).y, 0.0, "every line shut close ahead: the brake"
	)
	road.cars.clear()
	for y: float in [-2.4, 0.0, 2.4]:
		road.add(Vector2(38, y), 0.0)
	var far: Vector2 = VehiclePursuitAvoid.around(cop, svc, go)
	assert_lt(far.y, 0.0, "at 24 m/s it brakes for a wall of cars 38 m off")
	cop.vel = Vector2.RIGHT * 10.0
	assert_eq(
		VehiclePursuitAvoid.around(cop, svc, go), go, "at 10 m/s that wall is not yet its business"
	)


## A wall along y 4..5 for x under 96: the inside of a corner at (100, 0).
class Corner:
	extends VehicleWorld

	func open_city() -> bool:
		return true

	func solid(x: float, y: float) -> bool:
		return x < 96.0 and y >= 4.0 and y < 5.0


func test_a_cruiser_cuts_the_trails_corner_only_where_the_road_is_clear() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var cop: VehicleBody = _hunt(svc, bus, Vector2(100, 60), Vector2.DOWN * 15.0)
	var pursuit: VehiclePursuit = svc.night.pursuit
	for k: int in 26:  # he drove east along y 0 to x 100, then south
		@warning_ignore("return_value_discarded")
		pursuit.trail.append(Vector2(4.0 * k, 0.0))
	for k: int in range(1, 15):
		@warning_ignore("return_value_discarded")
		pursuit.trail.append(Vector2(100.0, 4.0 * k))
	cop.pos = Vector2(90, 0)
	pursuit.cursor[cop.id] = 23  # the point at x 92
	var open: Vector4 = VehiclePursuitTrail.next(pursuit, cop, svc.driving, svc)
	assert_eq(
		Vector2(open.x, open.y), Vector2(100, 8), "open ground: straight at a point past the corner"
	)
	svc.world = Corner.new()
	cop.pos = Vector2(86, 0)
	pursuit.cursor[cop.id] = 22  # the point at x 88
	var walled: Vector4 = VehiclePursuitTrail.next(pursuit, cop, svc.driving, svc)
	assert_eq(Vector2(walled.x, walled.y), Vector2(100, 0), "a wall inside the corner: round it")
	assert_eq(walled.z, VehiclePursuitTrail.BEND_MPS, "and down to the bend's speed")
