extends GutTest
## VehicleArrival (w07 VC-17 bar): seeds 1-5 (start points and headings from the seed, no RNG):
## every arrival stops within 1 m and 15 degrees of its mark, reports `arrived` once, holds there,
## and the same seed replays the same final pose.

const MAX_TICKS: int = 60 * 40
const MARK: Vector2 = Vector2(400, 300)
const HEAD: Vector2 = Vector2(0, 1)  # the car stops facing south, broadside to an east-west fight

var _arrived: int = 0


func _start(seed_no: int) -> VehicleArrival:
	var start: Vector2 = Vector2(150.0 + 25.0 * seed_no, 120.0 + 18.0 * (seed_no % 3))
	var head: Vector2 = Vector2(1, 0) if seed_no % 2 == 1 else Vector2(0.8, 0.6)
	var car: VehicleBody = VehicleBody.new(
		seed_no, VehicleProfile.load_all()[&"sedan"], start, head
	)
	var path: PackedVector2Array = PackedVector2Array([Vector2(380 + 5 * seed_no, 160)])
	var a: VehicleArrival = VehicleArrival.new(car, path, MARK, HEAD)
	@warning_ignore("return_value_discarded")
	a.arrived.connect(func(_id: int) -> void: _arrived += 1)
	return a


func _drive(a: VehicleArrival, extra: int) -> int:
	var t: int = 0
	while not a.done and t < MAX_TICKS:
		a.step(SimClock.TICK_DT)
		t += 1
	for k: int in extra:
		a.step(SimClock.TICK_DT)
	return t


func test_seeds_1_to_5_stop_on_their_mark() -> void:
	for s: int in range(1, 6):
		_arrived = 0
		var a: VehicleArrival = _start(s)
		var t: int = _drive(a, 120)
		assert_true(a.done, "seed %d arrived (tick %d)" % [s, t])
		var miss: Vector2 = a.miss()
		gut.p("arrival seed %d: tick %d, %.3f m, %.2f deg" % [s, t, miss.x, miss.y])
		assert_lte(miss.x, 1.0, "seed %d within 1 m (%.2f)" % [s, miss.x])
		assert_lte(miss.y, 15.0, "seed %d within 15 degrees (%.1f)" % [s, miss.y])
		assert_eq(_arrived, 1, "seed %d reports once" % s)
		assert_lt(a.car.speed(), 0.05, "seed %d holds still" % s)


func test_the_same_seed_replays_the_same_pose() -> void:
	var a: VehicleArrival = _start(3)
	var b: VehicleArrival = _start(3)
	assert_eq(_drive(a, 10), _drive(b, 10))
	assert_eq(a.car.pos, b.car.pos)
	assert_eq(a.car.head, b.car.head)
