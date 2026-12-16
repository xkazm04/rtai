extends GutTest
## The empty curb persists on the original throw clock.


func test_the_two_curbs_mirror_the_caps_roll_and_it_comes_to_rest() -> void:
	for age: int in [0, 12, 24, 50, 80]:
		var north: Vector2 = DentBayView.roll(age, -PI / 2.0)
		var south: Vector2 = DentBayView.roll(age, PI / 2.0)
		assert_eq(north, Vector2(south.x, -south.y))
	assert_gt(DentBayView.bounce(11), 0.5)
	assert_eq(DentBayView.bounce(60), 0.0)
	assert_eq(DentBayView.roll(100, 1.0), DentBayView.roll(DentBayView.STOP, 1.0))


func test_tyre_arcs_follow_the_actual_car_turn_from_either_end() -> void:
	var start: Vector2 = Vector2(-1.35, 0.69)
	for travel: Vector2 in [Vector2(7, -4), Vector2(-6, -6), Vector2(0, 7)]:
		var dir: Vector2 = travel.normalized()
		var end: Vector2 = DentCarFling.heading(Vector2.RIGHT, dir, 1.0)
		for k: float in [0.0, 0.09, 0.16, 0.29, 0.33]:
			var axis: Vector2 = DentCarFling.heading(Vector2.RIGHT, dir, k)
			var body: Vector2 = travel * k * k
			var tyre: Vector2 = DentBayView.tyre_at(start, travel, end.angle(), k)
			assert_true(tyre.is_equal_approx(start.rotated(axis.angle()) + body))


func test_the_cap_has_three_falling_arcs_of_decreasing_height() -> void:
	var last_peak: float = INF
	for arc: Vector2i in [Vector2i(0, 22), Vector2i(22, 36), Vector2i(36, DentBayView.BOUNCE)]:
		assert_eq(DentBayView.bounce(arc.x), 0.0)
		assert_eq(DentBayView.bounce(arc.y), 0.0)
		var peak: float = DentBayView.bounce((arc.x + arc.y) >> 1)
		assert_lt(peak, last_peak)
		last_peak = peak
		for k: int in range(arc.x + 1, arc.y):
			var down: float = DentBayView.bounce(k - 1) + DentBayView.bounce(k + 1)
			assert_almost_eq(down - 2.0 * DentBayView.bounce(k), -0.0134, 0.00001)


func test_the_settled_print_reuses_its_four_paths_until_a_second_release() -> void:
	var bay: DentBayView = DentBayView.new()
	add_child_autofree(bay)
	var fling: DentCarFling = DentCarFling.new()
	fling.from = Vector2(1, 1)
	fling.head0 = Vector2.RIGHT
	fling.to = Vector2(11, -3)
	fling.start_tick = 100
	bay.follow(fling, 115, false)
	var print_a: DentTyrePrint = bay._tracks(1.0)
	assert_eq(print_a.paths.size(), 4)
	assert_eq(print_a.grooves.size() * 2, print_a.vertices.size())
	assert_eq(print_a.texture_uv.size(), print_a.vertices.size())
	assert_eq(print_a.indices.size(), print_a.grooves.size() * 3)
	assert_gt(print_a.vertices.size(), 16)
	var low: int = print_a.vertices.size()
	var high: int = -1
	for index: int in print_a.indices:
		low = mini(low, index)
		high = maxi(high, index)
	assert_eq(low, 0)
	assert_eq(high, print_a.vertices.size() - 1)
	assert_same(print_a, bay._tracks(1.0))
	assert_ne(print_a.vertices, bay._tracks(0.5).vertices)
	assert_same(print_a, bay._tracks(1.0))
	fling.to = Vector2(-4, 6)
	bay.follow(fling, 140, false)
	assert_ne(print_a.vertices, bay._tracks(1.0).vertices)
	fling.start_tick = 240
	fling.to = Vector2(1, -8)
	bay.follow(fling, 315, false)
	assert_ne(print_a.vertices, bay._tracks(1.0).vertices)
