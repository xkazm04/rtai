extends GutTest
## n45 (--free-spot-n45): the parked car's free place, a stuck car that leaves only out of the
## picture, and a police car's crew that gets out at its doors, on the GDScript reference
## (tests/parity holds the native twin to it).

const ROAD_Y: float = 64.0 * 4 + 12.0
const CAM: Vector2 = Vector2(64.0 * 4 + 40.0, ROAD_Y)
const LANE: float = ROAD_Y + 2.0

var _gen: CityGen


func before_all() -> void:
	_gen = CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)


func after_each() -> void:
	LaunchArgs.parse()


func _sim(mode: int) -> CitySimRef:
	var sim: CitySimRef = CitySimRef.new()
	sim.init(7)
	sim.set_radii(80.0, 160.0, 14.0)
	for cy: int in range(1, 4):
		for cx: int in range(1, 4):
			var c: CityChunk = _gen.gen_chunk(cx, cy)
			sim.stamp_chunk(cx, cy, c.tiles, c.cells)
	sim.set_free_spot(mode)
	return sim


func _police_car(sim: CitySimRef) -> void:
	var fl: int = SimConst.F_PROMOTED | SimConst.F_ENGAGED
	var spec: Array = [SimConst.K_PCAR, CAM.x, LANE, 1.0, 0.0, 8, fl, 17.0, LANE, 0]
	assert_eq(sim.spawn(PackedFloat64Array(spec)), 0)
	sim.set_police(CityHeatTune.load_table().sim_tune)
	sim.set_heat(3, CAM.x, LANE - 6.0)


## The officers on the street after each of `ticks` steps, and the last snapshot in `last`.
func _count_out(sim: CitySimRef, ticks: int, last: Array[PackedFloat64Array]) -> Array[int]:
	var seen: Array[int] = []
	for i: int in ticks:
		sim.step(SimClock.TICK_DT, CAM.x, CAM.y, CAM.x, LANE - 6.0)
		seen.append(sim.get_counters()[SimConst.CN_COPS])
	last.append(sim.snapshot())
	return seen


func test_off_the_squad_stands_there_at_once() -> void:
	var sim: CitySimRef = _sim(0)
	_police_car(sim)
	assert_eq(_count_out(sim, 1, []), [4] as Array[int])


func test_the_squad_gets_out_one_after_the_other_within_a_second() -> void:
	var sim: CitySimRef = _sim(1)
	_police_car(sim)
	var last: Array[PackedFloat64Array] = []
	var seen: Array[int] = _count_out(sim, 60, last)
	assert_eq(seen[0], 1, "the first at once")
	assert_eq(seen[-1], 4)
	for i: int in range(1, seen.size()):
		assert_between(seen[i] - seen[i - 1], 0, 1, "never two in one tick")
	assert_lt(seen.find(4), 40, "the last door opens well within a second")
	for r: int in range(SimConst.SNAP_STRIDE, last[0].size(), SimConst.SNAP_STRIDE):
		if last[0][r] < SimConst.SNAP_PROJ_BASE:
			assert_ne(int(last[0][r + 2]), SimConst.M_OUT, "a second on they are all at it")


func test_each_starts_under_the_roof_and_walks_without_a_jump() -> void:
	var sim: CitySimRef = _sim(1)
	_police_car(sim)
	var was: Dictionary[int, Vector2] = {}
	for i: int in 50:
		sim.step(SimClock.TICK_DT, CAM.x, CAM.y, CAM.x, LANE - 6.0)
		var s: PackedFloat64Array = sim.snapshot()
		for r: int in range(SimConst.SNAP_STRIDE, s.size() - 13, SimConst.SNAP_STRIDE):
			if s[r] >= SimConst.SNAP_PROJ_BASE:
				break
			var at: Vector2 = Vector2(s[r + 4], s[r + 5])
			var slot: int = int(s[r])
			if was.has(slot):
				assert_lt(at.distance_to(was[slot]), 0.5)
			else:
				assert_lt(absf(at.y - LANE), 0.8, "inside the car's body")
			was[slot] = at
	assert_eq(was.size(), 4)


func test_called_off_the_rest_stay_in_the_car() -> void:
	var sim: CitySimRef = _sim(1)
	_police_car(sim)
	@warning_ignore("return_value_discarded")
	_count_out(sim, 2, [])
	sim.set_heat(0, CAM.x, LANE - 6.0)
	assert_eq(_count_out(sim, 60, [])[-1], 1)


## A car wedged between two others' hull points for 25 s, seen (the picture on it) and unseen.
func test_a_stuck_car_goes_only_out_of_the_picture() -> void:
	var left: Array[int] = []
	for off: float in [0.0, 60.0]:
		var sim: CitySimRef = _sim(1)
		sim.set_obstacles(PackedFloat64Array([CAM.x + 6.0, LANE, CAM.x + 6.0, LANE - 4.0]))
		var spec: Array = [SimConst.K_CAR, CAM.x, LANE, 1.0, 0.0, 0, 0, 12.0, LANE, 0]
		assert_eq(sim.spawn(PackedFloat64Array(spec)), 0)
		for i: int in 25 * 60:
			sim.step(SimClock.TICK_DT, CAM.x - off, CAM.y, CAM.x - off, CAM.y)
		left.append(sim.get_counters()[SimConst.CN_CARS])
	assert_eq(left, [1, 0] as Array[int])


func test_the_parked_car_stands_at_the_kerb_out_of_the_lane() -> void:
	var sim: CitySimRef = _sim(1)
	var want: Vector2 = Vector2(CAM.x, LANE)
	var spots: CitySpawnSpots = CitySpawnSpots.new(sim)
	var at: Vector2 = spots.free_near(want, Vector2.LEFT, want + Vector2(0.0, 9.0))
	assert_almost_eq(at.y, LANE + 3.0, 0.01, "the kerb strip's middle")
	assert_lt(absf(at.x - want.x), CitySpawnSpots.REACH.x + 0.1)
	for x: float in [-2.5, 0.0, 2.5]:
		assert_eq(sim.cell_at(at.x + x, at.y), SimConst.C_PARK)


func test_with_no_kerb_free_it_moves_along_its_lane_off_another_car() -> void:
	var sim: CitySimRef = _sim(1)
	var want: Vector2 = Vector2(CAM.x, LANE)
	var spots: CitySpawnSpots = CitySpawnSpots.new(sim)
	for x: int in range(-20, 21):
		for y: float in [-7.0, 3.0]:
			for dy: float in [-0.5, 0.5]:
				var c: Vector2 = want + Vector2(x, y + dy)
				sim._s.cells[floori(c.y) * SimConst.W + floori(c.x)] = SimConst.C_PROP
	var spec: Array = [SimConst.K_CAR, CAM.x + 2.0, LANE, 1.0, 0.0, 0, 0, 12.0, LANE, 0]
	@warning_ignore("return_value_discarded")
	sim.spawn(PackedFloat64Array(spec))
	var at: Vector2 = spots.free_near(want, Vector2.LEFT, want + Vector2(0.0, 9.0))
	assert_almost_eq(at.y, LANE, 0.01, "in its lane")
	assert_gte(absf(at.x - CAM.x - 2.0), CitySpawnSpots.GAP_M)


func test_the_courts_car_stands_on_no_planter() -> void:
	var sim: CitySimRef = CitySimRef.new()
	var at: Vector2 = DriveStart.resolve(_gen, "downtown_court")
	var key: Vector2i = Vector2i((at / SimConst.CHUNK_M).floor())
	for cy: int in range(key.y - 1, key.y + 2):
		for cx: int in range(key.x - 1, key.x + 2):
			var c: CityChunk = _gen.gen_chunk(cx, cy)
			sim.stamp_chunk(cx, cy, c.tiles, c.cells)
	var want: Vector2 = DriveStart.car_spot("downtown_court", at)[0]
	var got: Vector2 = CitySpawnSpots.new(sim).free_near(want, Vector2.LEFT, at)
	assert_ne(got, want)
	assert_lt(got.distance_to(at), 14.0, "in his picture")
	for x: int in range(floori(got.x - 2.4), ceili(got.x + 2.4)):
		for y: int in range(floori(got.y - 1.1), ceili(got.y + 1.1)):
			assert_lt(sim.cell_at(x + 0.5, y + 0.5), SimConst.C_BUILD)


func test_alone_it_keeps_only_service_cars_clear() -> void:
	var sim: CitySimRef = _sim(1)
	var spots: CitySpawnSpots = CitySpawnSpots.new(sim)
	spots.queues = false
	spots.outside = PackedFloat64Array([CAM.x, LANE])
	assert_false(spots.take(Vector2(CAM.x + 4.0, LANE), 0))
	assert_true(spots.take(Vector2(CAM.x + 30.0, LANE), 0))
	assert_true(spots.take(Vector2(CAM.x + 31.0, LANE), 0), "the old street, one on the other")


## The tick of each of the squad's four first rounds, in order.
func _first_rounds(mode: int, seed_value: int) -> Array[int]:
	var sim: CitySimRef = _sim(mode)
	sim._s.rs = seed_value * 7919
	_police_car(sim)
	var fired: Dictionary[int, int] = {}
	for i: int in 400:
		sim.step(SimClock.TICK_DT, CAM.x, CAM.y, CAM.x, LANE - 9.0)
		for k: int in range(1, 5):
			if sim._s.kind[k] == SimConst.K_COP and sim._s.t1[k] > 0.24 and not fired.has(k):
				fired[k] = i
	var out: Array[int] = []
	out.assign(fired.values())
	return out


func test_the_squad_fights_at_most_a_second_later() -> void:
	for seed_value: int in range(1, 7):
		var off: Array[int] = _first_rounds(0, seed_value)
		var on: Array[int] = _first_rounds(1, seed_value)
		gut.p("seed %d: first rounds off %s, on %s" % [seed_value, off, on])
		assert_eq([off.size(), on.size()], [4, 4])
		for k: int in mini(off.size(), on.size()):
			assert_lte(on[k] - off[k], 60)


## no-standoff: a sedan left at the kerb is a prop to the city's people, and only while it stands.
func test_a_car_left_on_the_street_is_solid_until_he_drives_it() -> void:
	LaunchArgs.parse(PackedStringArray(["--free-spot-n45=on"]))
	var city: CitySystem = CitySystem.new(false)
	var ctx: WorldContext = World.build_context(EventBus.new(), Data, 3)
	city.setup(ctx)
	city.residency.update(CAM)
	var svc: VehicleService = VehicleService.new()
	svc.setup(ctx)
	svc.world = CityVehicleWorld.new(city)
	var at: Vector2 = CitySpawnSpots.new(city.sim).free_near(CAM, Vector2.LEFT, CAM)
	var car: VehicleBody = svc.spawn_parked(&"sedan", at, Vector2.LEFT)
	assert_eq(city.sim.cell_at(at.x + 0.5, at.y + 0.5), SimConst.C_PROP)
	assert_false(svc.world.solid(at.x, at.y), "not to itself: it would never drive off")
	city.sim.set_body(city.body.spec(at + Vector2(0.0, 0.6)))
	city.sim.step(SimClock.TICK_DT, at.x, at.y, at.x, at.y)
	city.body.take(city.sim.body_result())
	assert_gt(city.body.pos.distance_to(at), 1.2, "Rivet does not stand in it")
	var kerb: Vector2 = at + Vector2(0.0, 2.0)
	assert_eq(svc.try_enter(kerb), car.id, "he gets in from the pavement")
	svc.step(1, TickInput.new())
	assert_eq(city.sim.cell_at(at.x + 0.5, at.y + 0.5), SimConst.C_PARK, "driven, it is no wall")
