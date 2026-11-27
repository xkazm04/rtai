extends GutTest

const OLD: Vector2 = Vector2(2.0, 0.0)
const NEW: Vector2 = Vector2(5.0, 3.0)


func _jump() -> KerfLockJump:
	var jump: KerfLockJump = KerfLockJump.new()
	jump.begin(10, OLD, 0.4)
	return jump


func test_bracket_travels_from_old_body_to_new_monotonic() -> void:
	var jump: KerfLockJump = _jump()
	jump.step(10, NEW, 0.5, true)
	assert_eq(jump.center, OLD, "tick 0 sits on the lost body")
	var prev: float = 0.0
	for t: int in range(1, KerfLockJump.TRAVEL_TICKS + 1):
		jump.step(10 + t, NEW, 0.5, true)
		var d: float = jump.center.distance_to(OLD)
		assert_gt(d, prev, "tick %d moves on" % t)
		prev = d
	assert_eq(jump.center, NEW, "TRAVEL_TICKS lands on the new body")
	assert_almost_eq(jump.radius, 0.5, 0.0001)


func test_travel_eases_out() -> void:
	var first: float = KerfLockJump.travel_k(1)
	var last: float = (
		KerfLockJump.travel_k(KerfLockJump.TRAVEL_TICKS)
		- KerfLockJump.travel_k(KerfLockJump.TRAVEL_TICKS - 1)
	)
	assert_gt(first, last)


func test_arrival_flash_scales_down_to_one() -> void:
	var jump: KerfLockJump = _jump()
	jump.step(10 + KerfLockJump.TRAVEL_TICKS - 1, NEW, 0.5, true)
	assert_eq(jump.scale, 1.0, "no flash while travelling")
	jump.step(10 + KerfLockJump.TRAVEL_TICKS, NEW, 0.5, true)
	assert_almost_eq(jump.scale, KerfLockJump.FLASH_SCALE, 0.0001)
	var prev: float = jump.scale
	for t: int in range(1, KerfLockJump.FLASH_TICKS):
		jump.step(10 + KerfLockJump.TRAVEL_TICKS + t, NEW, 0.5, true)
		assert_lt(jump.scale, prev)
		prev = jump.scale
	jump.step(10 + KerfLockJump.TRAVEL_TICKS + KerfLockJump.FLASH_TICKS, NEW, 0.5, true)
	assert_eq(jump.scale, 1.0)


func test_no_pick_shrinks_to_nothing() -> void:
	var jump: KerfLockJump = _jump()
	jump.step(10, Vector2.ZERO, 0.0, false)
	assert_eq(jump.scale, 1.0)
	jump.step(10 + KerfLockJump.TRAVEL_TICKS, Vector2.ZERO, 0.0, false)
	assert_eq(jump.scale, 0.0)
	assert_eq(jump.center, OLD)


func test_begin_keeps_the_first_break() -> void:
	var jump: KerfLockJump = _jump()
	jump.begin(14, Vector2(9.0, 9.0), 1.0)
	jump.step(10, NEW, 0.5, true)
	assert_eq(jump.center, OLD)
	jump.clear()
	assert_false(jump.active())


func test_beam_keeps_at_least_0_6_m_at_short_range() -> void:
	for dist: float in [0.8, 1.0, 1.2, 1.5]:
		var s: Vector2 = KerfSightLine.span(dist, 0.4)
		assert_gte(s.y - s.x, KerfSightLine.MIN_LINE_M - 0.0001, "dist %.1f" % dist)
	var far: Vector2 = KerfSightLine.span(6.0, 0.4)
	assert_almost_eq(far.x, KerfSightLine.START_M, 0.0001, "long range is unchanged")
	assert_almost_eq(far.y, 6.0 - 0.4 - KerfSightLine.GAP_M, 0.0001)


func test_active_from_tick_zero_until_cleared() -> void:
	var jump: KerfLockJump = KerfLockJump.new()
	assert_false(jump.active(), "idle before begin")
	jump.begin(0, OLD, 0.4)
	assert_true(jump.active(), "begin at tick 0 is active")
	jump.clear()
	assert_false(jump.active(), "clear ends it")


func test_clear_restores_scale_after_no_pick_shrink() -> void:
	var jump: KerfLockJump = _jump()
	jump.step(10 + KerfLockJump.TRAVEL_TICKS, Vector2.ZERO, 0.0, false)
	assert_eq(jump.scale, 0.0, "shrunk to nothing")
	jump.clear()
	assert_eq(jump.scale, 1.0, "clear restores full scale")
