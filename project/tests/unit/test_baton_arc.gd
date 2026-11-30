extends GutTest
## n34 reach: BatonArc, the baton's arc from his front to the swipe crescent's lead.


func test_applies_only_to_the_baton() -> void:
	assert_true(BatonArc.applies(&"electro_baton"))
	assert_false(BatonArc.applies(&"katana"))
	assert_false(BatonArc.applies(&""))


func test_the_arc_is_off_when_the_flag_is_off() -> void:
	BatonArc.enabled = false
	var off: bool = BatonArc.applies(&"electro_baton")
	BatonArc.enabled = true
	assert_false(off)


func test_bolt_runs_from_start_to_end_along_the_angle() -> void:
	var root: Vector2 = Vector2(10.0, 20.0)
	var pts: PackedVector2Array = BatonArc.bolt(root, 0.0, 20.0, 100.0, 0)
	assert_eq(pts.size(), BatonArc.SEGMENTS + 1)
	assert_eq(pts[0], Vector2(30.0, 20.0))
	assert_eq(pts[pts.size() - 1], Vector2(110.0, 20.0))


func test_bolt_ends_sit_on_the_line_and_inner_points_are_thrown_sideways() -> void:
	var pts: PackedVector2Array = BatonArc.bolt(Vector2.ZERO, 0.0, 0.0, 80.0, 1)
	var off: float = 0.0
	for i: int in range(1, BatonArc.SEGMENTS):
		off = maxf(off, absf(pts[i].y))
		assert_lte(absf(pts[i].y), BatonArc.JITTER_PX + 0.001)
	assert_gt(off, 0.0)
	assert_eq(pts[0].y, 0.0)
	assert_eq(pts[BatonArc.SEGMENTS].y, 0.0)


func test_bolt_points_run_monotonically_out() -> void:
	var pts: PackedVector2Array = BatonArc.bolt(Vector2.ZERO, 0.0, 10.0, 90.0, 3)
	for i: int in range(1, pts.size()):
		assert_gt(pts[i].x, pts[i - 1].x)


func test_the_zigzag_is_a_fixed_function_of_index_and_phase() -> void:
	for phase: int in 6:
		for i: int in BatonArc.SEGMENTS + 1:
			assert_eq(BatonArc.offset_of(i, phase), BatonArc.offset_of(i, phase))
	assert_ne(BatonArc.offset_of(3, 0), BatonArc.offset_of(3, 1))


func test_the_arc_follows_the_angle_and_the_negative_phase() -> void:
	var pts: PackedVector2Array = BatonArc.bolt(Vector2.ZERO, PI * 0.5, 0.0, 50.0, -4)
	assert_almost_eq(pts[BatonArc.SEGMENTS].y, 50.0, 0.001)
	assert_almost_eq(pts[BatonArc.SEGMENTS].x, 0.0, 0.001)


func test_end_meets_the_crescent_inside_its_outer_edge() -> void:
	assert_almost_eq(BatonArc.end_px(100.0, 20.0), 90.0, 0.001)


func test_start_is_from_m_but_never_past_half_the_end() -> void:
	assert_almost_eq(BatonArc.start_px(100.0, 20.0), BatonArc.FROM_M * SimConst.PX_PER_M, 0.001)
	assert_almost_eq(BatonArc.start_px(20.0, 4.0), 9.0, 0.001)


func test_the_throw_is_sideways_of_the_angle() -> void:
	var pts: PackedVector2Array = BatonArc.bolt(Vector2.ZERO, PI * 0.5, 0.0, 80.0, 1)
	var thrown: bool = false
	for i: int in range(1, BatonArc.SEGMENTS):
		assert_almost_eq(pts[i].y, 10.0 * i, 0.001)  # along the angle: straight steps
		thrown = thrown or absf(pts[i].x) > 0.1
	assert_true(thrown)


func test_points_run_from_start_to_end_for_a_swing_radius() -> void:
	var root: Vector2 = Vector2(5.0, 5.0)
	var pts: PackedVector2Array = BatonArc.points(root, 0.0, 100.0, 0)
	var thick: float = 100.0 * RivetSwipeTip.THIN
	assert_almost_eq(pts[0].x - root.x, BatonArc.start_px(100.0, thick), 0.001)
	assert_almost_eq(pts[BatonArc.SEGMENTS].x - root.x, BatonArc.end_px(100.0, thick), 0.001)
	assert_lt(BatonArc.end_px(100.0, thick), 100.0)


func test_the_throw_values_at_known_points() -> void:
	assert_almost_eq(BatonArc.offset_of(3, 0), -1.6, 0.0001)
	assert_almost_eq(BatonArc.offset_of(2, 1), 0.0, 0.0001)
	assert_almost_eq(BatonArc.offset_of(4, 2), 3.2, 0.0001)
	assert_almost_eq(BatonArc.offset_of(1, 1), -3.2, 0.0001)
	assert_eq(BatonArc.offset_of(0, 3), 0.0)
	assert_eq(BatonArc.offset_of(BatonArc.SEGMENTS, 3), 0.0)


func test_a_throw_is_clockwise_of_the_angle() -> void:
	var pts: PackedVector2Array = BatonArc.bolt(Vector2.ZERO, 0.0, 0.0, 80.0, 0)
	for i: int in range(1, BatonArc.SEGMENTS):
		assert_almost_eq(pts[i].y, BatonArc.offset_of(i, 0), 0.0001)
		assert_almost_eq(pts[i].x, 10.0 * i, 0.0001)
