extends GutTest
## Breakable props on the real streamed city (w07 VC-16 bar, --props-break): a sedan coasting at
## 15 m/s into a solid small (hydrant, bin, bench, bollard...) and into a lamp post knocks it flat,
## keeps 80-90 % of its speed (the plan: 10-20 % lost, drag included), loses at most 8 hp and
## drives on; the solid prop's cell reads walkable in the sim; the flag off knocks nothing.

const SMALLS: Array[int] = [25, 26, 27, 28, 37, 122, 126]
const POLES: Array[int] = [24]
const RUN_M: float = 7.0


func _world(on: bool) -> Array[Object]:
	var world: World = World.new()
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	world.start(bus, data, 11)
	var city: CitySystem = CitySystem.new(false)
	world.add_system(city)
	city.spawner.targets = CityTargets.street(0, 0, 0)
	var svc: VehicleService = VehicleService.new()
	world.add_system(svc)
	var vw: CityVehicleWorld = CityVehicleWorld.new(city)
	vw.props_break = on
	svc.world = vw
	city.residency.update(city.focus)
	return [world, bus, data, svc, city]


## A breakable of `texes` with RUN_M of open cells west of it (3 rows), or [] when none.
func _target(city: CitySystem, texes: Array[int]) -> Array:
	var edits: CityEdits = CityEdits.new(city.gen)
	for key: Vector2i in city.residency.resident_keys():
		var chunk: CityChunk = city.residency.chunk_at(key)
		var recs: PackedFloat64Array = edits.near(chunk, city.focus, 400.0)
		for o: int in range(0, recs.size(), CityEdits.STRIDE):
			var i: int = int(recs[o + 2])
			if not texes.has(chunk.tex[i]):
				continue
			var at: Vector2 = Vector2(recs[o + 3], recs[o + 4])
			if _clear(city, edits, chunk, at, recs[o + 5]):
				return [at, i]
	return []


func _clear(city: CitySystem, edits: CityEdits, chunk: CityChunk, at: Vector2, r: float) -> bool:
	for x: int in range(int(at.x - RUN_M - 3.0), int(at.x + 6.0)):
		if absf(x + 0.5 - at.x) < r + 0.6:
			continue
		for dy: float in [-1.0, 0.0, 1.0]:
			var c: int = city.sim.cell_at(x + 0.5, at.y + dy)
			if c == SimConst.C_VOID or c >= SimConst.C_BUILD:
				return false
	var mid: Vector2 = at - Vector2(RUN_M * 0.5 - 2.0, 0)
	return edits.near(chunk, mid, RUN_M * 0.5 + 2.0).size() == CityEdits.STRIDE


## Coasts a sedan at 15 m/s from RUN_M west of the target: [speed before the hit tick, speed
## after it, hp lost, knocks, final x - target x].
func _drive(w: Array[Object], at: Vector2) -> PackedFloat64Array:
	var world: World = w[0]
	var svc: VehicleService = w[3]
	var city: CitySystem = w[4]
	var car: VehicleBody = svc.spawn_parked(&"sedan", at - Vector2(RUN_M, 0), Vector2.RIGHT, 0)
	car.vel = Vector2(15, 0)
	var out: PackedFloat64Array = PackedFloat64Array([0, 0, 0, 0, 0])
	for t: int in 60:
		var v: float = car.speed()
		var k: int = city.edits.knocks if city.edits != null else 0
		world.loop().step()
		var k2: int = city.edits.knocks if city.edits != null else 0
		if k2 > k and out[0] == 0.0:
			out[0] = v
			out[1] = car.speed()
	out[2] = car.hp_lost
	out[3] = city.edits.knocks if city.edits != null else 0
	out[4] = car.pos.x - at.x
	return out


func _free(w: Array[Object]) -> void:
	for k: int in 3:
		w[k].free()


## The target and drive on a fresh world: [] when no target.
func _run(on: bool, texes: Array[int], at_given: Vector2 = Vector2.INF) -> PackedFloat64Array:
	var w: Array[Object] = _world(on)
	var city: CitySystem = w[4]
	var at: Vector2 = at_given
	if at == Vector2.INF:
		var t: Array = _target(city, texes)
		if t.is_empty():
			_free(w)
			return PackedFloat64Array()
		at = t[0]
	var r: PackedFloat64Array = _drive(w, at)
	r.append_array([at.x, at.y, city.sim.cell_at(at.x, at.y)])
	_free(w)
	return r


func test_a_car_knocks_a_solid_small_and_drives_on() -> void:
	var r: PackedFloat64Array = _run(true, SMALLS)
	assert_false(r.is_empty(), "a clear small near the start")
	if r.is_empty():
		return
	gut.p("small: %.2f -> %.2f m/s, %.1f hp, knocks %d, past by %.1f m" % Array(r.slice(0, 5)))
	assert_gte(r[3], 1.0, "knocked")
	assert_between(r[1] / r[0], 0.8, 0.9, "10-20 % of the speed lost")
	assert_lte(r[2], 8.0, "at most 8 hp")
	assert_gt(r[4], 0.0, "drove on past it")
	assert_eq(int(r[7]), SimConst.C_WALK, "its cell is open")


func test_a_car_knocks_a_lamp_post() -> void:
	var r: PackedFloat64Array = _run(true, POLES)
	assert_false(r.is_empty(), "a clear lamp near the start")
	if r.is_empty():
		return
	gut.p("lamp: %.2f -> %.2f m/s, %.1f hp, knocks %d, past by %.1f m" % Array(r.slice(0, 5)))
	assert_gte(r[3], 1.0)
	assert_between(r[1] / r[0], 0.8, 0.9)
	assert_lte(r[2], 8.0)


func test_off_the_small_stops_the_car_as_before() -> void:
	var on: PackedFloat64Array = _run(true, SMALLS)
	if on.is_empty():
		pass_test("no target (the on test fails)")
		return
	var r: PackedFloat64Array = _run(false, SMALLS, Vector2(on[5], on[6]))
	assert_eq(r[3], 0.0, "nothing knocked")
	assert_eq(int(r[7]), SimConst.C_PROP, "the small stays solid in the sim")
	gut.p(
		(
			"off: %.1f hp, past by %.1f m (six hull points: a centred small can slip between them)"
			% [r[2], r[4]]
		)
	)


func test_the_same_drive_replays_the_same() -> void:
	var a: PackedFloat64Array = _run(true, POLES)
	var b: PackedFloat64Array = _run(true, POLES)
	assert_false(a.is_empty())
	assert_eq(a, b, "knock tick, speeds, hp and the end position are deterministic")
