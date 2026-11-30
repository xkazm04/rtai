extends GutTest
## n32 ghost 10: the relock's redirect mark, the corner brackets and the line's post-cut swing.


func test_redirect_lasts_until_cut_plus_hold() -> void:
	assert_eq(KerfRedirectMark.HOLD_TICKS, 18)
	assert_true(KerfRedirectMark.live(-5), "drawn from the break, before the cut")
	assert_true(KerfRedirectMark.live(0), "the cut tick")
	var old_end: int = KerfLockJump.TRAVEL_TICKS + KerfLockJump.FLASH_TICKS
	assert_true(KerfRedirectMark.live(old_end + 1), "outlives call 02's window")
	assert_true(KerfRedirectMark.live(KerfRedirectMark.HOLD_TICKS - 1))
	assert_false(KerfRedirectMark.live(KerfRedirectMark.HOLD_TICKS), "gone at cut + HOLD_TICKS")


func test_redirect_fades_out_over_the_last_ticks() -> void:
	var hold: int = KerfRedirectMark.HOLD_TICKS
	assert_eq(KerfRedirectMark.fade(-3), 1.0, "full before the cut")
	assert_eq(
		KerfRedirectMark.fade(hold - KerfRedirectMark.FADE_TICKS), 1.0, "full through the hold"
	)
	var prev: float = 1.0
	for s: int in range(hold - KerfRedirectMark.FADE_TICKS + 1, hold + 1):
		var a: float = KerfRedirectMark.fade(s)
		assert_lt(a, prev, "tick %d fades" % s)
		prev = a
	assert_eq(KerfRedirectMark.fade(hold), 0.0)


func test_widths_are_at_least_3_px_at_32_ppm_and_scale() -> void:
	for metres: float in [KerfRedirectMark.STREAK_M, KerfRedirectMark.BRACKET_M]:
		assert_gte(KerfRedirectMark.px(metres, 32.0), 3.0)
		assert_almost_eq(
			KerfRedirectMark.px(metres, 64.0), 2.0 * KerfRedirectMark.px(metres, 32.0), 0.0001
		)
	assert_gt(KerfRedirectMark.STREAK_INK_M, KerfRedirectMark.STREAK_M, "dark outline")
	assert_gt(KerfRedirectMark.BRACKET_INK_M, KerfRedirectMark.BRACKET_M, "dark outline")


func test_streak_is_souls_teal_not_red() -> void:
	assert_eq(KerfRedirectMark.STREAK_COLOR, KerfView.TEAL)
	var c: Color = KerfRedirectMark.STREAK_COLOR
	assert_gt(c.g, c.r, "no red, no vermilion")
	assert_gt(c.b, c.r)


func test_chevron_points_back_from_the_tip() -> void:
	var tip: Vector2 = Vector2(100.0, 0.0)
	var legs: PackedVector2Array = KerfRedirectMark.chevron(tip, Vector2.RIGHT, 10.0)
	assert_eq(legs.size(), 3)
	assert_eq(legs[1], tip)
	assert_lt(legs[0].x, tip.x)
	assert_lt(legs[2].x, tip.x)
	assert_almost_eq(legs[0].y, -legs[2].y, 0.0001, "symmetric about the streak")


func test_far_pair_streak_starts_off_the_lost_body() -> void:
	var from: Vector2 = Vector2(1.0, 1.0)
	var to: Vector2 = Vector2(3.0, 1.0)
	var a: Vector2 = KerfRedirectMark.streak_start(from, to)
	assert_almost_eq(a.x, 1.0 + KerfRedirectMark.START_M, 0.0001)
	assert_almost_eq(a.y, 1.0, 0.0001)


func test_close_pair_streak_is_min_long_behind_the_tip() -> void:
	var from: Vector2 = Vector2(1.0, 1.0)
	var to: Vector2 = Vector2(1.0, 1.3)
	var a: Vector2 = KerfRedirectMark.streak_start(from, to)
	assert_almost_eq(a.x, 1.0, 0.0001, "same direction")
	assert_almost_eq(a.y, 1.3 - KerfRedirectMark.MIN_STREAK_M, 0.0001)
	assert_almost_eq(a.distance_to(to), 0.8, 0.0001)


func test_streak_is_never_shorter_than_min() -> void:
	var from: Vector2 = Vector2(2.0, -1.0)
	for d: float in [0.01, 0.3, 0.8, 0.9, 0.95, 1.0, 2.0, 9.0]:
		var to: Vector2 = from + Vector2.from_angle(0.7) * d
		var a: Vector2 = KerfRedirectMark.streak_start(from, to)
		assert_gte(a.distance_to(to), KerfRedirectMark.MIN_STREAK_M - 0.0001, "d=%s" % d)
		assert_almost_eq(a.direction_to(to).dot(from.direction_to(to)), 1.0, 0.0001)


func test_brackets_are_four_corner_ticks_of_a_square() -> void:
	var c: Vector2 = Vector2(50.0, 40.0)
	var pts: PackedVector2Array = KerfRedirectMark.corners(c, 20.0, 0.3)
	assert_eq(pts.size(), 12, "four L ticks of three points")
	for k: int in 4:
		var corner: Vector2 = pts[k * 3 + 1]
		assert_almost_eq(corner.distance_to(c), 20.0 * sqrt(2.0), 0.001, "corner %d" % k)
		var leg_a: Vector2 = pts[k * 3] - corner
		var leg_b: Vector2 = pts[k * 3 + 2] - corner
		assert_almost_eq(leg_a.dot(leg_b), 0.0, 0.001, "an L: the legs are square")
		assert_almost_eq(leg_a.length(), 20.0 * KerfRedirectMark.LEG_K, 0.001)


func test_line_swings_after_the_cut_instead_of_vanishing() -> void:
	assert_eq(KerfDropBeats.sight_k(10, 10), 0.0, "the wind-up's own beam ends at the cut")
	assert_eq(KerfSightLine.after_cut_k(0), 1.0, "the relock keeps the beam at the cut")
	assert_eq(KerfSightLine.after_cut_k(KerfLockJump.TRAVEL_TICKS), 1.0)
	assert_eq(KerfSightLine.after_cut_k(KerfRedirectMark.HOLD_TICKS), 0.0)
	var from: Vector2 = Vector2(1.0, 0.0)
	var to: Vector2 = Vector2(1.0, 3.0)
	var mid: Vector2 = KerfLockJump.jump_center(from, to, 3)
	assert_almost_eq(mid.x, 1.0, 0.0001)
	assert_true(mid.y > 0.0 and mid.y < 3.0, "the far end travels between")


func test_line_and_marks_draw_above_bodies_and_the_ghost() -> void:
	var body: int = RenderLayers.z(&"actors") + GhostFormView.Z_OVER_RIGS + 1
	assert_gt(KerfSightLine.z_band(), body, "above bodies, Rivet, the ghost and its victim")


func test_streak_draw_guard() -> void:
	var a: Vector2 = Vector2(1.0, 1.0)
	var b: Vector2 = Vector2(3.0, 1.0)
	assert_true(KerfRedirectMark.draws(a, b, 1.0))
	assert_true(KerfRedirectMark.draws(a, b, 0.01), "any positive alpha draws")
	assert_false(KerfRedirectMark.draws(a, b, 0.0), "alpha 0 draws nothing")
	assert_false(KerfRedirectMark.draws(a, b, -0.1), "negative alpha draws nothing")
	assert_false(KerfRedirectMark.draws(a, a, 1.0), "equal points draw nothing")
	assert_true(KerfRedirectMark.draws(a, a + Vector2(0.001, 0.0), 1.0), "1 mm apart is a streak")


func test_frame_stays_base_size_when_rivet_is_clear_of_it() -> void:
	var base: float = 0.45 + KerfView.SIGHT_LOCK_M
	var far: Vector2 = Vector2(base + 0.45 + 0.01, 0.0)
	assert_almost_eq(KerfRedirectMark.frame_half_m(0.45, Vector2.ZERO, far, 0.45), base, 0.0001)


func test_frame_holds_rivet_whole_plus_a_ring_at_claw_range() -> void:
	for gap: float in [0.0, 0.3, 0.8, 1.04, 1.2]:
		var rivet: Vector2 = Vector2.from_angle(0.9) * gap
		var half: float = KerfRedirectMark.frame_half_m(0.45, Vector2.ZERO, rivet, 0.45)
		assert_gte(half, gap + 0.45 + KerfRedirectMark.RING_M - 0.0001, "gap %s" % gap)
		assert_gte(half, 0.45 + KerfView.SIGHT_LOCK_M, "never smaller than the base frame")


func test_frame_ring_off_is_the_before() -> void:
	KerfRedirectMark.ring_on = false
	var half: float = KerfRedirectMark.frame_half_m(0.45, Vector2.ZERO, Vector2(0.5, 0.0), 0.45)
	KerfRedirectMark.ring_on = true
	assert_almost_eq(half, 0.45 + KerfView.SIGHT_LOCK_M, 0.0001)


func test_frame_widens_at_exactly_the_reach_of_the_frame() -> void:
	var base: float = 0.45 + KerfView.SIGHT_LOCK_M
	var rivet: Vector2 = Vector2(base + 0.45, 0.0)
	var half: float = KerfRedirectMark.frame_half_m(0.45, Vector2.ZERO, rivet, 0.45)
	assert_almost_eq(half, base + 0.45 + 0.45 + KerfRedirectMark.RING_M, 0.0001, "touching: wide")
