extends GutTest
## The scene doctor's rules on made-up pictures: each fault is found once, and the pictures next
## to it that nobody would mind are not.

const SEDAN: int = 0

var _findings: DoctorFindings
var _solid: DoctorSolidRules
var _motion: DoctorMotionRules


func before_each() -> void:
	_findings = DoctorFindings.new()
	_solid = DoctorSolidRules.new(_findings)
	_motion = DoctorMotionRules.new(_findings)


func _picture(tick: int, cars: Array[DoctorThing], people: Array[DoctorThing]) -> DoctorSample:
	var s: DoctorSample = DoctorSample.new()
	s.tick = tick
	s.cars = cars
	s.people = people
	s.seen = Rect2(-20.0, -11.0, 40.0, 22.0)
	return s


func _car(id: String, at: Vector2, head: Vector2 = Vector2.RIGHT) -> DoctorThing:
	return DoctorThing.car(id, SEDAN, at, head)


func _man(id: String, at: Vector2, pose: int = 1) -> DoctorThing:
	var t: DoctorThing = DoctorThing.person(id, "passer-by", at)
	t.pose = pose
	return t


## The rules that fired over `ticks` ticks of the picture `at(tick)`, in the order they came.
func _watch(ticks: int, at: Callable) -> Array[StringName]:
	for tick: int in range(0, ticks, 2):
		var s: DoctorSample = at.call(tick)
		_solid.check(s)
		_motion.check(s)
	var rules: Array[StringName] = []
	for f: DoctorFinding in _findings.all:
		rules.append(f.rule)
	return rules


func test_a_car_in_a_car_is_one_finding_however_long_it_stands() -> void:
	var at: Callable = func(tick: int) -> DoctorSample:
		return _picture(tick, [_car("a", Vector2.ZERO), _car("b", Vector2(3.0, 0.0))], [])
	assert_eq(_watch(200, at), [&"car_in_car"] as Array[StringName])
	assert_gt(_findings.all[0].times, 50)


func test_cars_bumper_to_bumper_and_side_by_side_are_no_finding() -> void:
	var at: Callable = func(tick: int) -> DoctorSample:
		var cars: Array[DoctorThing] = [
			_car("a", Vector2.ZERO), _car("b", Vector2(4.8, 0.0)), _car("c", Vector2(0.0, 2.4))
		]
		return _picture(tick, cars, [])
	assert_eq(_watch(200, at), [] as Array[StringName])


func test_two_cars_that_touch_for_a_moment_are_no_finding() -> void:
	var at: Callable = func(tick: int) -> DoctorSample:
		var x: float = 3.5 if tick in range(100, 112) else 6.0
		return _picture(tick, [_car("a", Vector2.ZERO), _car("b", Vector2(x, 0.0))], [])
	assert_eq(_watch(200, at), [] as Array[StringName])


func test_somebody_inside_a_car_or_a_wall_is_found() -> void:
	var at: Callable = func(tick: int) -> DoctorSample:
		var people: Array[DoctorThing] = [
			_man("in", Vector2(1.0, 0.0)), _man("wall", Vector2(9, 0))
		]
		var s: DoctorSample = _picture(tick, [_car("a", Vector2.ZERO)], people)
		s.wall_depth = func(p: Vector2) -> float: return maxf(p.x - 8.0, 0.0)
		return s
	assert_eq(_watch(60, at), [&"person_in_car", &"person_in_wall"] as Array[StringName])


func test_a_car_over_the_man_in_front_of_it_is_found_and_one_under_him_is_not() -> void:
	for over: bool in [true, false]:
		before_each()
		var at: Callable = func(tick: int) -> DoctorSample:
			var car: DoctorThing = _car("a", Vector2.ZERO)
			car.over_people = over
			return _picture(tick, [car], [_man("m", Vector2(0.5, 1.6))])
		var want: Array[StringName] = []
		if over:
			want.append(&"painted_over")
		assert_eq(_watch(60, at), want)


func test_a_slide_on_one_drawing_is_found_and_a_walk_is_not() -> void:
	for walks: bool in [false, true]:
		before_each()
		var at: Callable = func(tick: int) -> DoctorSample:
			@warning_ignore("integer_division")
			var pose: int = 1 + (tick / 14 if walks else 0)
			return _picture(tick, [], [_man("m", Vector2(tick * 0.025, 0.0), pose)])
		var want: Array[StringName] = []
		if not walks:
			want.append(&"glides")
		assert_eq(_watch(160, at), want)


func test_a_man_who_appears_in_the_picture_is_found_and_one_who_walks_in_is_not() -> void:
	var at: Callable = func(tick: int) -> DoctorSample:
		var people: Array[DoctorThing] = [_man("far", Vector2(-30.0 + tick * 0.05, 0.0), tick)]
		if tick >= 100:
			people.append(_man("new", Vector2(5.0, 5.0)))
		return _picture(tick, [], people)
	assert_eq(_watch(400, at), [&"pops"] as Array[StringName])
	assert_eq(_findings.all[0].key, "new")


func test_a_body_that_changes_hands_does_not_pop() -> void:
	var at: Callable = func(tick: int) -> DoctorSample:
		var id: String = "crowd 4" if tick < 100 else "foe 9"
		return _picture(tick, [], [_man(id, Vector2(5.0, 5.0))])
	assert_eq(_watch(200, at), [] as Array[StringName])


func test_two_men_side_by_side_who_change_hands_do_not_pop() -> void:
	var spots: Array[Vector2] = [Vector2(5.0, 5.0), Vector2(6.4, 5.0), Vector2(7.8, 5.0)]
	var at: Callable = func(tick: int) -> DoctorSample:
		var men: Array[DoctorThing] = []
		for i: int in 3:  # the fight takes them in the other order
			var k: int = i if tick < 100 else [1, 0, 2][i]
			men.append(_man("crowd %d" % k if tick < 100 else "foe %d" % k, spots[k]))
		return _picture(tick, [], men)
	assert_eq(_watch(200, at), [] as Array[StringName])


func test_a_number_given_to_the_next_man_out_of_a_car_is_no_jump() -> void:
	var at: Callable = func(tick: int) -> DoctorSample:
		var one: DoctorThing = _man(
			"crowd 9", Vector2(-9.0, 5.0) if tick < 100 else Vector2(8.0, 0.0)
		)
		one.fades = tick >= 100 and tick < 130
		var men: Array[DoctorThing] = [one]
		if tick >= 100:
			men.append(_man("foe 3", Vector2(-9.0, 5.0)))
		return _picture(tick, [], men)
	assert_eq(_watch(200, at), [] as Array[StringName])


func test_a_fault_first_seen_at_the_edge_gets_a_better_still_later() -> void:
	var seen: Rect2 = Rect2(-20.0, -11.0, 40.0, 22.0)
	for x: float in [19.0, 18.8, 12.0, 2.0]:
		var who: Array[DoctorThing] = [_man("m", Vector2(x, 0.0))]
		@warning_ignore("return_value_discarded")
		_findings.report(&"glides", who, "slides", 50.0, int(100.0 - x))
		_findings.retake(seen, int(100.0 - x))
		var wants: bool = x == 19.0 or x == 12.0
		assert_eq(_findings.fresh.size(), int(wants), "at %.1f" % x)
		_findings.fresh.clear()
