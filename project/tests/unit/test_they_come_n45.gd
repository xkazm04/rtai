extends GutTest
## n45 (--they-come-n45): who is wanted on foot is come for (VehiclePursuitFoot). A hunting car far
## off drives on by the road, round a corner too, stops short of him and lets its crew out; it goes
## where he was last seen, not where he hides; one with no way lets them out where it stands; a
## street police car that passes and sees him joins, a parked one does not.

const OLD: PackedStringArray = ["--cars-n39=on", "--cars-n40=on"]


## A street along y = 0..8 that another crosses at x = 160..168; beside them houses, but for a walk
## of 2 m along each. Street cars are `street` (VehicleWorld.cars_near's records).
class Town:
	extends VehicleWorld
	var him: Vector2 = Vector2.ZERO
	var crews: Array[Vector2] = []
	var street: PackedFloat64Array = PackedFloat64Array()
	var taken: Array[int] = []

	func open_city() -> bool:
		return true

	func player_pos() -> Vector2:
		return him

	func _road(x: float, y: float, more: float) -> bool:
		var along: bool = y >= -more and y < 8.0 + more
		return along or (x >= 160.0 - more and x < 168.0 + more)

	func surface(x: float, y: float) -> int:
		return SimConst.C_LANE if _road(x, y, 0.0) else SimConst.C_WALK

	func solid(x: float, y: float) -> bool:
		return not _road(x, y, 2.0)

	func cars_near(at: Vector2, radius: float) -> PackedFloat64Array:
		var here: bool = street.size() > 0
		here = here and Vector2(street[2], street[3]).distance_to(at) <= radius
		return street if here else PackedFloat64Array()

	func take_car(slot: int) -> void:
		taken.append(slot)
		street.clear()

	func crew_out(at: Vector2, _head: Vector2, _toward: Vector2, _squad: bool) -> int:
		crews.append(at)
		return 2


var _svc: VehicleService
var _town: Town
var _pu: VehiclePursuit


func after_each() -> void:
	_svc = null
	_town = null
	_pu = null
	LaunchArgs.parse()


## Rivet on foot at `him`, wanted at `level`.
func _start(flags: PackedStringArray, him: Vector2, level: int = 2) -> void:
	LaunchArgs.parse(OLD + flags)
	_svc = VehicleService.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_svc.setup(World.build_context(bus, data, 1))
	_town = Town.new()
	_town.him = him
	_svc.world = _town
	bus.wanted_changed.emit(level)
	_pu = _svc.night.pursuit


func _cop(at: Vector2, head: Vector2) -> VehicleBody:
	var cop: VehicleBody = _svc.spawn_parked(VehiclePursuit.KIND, at, head, VehiclePursuit.ART)
	_pu.cars.append(cop.id)
	_pu.cursor[cop.id] = _pu.trail_end()
	return cop


func _play(ticks: int) -> void:
	for t: int in ticks:
		_svc.step(t, TickInput.new())


func test_it_is_off_unless_the_switch_or_the_night_names_it() -> void:
	_start([], Vector2.ZERO)
	assert_null(_pu.on_foot)
	_start(["--n45=on"], Vector2.ZERO)
	assert_not_null(_pu.on_foot)
	_start(["--n45=on", "--they-come-n45=off"], Vector2.ZERO)
	assert_null(_pu.on_foot)


func test_a_car_far_off_stood_there_and_now_comes() -> void:
	_start(["--they-come-n45=off"], Vector2(100, 9))
	var before: VehicleBody = _cop(Vector2(30, 6), Vector2.RIGHT)
	_play(600)
	assert_almost_eq(before.pos.x, 30.0, 0.1)
	assert_eq(_town.crews.size(), 0)
	_start(["--they-come-n45=on"], Vector2(100, 9))
	var cop: VehicleBody = _cop(Vector2(30, 6), Vector2.RIGHT)
	_play(600)
	assert_eq(_town.crews.size(), 1, "its crew is out")
	assert_between(cop.pos.distance_to(_town.him), 5.0, 17.0, "it stopped short of him")
	assert_lt(cop.speed(), 0.1)


func test_a_crew_about_to_get_out_does_not_wait_again() -> void:
	_start(["--they-come-n45=on"], Vector2(100, 6))
	var cop: VehicleBody = _cop(Vector2(90, 6), Vector2.RIGHT)
	_pu.crew._stood[cop.id] = 45  # it stood by his car so long when he got out
	_play(20)
	assert_eq(_town.crews.size(), 1)


func test_it_comes_round_the_corner_by_the_road() -> void:
	_start(["--they-come-n45=on"], Vector2(169, 60))
	var cop: VehicleBody = _cop(Vector2(120, 6), Vector2.RIGHT)
	var off_road: int = 0
	for t: int in 900:
		_play(1)
		off_road += 1 if _town.solid(cop.pos.x, cop.pos.y) else 0
	assert_eq(off_road, 0)
	assert_eq(_town.crews.size(), 1)
	assert_lt(cop.pos.distance_to(_town.him), 18.0)


func test_two_that_come_in_a_line_stop_in_a_line() -> void:
	_start(["--they-come-n45=on"], Vector2(120, 9))
	var a: VehicleBody = _cop(Vector2(43, 6), Vector2.RIGHT)
	var b: VehicleBody = _cop(Vector2(30, 6), Vector2.RIGHT)
	var least: float = INF
	for t: int in 600:
		_play(1)
		least = minf(least, a.pos.distance_to(b.pos))
	assert_gt(least, 5.0, "never in each other")
	assert_eq(_town.crews.size(), 2, "both crews are out")


func test_it_goes_where_he_was_seen_last() -> void:
	_start(["--they-come-n45=on"], Vector2(100, 9))
	var cop: VehicleBody = _cop(Vector2(30, 6), Vector2.RIGHT)
	_play(1)
	_pu.stall_until[cop.id] = 0
	_town.him = Vector2(110, 60)  # behind the houses, before anybody saw him
	_pu.on_foot.known = Vector2(100, 9)
	_play(600)
	assert_lt(cop.pos.distance_to(Vector2(100, 9)), 17.0)
	assert_eq(_town.crews.size(), 1, "they get out and look there")


func test_with_no_way_they_get_out_where_they_stand() -> void:
	_start(["--they-come-n45=on"], Vector2(90, 60))  # houses all round him
	var cop: VehicleBody = _cop(Vector2(60, 6), Vector2.RIGHT)
	_play(120)
	assert_almost_eq(cop.pos.x, 60.0, 0.5)
	assert_eq(_town.crews.size(), 1)


func test_a_police_car_that_passes_him_stops() -> void:
	_start(["--they-come-n45=on"], Vector2(100, 9), 1)
	_town.street = PackedFloat64Array([7, 1, 90, 6, 1, 0, 12.0, VehiclePursuit.ART])
	_play(300)
	assert_eq(_town.taken, [7] as Array[int], "one car, taken once")
	assert_eq(_pu.on_foot.joined, 1)
	assert_eq(_town.crews.size(), 1)


func test_one_that_stands_already_is_left_alone() -> void:
	_start(["--they-come-n45=on"], Vector2(100, 9))
	_town.street = PackedFloat64Array([7, 1, 90, 6, 1, 0, 0.0, VehiclePursuit.ART])
	_play(120)
	assert_eq(_town.taken.size(), 0)


func test_nobody_joins_once_a_crew_is_with_him() -> void:
	_start(["--they-come-n45=on"], Vector2(100, 9))
	var cop: VehicleBody = _cop(Vector2(88, 6), Vector2.RIGHT)
	_play(90)
	assert_true(_pu.crew.parked.has(cop.id))
	_town.street = PackedFloat64Array([7, 1, 90, 6, 1, 0, 12.0, VehiclePursuit.ART])
	_play(12)
	assert_eq(_town.taken.size(), 0)


func test_nobody_joins_a_full_pack() -> void:
	_start(["--they-come-n45=on"], Vector2(100, 9))
	@warning_ignore_start("return_value_discarded")
	_cop(Vector2(30, 6), Vector2.RIGHT)
	_cop(Vector2(20, 6), Vector2.RIGHT)
	@warning_ignore_restore("return_value_discarded")
	_town.street = PackedFloat64Array([7, 1, 90, 6, 1, 0, 12.0, VehiclePursuit.ART])
	_play(12)
	assert_eq(_town.taken.size(), 0)
