extends GutTest
## Night n39 police cruisers (sim, under CarsN39.on()): none without the flag or the heat; from
## wanted level 2 a cruiser joins on Rivet's trail behind him, follows it round a corner, closes
## and hits his car; when he gets out it brakes; a second one follows after the gap.


func after_each() -> void:
	CarsN39.override = ""


## An empty free-roam city: the cruisers act only where the port says so.
class City:
	extends VehicleWorld

	func open_city() -> bool:
		return true


func _service(night: bool, bus: EventBus) -> VehicleService:
	CarsN39.override = "on" if night else "off"
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	svc.world = City.new()
	return svc


## Rivet drives east at a steady 16 m/s for `ticks` (the throttle holds it).
func _cruise(svc: VehicleService, from: int, ticks: int) -> void:
	for t: int in ticks:
		var gas: float = clampf(16.0 - svc.driving.speed(), 0.0, 1.0)
		svc.step(from + t, TickInput.new(0, 0, -roundi(gas * TickInput.AXIS_MAX)))


func _seated(svc: VehicleService) -> VehicleBody:
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	return car


func test_no_cruiser_without_the_flag_or_the_heat() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var off: VehicleService = _service(false, bus)
	assert_null(off.night)
	var on: VehicleService = _service(true, bus)
	@warning_ignore("return_value_discarded")
	_seated(on)
	_cruise(on, 0, 400)
	assert_eq(on.night.pursuit.sent, 0, "driving unwanted: nobody comes")
	assert_eq(on.cars.size(), 1)


func test_a_cruiser_joins_behind_closes_and_rams() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(true, bus)
	var car: VehicleBody = _seated(svc)
	bus.wanted_changed.emit(2)
	_cruise(svc, 0, 240)
	var pursuit: VehiclePursuit = svc.night.pursuit
	assert_eq(pursuit.sent, 1, "one cruiser once there is 44 m of trail")
	var cop: VehicleBody = svc.cars[1]
	assert_eq(cop.profile.id, &"police_cruiser")
	assert_lt(cop.pos.x, car.pos.x - 10.0, "it joins behind him")
	var gap: float = car.pos.distance_to(cop.pos)
	_cruise(svc, 240, 240)
	assert_lt(car.pos.distance_to(cop.pos), gap, "and closes")
	_cruise(svc, 480, 420)
	assert_gt(car.hp_lost + cop.hp_lost, 0.0, "until it hits his car")
	assert_gt(pursuit.sent, 1, "more follow after the gap")
	assert_lte(pursuit.cars.size(), VehiclePursuit.MAX_CARS, "never more than two at once")


func test_the_cruiser_brakes_when_rivet_gets_out() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(true, bus)
	@warning_ignore("return_value_discarded")
	_seated(svc)
	bus.wanted_changed.emit(3)
	_cruise(svc, 0, 260)
	var cop: VehicleBody = svc.cars[1]
	assert_gt(cop.speed(), 8.0)
	svc.driving.vel = Vector2.ZERO
	@warning_ignore("return_value_discarded")
	svc.exit()
	for t: int in 240:
		svc.step(1000 + t, TickInput.new())
	assert_lt(cop.speed(), 0.5, "nobody to hunt: it stops")


func test_a_cruiser_pins_a_stopped_car_across_its_nose() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(true, bus)
	var car: VehicleBody = _seated(svc)
	bus.wanted_changed.emit(2)
	_cruise(svc, 0, 250)
	var cop: VehicleBody = svc.cars[1]
	var pinned: int = 0
	for t: int in 540:  # Rivet stands on the brake and stays in the car
		svc.step(250 + t, TickInput.new(1 << VehicleService.BIT_HANDBRAKE, 0, 0))
		var rel: Vector2 = cop.pos - car.pos
		if rel.dot(car.head) > 1.5 and rel.length() < 8.0 and cop.speed() < 1.0:
			pinned += 1
	assert_gt(pinned, 90, "a cruiser sits stopped ahead of his centre, close on his nose")
	assert_lt(car.hp_lost, 40.0, "without ramming him to pieces on the way")


## One bystander standing in the cruiser's way, counted when struck.
class WalkWorld:
	extends VehicleWorld
	var struck: int = 0

	func open_city() -> bool:
		return true

	func people_near(at: Vector2, _radius: float) -> PackedFloat64Array:
		return PackedFloat64Array([3.0, at.x, at.y, 0.0])

	func strike_person(_slot: int, _vel: Vector2, kill: bool) -> bool:
		struck += 1
		return kill


func test_a_cruiser_runs_nobody_over() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(true, bus)
	var world: WalkWorld = WalkWorld.new()
	svc.world = world
	@warning_ignore("return_value_discarded")
	_seated(svc)
	_cruise(svc, 0, 60)
	var mine: int = world.struck
	assert_gt(mine, 0, "Rivet's car does strike the person in its footprint")
	bus.wanted_changed.emit(2)
	svc.world = City.new()
	_cruise(svc, 60, 240)
	assert_eq(svc.night.pursuit.cars.size(), 1)
	var cop: VehicleBody = svc.cars[1]
	var contacts: VehicleContacts = svc._contacts
	contacts.begin()
	svc.world = world
	world.struck = 0
	svc._collide(cop)
	assert_eq(world.struck, 0, "the cruiser strikes nobody")


func test_no_cruiser_outside_the_city() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(true, bus)
	svc.world = VehicleWorld.new()
	@warning_ignore("return_value_discarded")
	_seated(svc)
	bus.wanted_changed.emit(3)
	_cruise(svc, 0, 400)
	assert_eq(svc.night.pursuit.sent, 0, "a quest stage or an arena: no cruiser joins")


## The service's hashed state after `ticks` of a wanted drive: a weave at 16 m/s, a hard brake
## in the middle (the cruisers PIT, stall, pin and let crews out on the way).
func _chase_state(ticks: int) -> PackedByteArray:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(true, bus)
	@warning_ignore("return_value_discarded")
	_seated(svc)
	bus.wanted_changed.emit(3)
	for t: int in ticks:
		var gas: float = clampf(16.0 - svc.driving.speed(), 0.0, 1.0)
		var steer: int = 40 if (t / 90) % 2 == 0 else -40
		var brake: bool = t > 500 and t < 620
		var buttons: int = (1 << VehicleService.BIT_HANDBRAKE) if brake else 0
		svc.step(t, TickInput.new(buttons, steer, -roundi(gas * TickInput.AXIS_MAX)))
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	svc.write_state(out)
	return out.data_array


func test_the_same_chase_twice_is_the_same_state() -> void:
	var first: PackedByteArray = _chase_state(900)
	var again: PackedByteArray = _chase_state(900)
	assert_gt(first.size(), 100)
	assert_eq(first, again, "no draw, no clock, no frame in the cruisers: a replay reproduces them")
