extends GutTest
## n45 (--swing-back-n45): a car goes round a parked one and meets another that turned into the
## street behind its back, on the GDScript reference (tests/parity holds the native twin to it).

const ROAD_Y: float = 64.0 * 4 + 12.0
const PARKED: Vector2 = Vector2(296.0, ROAD_Y + 2.0)
const FLAG: String = "--swing-back-n45"

var _gen: CityGen


func before_all() -> void:
	_gen = CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES)


func after_each() -> void:
	LaunchArgs.parse([])


func _sim(mode: int) -> CitySimRef:
	var sim: CitySimRef = CitySimRef.new()
	sim.init(7)
	sim.set_radii(80.0, 160.0, 14.0)
	for cy: int in range(1, 4):
		for cx: int in range(1, 5):
			var c: CityChunk = _gen.gen_chunk(cx, cy)
			sim.stamp_chunk(cx, cy, c.tiles, c.cells)
	for tx: int in range(17, 79):  # one long block: nobody turns off
		sim._s.tiles[floori(ROAD_Y / 8.0) * SimConst.TW + tx] = SimConst.T_ROAD_H
	sim.set_traffic(1)
	sim.set_swing_back(mode)
	return sim


func _car(sim: CitySimRef, x: float, way: float, speed: float) -> int:
	var y: float = ROAD_Y + 2.0 * way
	var spec: Array = [SimConst.K_CAR, x, y, way, 0.0, 0, 0, speed, y, 0 if way > 0.0 else 2]
	return sim.spawn(PackedFloat64Array(spec))


## The second car appears `far` metres before the first as that one pulls out: [the tick the first
## is 30 m past the parked car, the tick the second is past it (-1 = never), the least air (m)].
func _meet(mode: int, far: float) -> PackedFloat64Array:
	var sim: CitySimRef = _sim(mode)
	sim.set_obstacles(
		PackedFloat64Array([PARKED.x - 1.5, PARKED.y, PARKED.x, PARKED.y, PARKED.x + 1.5, PARKED.y])
	)
	var a: int = _car(sim, PARKED.x - 9.0, 1.0, 12.0)
	var b: int = -1
	var out: PackedFloat64Array = PackedFloat64Array([-1.0, -1.0, INF])
	for tick: int in 900:
		sim.step(SimClock.TICK_DT, PARKED.x, PARKED.y, PARKED.x, PARKED.y)
		if b < 0 and tick > 10 and (sim._s.flags[a] & SimConst.F_PASSING) != 0:
			b = _car(sim, sim._s.px[a] + far, -1.0, 12.0)
		if b < 0:
			continue
		var s: PackedFloat64Array = sim.snapshot()
		var n: int = SimConst.SNAP_STRIDE
		out[2] = minf(out[2], PassClose.air(PassClose.row(s, 0), PassClose.row(s, n)))
		out[0] = tick if out[0] < 0.0 and sim._s.px[a] > PARKED.x + 30.0 else out[0]
		out[1] = tick if out[1] < 0.0 and sim._s.px[b] < PARKED.x - 6.0 else out[1]
		if out[0] >= 0.0 and out[1] >= 0.0:
			break
	return out


func test_the_flag_is_off_and_goes_into_the_sim() -> void:
	LaunchArgs.parse([])
	assert_false(LaunchArgs.on(FLAG))
	LaunchArgs.parse([FLAG + "=on"])
	assert_true(LaunchArgs.on(FLAG))
	var sim: CitySimRef = _sim(1)
	assert_true(sim._s.swing_back)
	sim.init(7)
	assert_false(sim._s.swing_back, "init is the traffic before")


func test_before_both_stand_nose_to_nose() -> void:
	var off: PackedFloat64Array = _meet(0, 40.0)
	assert_eq(off[0], -1.0, "the first never gets home")
	assert_eq(off[1], -1.0, "nor does the one it meets")


func test_the_one_that_is_out_gets_back_and_the_other_drives_on() -> void:
	var on: PackedFloat64Array = _meet(1, 40.0)
	assert_gt(on[0], 0.0)
	assert_gt(on[1], on[0] - 240.0)
	assert_gt(on[2], 0.4, "with air between them")


func test_one_that_has_hardly_begun_lets_the_other_by() -> void:
	var on: PackedFloat64Array = _meet(1, 20.0)
	assert_gt(on[1], 0.0, "the one that has the lane drives through")
	assert_true(on[0] < 0.0 or on[0] > on[1], "and first")
	assert_gt(on[2], 0.4, "with air between them")


## A car that passes nobody drives as before, turns and junctions too.
func test_a_street_without_a_parked_car_is_the_same() -> void:
	var shots: Array[PackedFloat64Array] = []
	for mode: int in 2:
		var sim: CitySimRef = _sim(mode)
		for k: int in 4:
			assert_gte(_car(sim, PARKED.x - 60.0 + 30.0 * k, 1.0 if k % 2 == 0 else -1.0, 12.0), 0)
		for tick: int in 400:
			sim.step(SimClock.TICK_DT, PARKED.x, PARKED.y, PARKED.x, PARKED.y)
		shots.append(sim.snapshot())
	assert_eq(shots[1], shots[0])
