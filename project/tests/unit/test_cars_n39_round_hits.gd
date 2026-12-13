extends GutTest
## Night n39 round 4, a pinned car with a crew at the door is a target (sim, under CarsN39.on()): a
## police round inside the hull of Rivet's stopped car with a crewed cruiser by it hits it once, as
## the cop pistol through the car rules; a moving car, a still car with no crew by it and a round
## outside the hull are missed; a hit that would wreck the car lights
## its fuse instead (the pin's countdown); the city's snapshot parse finds the rounds.


## An empty free-roam city with rounds standing where the test puts them.
class City:
	extends VehicleWorld
	var rounds: PackedFloat64Array = PackedFloat64Array()

	func open_city() -> bool:
		return true

	func rounds_near(_at: Vector2, _radius: float) -> PackedFloat64Array:
		return rounds


func after_each() -> void:
	CarsN39.override = ""


func _seated(vel: Vector2) -> VehicleService:
	CarsN39.override = "on"
	var svc: VehicleService = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	svc.world = City.new()
	var car: VehicleBody = svc.spawn_parked(&"sedan", Vector2.ZERO, Vector2.RIGHT)
	@warning_ignore("return_value_discarded")
	svc.try_enter(car.pos)
	car.vel = vel
	var cop: VehicleBody = svc.spawn_parked(
		VehiclePursuit.KIND, Vector2(0, 4), Vector2.RIGHT, VehiclePursuit.ART
	)
	svc.night.pursuit.crew.parked[cop.id] = true  # a cruiser that let its crew out, at his door
	return svc


func _shoot(svc: VehicleService, id: int, at: Vector2) -> void:
	(svc.world as City).rounds = PackedFloat64Array([1000 + id, at.x, at.y])


func test_a_round_in_a_still_cars_hull_hits_it_once() -> void:
	var svc: VehicleService = _seated(Vector2.ZERO)
	_shoot(svc, 3, Vector2(1.0, 0.4))
	var hits: VehicleRoundHits = svc.night.rounds
	for _t: int in 5:  # the same round inside the hull for five ticks: one hit
		hits.settle(svc)
	assert_eq(hits.hits, 1)
	var want: float = VehicleCombatRules.shipped().car_hp(&"sedan", hits.round_hp, &"pistol")
	assert_almost_eq(svc.driving.hp_lost, want, 0.001)
	assert_gt(want, 100.0 / 17.0, "a sedan takes at most 16 pistol rounds")
	assert_eq(svc.driving.scrape_at, Vector2(1.0, 0.4), "the hit marks the hull at the round")


func test_the_round_is_the_cop_pistol_at_the_fight_hp_scale() -> void:
	var pistol: WeaponSpec = WeaponTable.shipped().weapons[&"pistol"]
	assert_almost_eq(VehicleRoundHits.new().round_hp, pistol.damage * 0.01, 0.0001)


func test_a_moving_car_and_a_round_outside_the_hull_are_missed() -> void:
	var svc: VehicleService = _seated(Vector2(VehiclePursuitCrew.PIN_MPS + 0.5, 0.0))
	_shoot(svc, 1, Vector2(0.5, 0.0))
	svc.night.rounds.settle(svc)
	assert_eq(svc.night.rounds.hits, 0, "a car under way is missed, as before")
	svc.driving.vel = Vector2.ZERO
	_shoot(svc, 2, Vector2(0.0, VehicleContacts.HALF_W + 0.2))
	svc.night.rounds.settle(svc)
	_shoot(svc, 3, Vector2(VehicleContacts.HALF_L + 0.2, 0.0))
	svc.night.rounds.settle(svc)
	assert_eq(svc.night.rounds.hits, 0, "beside or past the hull: missed")
	assert_eq(svc.driving.hp_lost, 0.0)


func test_a_still_car_with_no_crew_by_it_is_missed() -> void:
	var svc: VehicleService = _seated(Vector2.ZERO)
	svc.night.pursuit.crew.parked.clear()
	_shoot(svc, 5, Vector2(0.5, 0.0))
	svc.night.rounds.settle(svc)
	assert_eq(svc.night.rounds.hits, 0, "a car in a jam or at a junction: the rounds pass")


func test_a_round_that_would_wreck_the_pinned_car_lights_its_fuse() -> void:
	var svc: VehicleService = _seated(Vector2.ZERO)
	var car: VehicleBody = svc.driving
	car.hp_lost = svc.rules.hp - 0.5
	_shoot(svc, 4, Vector2(-1.0, 0.0))
	svc.step(1, TickInput.new())
	assert_eq(svc.night.rounds.hits, 1)
	assert_true(svc.night.fuse.blast.fuses.has(car.id), "the wreck is put off: it burns")
	assert_ne(car.state, VehicleBody.State.WRECK)
	assert_eq(svc.driving, car, "he is still in it: get out or drive")


func test_no_round_hits_without_the_flag() -> void:
	CarsN39.override = "off"
	var svc: VehicleService = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	assert_null(svc.night, "flag off: no night layer, rounds pass as before")


func test_the_city_snapshot_parse_finds_rounds_after_the_actors() -> void:
	var snap: PackedFloat64Array = PackedFloat64Array()
	@warning_ignore("return_value_discarded")
	snap.resize(SimConst.SNAP_STRIDE * 2)  # two actors (zeros)
	snap.append_array([SimConst.SNAP_PROJ_BASE + 0, 5.0, 5.0])
	snap.append_array([SimConst.SNAP_PROJ_BASE + 7, 1.0, 0.5])
	var near: PackedFloat64Array = CityChase.rounds_near(snap, Vector2.ZERO, 3.0)
	assert_eq(near, PackedFloat64Array([SimConst.SNAP_PROJ_BASE + 7, 1.0, 0.5]))
