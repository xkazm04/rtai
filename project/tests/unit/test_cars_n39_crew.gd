extends GutTest
## Night n39, the crew of a hunting cruiser (sim, under CarsN39.on()): a cruiser stopped by a
## pinned car lets its crew out once and hunts no more; none gets out while he is moving; the
## crew gets out when Rivet leaves his car; a parked cruiser holds its place in the pack until
## he is away; a wanted episode sends only so many cruisers.


## An empty free-roam city that counts the crews let out and can stand a wall at x 30..31.
class City:
	extends VehicleWorld
	var crews: Array[bool] = []
	var wall: bool = false

	func open_city() -> bool:
		return true

	func solid(x: float, _y: float) -> bool:
		return wall and x >= 30.0 and x < 31.0

	func crew_out(_at: Vector2, _head: Vector2, _toward: Vector2, squad: bool) -> int:
		crews.append(squad)
		return 4 if squad else 2


func after_each() -> void:
	CarsN39.override = ""


func _service(bus: EventBus) -> VehicleService:
	CarsN39.override = "on"
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	svc.world = City.new()
	return svc


## Rivet seated and wanted at `level`, his car at `at` doing `vel`.
func _wanted(
	svc: VehicleService, bus: EventBus, at: Vector2, vel: Vector2, level: int = 2
) -> VehicleBody:
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	car.pos = at
	car.vel = vel
	car.head = vel.normalized() if vel.length() > 0.1 else Vector2.RIGHT
	bus.wanted_changed.emit(level)
	return car


## A cruiser registered by hand at `at` doing `vel` (the next in the pack: tail, then flank).
func _cop(svc: VehicleService, at: Vector2, vel: Vector2) -> VehicleBody:
	var cop: VehicleBody = svc.spawn_parked(
		VehiclePursuit.KIND, at, Vector2.RIGHT, VehiclePursuit.ART
	)
	cop.vel = vel
	svc.night.pursuit.cars.append(cop.id)
	svc.night.pursuit.cursor[cop.id] = 0
	return cop


func test_a_cruiser_stopped_by_a_pinned_car_lets_its_crew_out_once() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	@warning_ignore("return_value_discarded")
	_wanted(svc, bus, Vector2(50, 0), Vector2.ZERO, 3)
	var pursuit: VehiclePursuit = svc.night.pursuit
	var cop: VehicleBody = _cop(svc, Vector2(56, 3), Vector2.ZERO)
	var city: City = svc.world as City
	for t: int in VehiclePursuitCrew.WAIT_TICKS - 1:
		pursuit.track(svc)
	assert_eq(city.crews.size(), 0, "not before it has stood a moment")
	pursuit.track(svc)
	assert_eq(city.crews.size(), 1)
	assert_true(city.crews[0], "the wanted level 3 squad gets out")
	assert_eq(pursuit.crew.out, 4)
	assert_false(pursuit.cursor.has(cop.id), "the cruiser hunts no more")
	assert_false(pursuit.drive(cop, svc), "and is a parked car")
	for t: int in 120:
		pursuit.track(svc)
	assert_eq(city.crews.size(), 1, "one crew a cruiser")


func test_no_crew_from_a_cruiser_that_is_still_chasing() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	@warning_ignore("return_value_discarded")
	_wanted(svc, bus, Vector2(50, 0), Vector2.RIGHT * 16.0)
	var pursuit: VehiclePursuit = svc.night.pursuit
	@warning_ignore("return_value_discarded")
	_cop(svc, Vector2(44, 0), Vector2.ZERO)
	for t: int in 120:
		svc.driving.vel = Vector2.RIGHT * 16.0
		svc.driving.pos = Vector2(50, 0)
		pursuit.track(svc)
	assert_eq((svc.world as City).crews.size(), 0, "he is moving: nobody gets out")


func test_the_crew_gets_out_when_rivet_leaves_his_car() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var car: VehicleBody = _wanted(svc, bus, Vector2(50, 0), Vector2.ZERO)
	@warning_ignore("return_value_discarded")
	_cop(svc, Vector2(25, 0), Vector2.RIGHT * 12.0)
	car.vel = Vector2.ZERO
	@warning_ignore("return_value_discarded")
	svc.exit()
	for t: int in 300:
		svc.step(t, TickInput.new())
	var city: City = svc.world as City
	assert_eq(city.crews.size(), 1, "it brakes where it is and its crew gets out")
	assert_false(city.crews[0], "wanted level 2: the crew, not the squad")
	assert_eq(svc.night.pursuit.cars.size(), 0)


func test_an_episode_sends_only_so_many_cruisers() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	@warning_ignore("return_value_discarded")
	_wanted(svc, bus, Vector2.ZERO, Vector2.RIGHT * 16.0)
	var pursuit: VehiclePursuit = svc.night.pursuit
	for t: int in 4000:
		var gas: float = clampf(16.0 - svc.driving.speed(), 0.0, 1.0)
		svc.step(t, TickInput.new(0, 0, -roundi(gas * TickInput.AXIS_MAX)))
		for id: int in pursuit.cars.duplicate():  # every cruiser that joins is lost at once
			svc.cars.erase(VehiclePursuit.body(svc, id))
	assert_eq(pursuit.sent, VehiclePursuit.EPISODE_CARS[2], "wanted level 2: four, then no more")
	bus.wanted_changed.emit(0)
	bus.wanted_changed.emit(2)
	for t: int in 600:
		var gas: float = clampf(16.0 - svc.driving.speed(), 0.0, 1.0)
		svc.step(4000 + t, TickInput.new(0, 0, -roundi(gas * TickInput.AXIS_MAX)))
	assert_gt(pursuit.sent, VehiclePursuit.EPISODE_CARS[2], "a new wanted episode sends again")


func test_a_parked_cruiser_holds_its_place_until_rivet_is_away() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var car: VehicleBody = _wanted(svc, bus, Vector2(50, 0), Vector2.ZERO)
	var pursuit: VehiclePursuit = svc.night.pursuit
	var cop: VehicleBody = _cop(svc, Vector2(56, 3), Vector2.ZERO)
	for t: int in VehiclePursuitCrew.WAIT_TICKS:
		pursuit.track(svc)
	assert_true(pursuit.crew.parked.has(cop.id))
	assert_eq(
		pursuit.crew.holding(svc, car.pos), 1, "its crew is out by him: it counts in the pack"
	)
	assert_eq(pursuit.crew.holding(svc, car.pos + Vector2(60, 0)), 0, "he got away: it is let go")
	assert_false(pursuit.crew.parked.has(cop.id))


func test_the_crew_gets_out_on_open_ground_never_on_a_car() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var car: VehicleBody = _wanted(svc, bus, Vector2(50, 0), Vector2.ZERO)
	var cop: VehicleBody = _cop(svc, Vector2(50, 6), Vector2.ZERO)
	assert_eq(
		VehiclePursuitCrew.door(cop, svc, car.pos), Vector2(50, 4), "Rivet's side when it is open"
	)
	cop.pos = Vector2(50, 3.4)
	assert_eq(
		VehiclePursuitCrew.door(cop, svc, car.pos), Vector2(50, 5.4), "hull to hull: the far door"
	)
	var other: VehicleBody = _cop(svc, Vector2(50, 6.6), Vector2.ZERO)
	assert_eq(
		VehiclePursuitCrew.door(cop, svc, car.pos), Vector2(46, 3.4), "boxed both sides: behind it"
	)
	assert_ne(
		VehiclePursuitCrew.door(other, svc, car.pos), Vector2(50, 4.6), "nor onto the first cruiser"
	)
