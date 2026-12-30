extends GutTest
## n45 (--free-spot-n45): a hunting cruiser that has stopped lets its officers out one after the
## other, and an officer who turns from crowd into fighter is drawn at once.


class Crew:
	extends VehicleCrewExit
	var left: Array[int] = []

	func size(squad: bool) -> int:
		return 4 if squad else 2

	func out(_b: VehicleBody, _door: Vector2, _to: Vector2, _squad: bool, k: int) -> bool:
		left.append(k)
		return true


class City:
	extends VehicleWorld

	func open_city() -> bool:
		return true


func after_each() -> void:
	LaunchArgs.parse()
	CarsN39.override = ""


func _service(bus: EventBus) -> VehicleService:
	LaunchArgs.parse(PackedStringArray(["--free-spot-n45=on"]))
	CarsN39.override = "on"
	var svc: VehicleService = VehicleService.new()
	svc.setup(World.build_context(bus, DataStore.new(), 1))
	svc.world = City.new()
	svc.world.crew = Crew.new()
	return svc


func test_a_stopped_cruiser_opens_its_doors_in_turn() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var svc: VehicleService = _service(bus)
	bus.wanted_changed.emit(3)
	var cop: VehicleBody = svc.spawn_parked(VehiclePursuit.KIND, Vector2(6, 3), Vector2.RIGHT, 8)
	var hunt: VehiclePursuit = svc.night.pursuit
	hunt.cars.append(cop.id)
	hunt.cursor[cop.id] = 0
	var crew: Crew = svc.world.crew as Crew
	for t: int in VehiclePursuitCrew.WAIT_TICKS:
		hunt.track(svc)
	assert_eq(crew.left, [0] as Array[int], "one is out")
	for t: int in VehicleCrewDoors.GAP_TICKS:
		hunt.track(svc)
	assert_eq(crew.left, [0, 1] as Array[int])
	for t: int in 120:
		hunt.track(svc)
	assert_eq(crew.left, [0, 1, 2, 3] as Array[int], "the squad, once")
	assert_eq(hunt.crew.out, 4)


func test_an_officer_starts_in_the_car_and_walks_to_the_old_place() -> void:
	var sim: CitySimRef = CitySimRef.new()
	var car: Array[Vector2] = [
		Vector2(300, 300), Vector2.RIGHT, Vector2(300, 298), Vector2(310, 290)
	]
	for k: int in 4:
		assert_true(CityCrewExit.new(null).into(sim, car, true, k))
	var s: PackedFloat64Array = sim.snapshot()
	var places: Array[int] = []
	for k: int in 4:
		var r: int = k * SimConst.SNAP_STRIDE
		assert_eq(int(s[r + 2]), SimConst.M_OUT)
		assert_almost_eq(s[r + 5], 300.0 - SimConst.CREW_SEAT_M, 0.001, "under the roof")
		places.append(roundi((sim._s.jx[k] - 300.0) * 10.0))
	places.sort()
	assert_eq(places, [-21, -7, 7, 21] as Array[int], "in 0.1 m: where they used to appear")


func test_the_pocket_waits_for_one_who_is_still_getting_out() -> void:
	var sim: CitySimRef = CitySimRef.new()
	var car: Array[Vector2] = [
		Vector2(300, 300), Vector2.RIGHT, Vector2(300, 298), Vector2(310, 290)
	]
	@warning_ignore("return_value_discarded")
	CityCrewExit.new(null).into(sim, car, true, 0)
	assert_eq(RoamCops.within(sim, Vector2(300, 300), 18.0).size(), 0)
	sim._s.mode[0] = SimConst.M_WALK
	assert_eq(RoamCops.within(sim, Vector2(300, 300), 18.0).size(), 1)


func test_someone_new_is_picked_at_once() -> void:
	var drawn: Array[bool] = []
	for mode: String in ["off", "on"]:
		LaunchArgs.parse(PackedStringArray(["--free-spot-n45=" + mode]))
		var bus: EventBus = autofree(EventBus.new())
		var rigs: CharacterRigs = add_child_autofree(CharacterRigs.new())
		rigs.setup(World.build_context(bus, DataStore.new(), 1))
		for frame: int in 2:
			rigs.feed.count = 0
			for k: int in frame + 1:
				rigs.meet(frame == 1 and k == 0)
				@warning_ignore("return_value_discarded")
				rigs.feed.put(k, k + 1, BodyPlan.Kind.COP, Vector2(k * 40.0, 0.0), Vector2.ZERO)
			rigs.step_ticks(1)
		drawn.append(rigs.rig_for(2) != null)
	assert_eq(drawn, [false, true] as Array[bool])
