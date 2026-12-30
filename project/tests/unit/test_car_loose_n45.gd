extends GutTest
## n45 (--car-loose-n45): the driven car meets the kerb's parked cars as a whole box and always
## keeps the way it came (VehicleHull).

const KERB_Y: int = 6
const GAPS: Array[int] = [5, 11, 17, 22, 28]
const STICKS: Array[Vector2] = [
	Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1)
]


## A road (y 0 to 6) with parked cars of 5 x 2 m at its lower kerb and a metre or less between
## them, and a house wall over it.
class Kerb:
	extends VehicleWorld

	func solid(x: float, y: float) -> bool:
		var row: int = floori(y)
		if row < -3:
			return true
		return row >= KERB_Y and row < KERB_Y + 2 and not GAPS.has(posmod(floori(x), 29))


var _svc: VehicleService


func before_each() -> void:
	LaunchArgs.parse(PackedStringArray(["--car-loose-n45=on", "--cars-n39=on"]))
	_svc = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_svc.setup(World.build_context(bus, data, 1))
	_svc.world = Kerb.new()


func after_each() -> void:
	_svc = null
	LaunchArgs.parse()


func _car(at: Vector2, head: Vector2, mps: float) -> VehicleBody:
	_svc.cars.clear()
	var b: VehicleBody = _svc.spawn_parked(&"sedan", at, head)
	b.vel = b.head * mps
	_svc.driving = b
	return b


## `stick`: x the wheel, y the gas.
func _drive(stick: Vector2, ticks: int) -> void:
	var full: Vector2 = Vector2(stick.x, -stick.y) * TickInput.AXIS_MAX
	for i: int in ticks:
		_svc.step(i, TickInput.new(0, roundi(full.x), roundi(full.y)))


func _inside(b: VehicleBody) -> float:
	var hull: VehicleHull = VehicleHull.new()
	hull._read(b.pos, _svc.world)
	return hull._inside(VehicleHull.pose(b))


## The furthest any stick takes him from where he stands.
func _way_out(b: VehicleBody) -> float:
	var at: Vector2 = b.pos
	var head: Vector2 = b.head
	var best: float = 0.0
	for stick: Vector2 in STICKS:
		b.pos = at
		b.head = head
		b.vel = Vector2.ZERO
		b.spin = 0.0
		b.wheel = 0.0
		b.hp_lost = 0.0
		b.state = VehicleBody.State.INTACT
		for i: int in 120:
			_drive(stick, 1)
			best = maxf(best, b.pos.distance_to(at))
	return best


func test_the_nose_does_not_go_into_the_metre_between_two_cars() -> void:
	var b: VehicleBody = _car(Vector2(5.5, 1.0), Vector2.DOWN, 15.5)
	_drive(Vector2(0, 1), 90)
	assert_lt(b.pos.y + VehicleContacts.HALF_L, KERB_Y + 0.1)
	assert_gt(b.hp_lost, 0.0, "it still hurts")
	_drive(Vector2(0, -1), 90)
	assert_lt(b.pos.y, 1.0, "reverse brings him out")


func test_he_slides_along_a_row_he_grazes() -> void:
	var b: VehicleBody = _car(Vector2(2.0, 4.6), Vector2(1.0, 0.12), 14.0)
	_drive(Vector2(0, 1), 60)
	assert_gt(b.pos.x, 14.0)
	assert_eq(_inside(b), 0.0)


func test_no_crash_leaves_him_where_no_stick_helps() -> void:
	var rng: RandomNumberGenerator = RngRegistry.new(45).stream(&"car_loose")
	for n: int in 60:
		var at: Vector2 = Vector2(rng.randf_range(0.0, 29.0), rng.randf_range(0.0, 3.0))
		var b: VehicleBody = _car(at, Vector2.from_angle(rng.randf_range(0.0, PI)), 0.0)
		if _inside(b) > 0.0:
			continue
		b.vel = b.head * rng.randf_range(6.0, 28.0)
		var was: Vector2 = b.pos
		for i: int in 90:
			var v: float = b.speed()
			_drive(STICKS[rng.randi_range(0, 5)], 1)
			if _inside(b) > 0.0 or b.pos.distance_to(was) > v / 60.0 + 0.5:
				fail_test("run %d tick %d: in %.2f, from %s to %s" % [n, i, _inside(b), was, b.pos])
				return
			was = b.pos
		assert_gt(_way_out(b), 3.0, "run %d at %s head %s" % [n, b.pos, b.head])


func test_a_car_that_starts_inside_something_comes_out_by_itself() -> void:
	var b: VehicleBody = _car(Vector2(8.0, 5.6), Vector2.RIGHT, 0.0)
	assert_gt(_inside(b), 0.0)
	assert_gt(_way_out(b), 3.0)


func test_off_nothing_of_it_runs() -> void:
	LaunchArgs.parse()
	assert_false(VehicleHull.on())
