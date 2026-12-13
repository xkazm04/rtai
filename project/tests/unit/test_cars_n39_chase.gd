extends GutTest
## Night n39, the chase as a game (sim, under CarsN39.on()): the PIT's twist works both ways and
## only with the flag; the tail takes the slot at his rear quarter, turns in and spins a car
## that cruises straight; the flank passes and slows in front of him; a brake-checked cruiser
## stalls; a cruiser in sight keeps the heat and a wall blinds it.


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


## The spin a sedan doing 15 m/s east takes from a cruiser pushed into its rear quarter from
## the north side.
func _quarter_hit(night: bool) -> float:
	CarsN39.override = "on" if night else "off"
	var rules: VehicleDamage = VehicleDamage.load_rules()
	var profiles: Dictionary[StringName, VehicleProfile] = VehicleProfile.load_all()
	var contacts: VehicleContacts = VehicleContacts.new(rules, profiles)
	var car: VehicleBody = VehicleBody.new(1, profiles[&"sedan"], Vector2.ZERO, Vector2.RIGHT)
	car.vel = Vector2.RIGHT * 15.0
	var cop: VehicleBody = VehicleBody.new(
		2, profiles[&"police_cruiser"], Vector2(-2.5, -2.0), Vector2.RIGHT
	)
	cop.vel = Vector2(15.0, 3.0)
	contacts.pair(cop, car)
	return absf(car.spin)


func test_a_hit_on_the_rear_quarter_spins_the_car_further_only_with_the_flag() -> void:
	var before: float = _quarter_hit(false)
	var night: float = _quarter_hit(true)
	assert_gt(before, 0.2, "the base turns the struck car a little")
	assert_almost_eq(night, minf(before * VehicleTwist.GAIN, VehicleBody.SPIN_MAX), 0.01)


func test_the_twist_needs_speed_a_tail_hit_and_a_side_on_normal() -> void:
	var p: VehicleProfile = VehicleProfile.load_all()[&"sedan"]
	var car: VehicleBody = VehicleBody.new(1, p, Vector2.ZERO, Vector2.RIGHT)
	car.vel = Vector2.RIGHT * 15.0
	assert_true(VehicleTwist.struck(car, -1.25, Vector2.UP, 2.0), "tail, from the side, at speed")
	assert_false(VehicleTwist.struck(car, 1.25, Vector2.UP, 2.0), "a hit on the nose is no PIT")
	assert_false(VehicleTwist.struck(car, -1.25, Vector2.LEFT, 2.0), "a shunt from behind neither")
	car.vel = Vector2.RIGHT * 5.0
	assert_false(VehicleTwist.struck(car, -1.25, Vector2.UP, 2.0), "nor a crawling car")


func test_the_tail_takes_the_slot_then_turns_in_on_his_tail() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	@warning_ignore("return_value_discarded")
	_wanted(svc, bus, Vector2(100, 0), Vector2.RIGHT * 16.0)
	var d: VehiclePursuitDrive = svc.night.pursuit.drive_by
	var cop: VehicleBody = _cop(svc, Vector2(92, -2.3), Vector2.RIGHT * 16.0)
	assert_true(svc.night.pursuit.drive(cop, svc))
	assert_eq(d.pits, 0, "6 m short of the slot: still coming up")
	assert_gt(d.throttle, 0.3, "faster than he is until it is beside his quarter")
	cop.pos = Vector2(98, -2.3)
	assert_true(svc.night.pursuit.drive(cop, svc))
	assert_eq(d.pits, 1, "in the slot: the PIT begins")
	assert_gt(d.steer, 0.3, "the wheel toward his tail (he is to its right)")
	assert_gt(d.throttle, 0.5)


func test_the_flank_passes_wide_then_slows_in_front_of_him() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	@warning_ignore("return_value_discarded")
	_wanted(svc, bus, Vector2(100, 0), Vector2.RIGHT * 16.0)
	var d: VehiclePursuitDrive = svc.night.pursuit.drive_by
	@warning_ignore("return_value_discarded")
	_cop(svc, Vector2(60, 0), Vector2.RIGHT * 16.0)
	var flank: VehicleBody = _cop(svc, Vector2(99, -3.0), Vector2.RIGHT * 16.0)
	assert_true(svc.night.pursuit.drive(flank, svc))
	assert_gt(d.throttle, 0.5, "beside him: it pulls ahead")
	assert_almost_eq(d.steer, 0.0, 0.25, "and stays out wide while it passes")
	flank.pos = Vector2(108, 0)
	assert_true(svc.night.pursuit.drive(flank, svc))
	assert_lt(d.throttle, -0.5, "in front of his nose: it slows the pair down")
	assert_gt(d.box_ticks, 0)


func test_a_cruiser_whose_nose_is_stopped_stalls_then_runs_again() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	@warning_ignore("return_value_discarded")
	_wanted(svc, bus, Vector2(100, 0), Vector2.RIGHT * 16.0)
	var pursuit: VehiclePursuit = svc.night.pursuit
	var cop: VehicleBody = _cop(svc, Vector2(60, 0), Vector2.RIGHT * 20.0)
	pursuit.track(svc)
	cop.vel = Vector2.RIGHT * 19.8
	pursuit.track(svc)
	assert_false(pursuit.stalled(cop.id), "braking is not a hit")
	cop.vel = Vector2.RIGHT * 14.0
	pursuit.track(svc)
	assert_true(pursuit.stalled(cop.id), "6 m/s gone from the nose in a tick: stalled")
	assert_eq(pursuit.stalls, 1)
	assert_true(pursuit.drive(cop, svc))
	assert_true(pursuit.drive_by.handbrake, "a stalled cruiser stands")
	for t: int in VehiclePursuit.STALL_TICKS:
		pursuit.track(svc)
	assert_false(pursuit.stalled(cop.id), "and runs again after the stall")


func test_a_cruiser_in_sight_keeps_the_heat_and_a_wall_blinds_it() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	@warning_ignore("return_value_discarded")
	_wanted(svc, bus, Vector2(50, 0), Vector2.RIGHT * 10.0)
	var pursuit: VehiclePursuit = svc.night.pursuit
	var cop: VehicleBody = _cop(svc, Vector2(20, 0), Vector2.RIGHT * 10.0)
	pursuit.track(svc)
	assert_true(pursuit.sees, "30 m behind him on an open street")
	(svc.world as City).wall = true
	pursuit.track(svc)
	assert_false(pursuit.sees, "a wall between them")
	(svc.world as City).wall = false
	cop.pos = Vector2(-20, 0)
	pursuit.track(svc)
	assert_false(pursuit.sees, "too far behind")


func test_the_tail_spins_a_car_that_cruises_straight() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	var car: VehicleBody = _wanted(svc, bus, Vector2.ZERO, Vector2.RIGHT * 16.0)
	var turned: float = 0.0
	var first: int = -1
	for t: int in 1200:
		var gas: float = clampf(16.0 - car.vel.dot(car.head), 0.0, 1.0)
		svc.step(t, TickInput.new(0, 0, -roundi(gas * TickInput.AXIS_MAX)))
		turned = maxf(turned, absf(car.head.angle()))
		if first < 0 and svc.night.pursuit.drive_by.pits > 0:
			first = t
	gut.p(
		(
			"pits %d first at %d turned %.2f rad hp %.1f"
			% [svc.night.pursuit.drive_by.pits, first, turned, car.hp_lost]
		)
	)
	assert_gt(svc.night.pursuit.drive_by.pits, 0, "it reaches the slot and turns in")
	assert_gt(turned, 0.7, "and his car comes round by 40 degrees or more")
	assert_lt(car.hp_lost, 40.0, "a PIT turns the car, it does not wreck it")
