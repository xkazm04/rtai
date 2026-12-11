extends GutTest
## Kronk's feet (KronkGait): a walk frame per stride of ground, the stance foot planted by the
## legs' shear, footfalls, steps while turning in place, a stop that settles on two feet. The
## same meter measures the body before n37 (`planted = false`).

const SIDE: int = 2
const WALK_MPS: float = 3.8


func _walk(g: KronkGait, metres: float, mps: float = WALK_MPS, col: int = SIDE) -> int:
	var falls: int = 0
	var ticks: int = roundi(metres / (mps * SimClock.TICK_DT))
	for i: int in ticks + 1:
		g.step(Vector2(mps * SimClock.TICK_DT * float(i), 0.0), Vector2.RIGHT, col)
		falls += g.falls.size()
	return falls


func test_one_walk_frame_per_stride_of_ground() -> void:
	var g: KronkGait = KronkGait.new()
	g.step(Vector2.ZERO, Vector2.RIGHT, SIDE)
	assert_eq(g.phase, 0.5, "he stands in the middle of a frame")
	g.step(Vector2(KronkGait.STRIDE_M[SIDE] * 0.5, 0.0), Vector2.RIGHT, SIDE)
	assert_almost_eq(g.phase, 1.0, 0.0001)
	g.step(Vector2(KronkGait.STRIDE_M[SIDE] * 3.2, 0.0), Vector2.RIGHT, SIDE)
	assert_almost_eq(g.phase, 3.7, 0.0001)
	assert_eq(g.frame(), 3)
	var front: KronkGait = KronkGait.new()
	front.step(Vector2.ZERO, Vector2.DOWN, 0)
	front.step(Vector2(0.0, 0.1), Vector2.DOWN, 0)
	var before: float = front.phase
	front.step(Vector2(0.0, 0.1 + 0.775), Vector2.DOWN, 0)
	assert_almost_eq(front.phase - before, 1.0, 0.0001, "the front column's stride is shorter")


func test_the_legs_shear_against_the_travel_inside_a_frame() -> void:
	var g: KronkGait = KronkGait.new()
	g.step(Vector2.ZERO, Vector2.RIGHT, SIDE)
	assert_eq(g.shear_m, Vector2.ZERO, "standing: the legs are under him")
	g.step(Vector2(0.965 * 0.25, 0.0), Vector2.RIGHT, SIDE)
	assert_almost_eq(g.shear_m, Vector2(-0.24125, 0.0), Vector2(0.0001, 0.0001))
	g.step(Vector2(0.965 * 0.75, 0.0), Vector2.RIGHT, SIDE)
	assert_almost_eq(g.shear_m, Vector2(0.24125, 0.0), Vector2(0.0001, 0.0001))


func test_the_stance_foot_stays_where_it_was_put_down() -> void:
	var g: KronkGait = KronkGait.new()
	var falls: int = _walk(g, 20.0)
	assert_gt(g.walked_m, 15.0)
	assert_lt(g.slide_per_m(), 0.001, "planted: no slide")
	assert_eq(falls, 5, "20 m at 0.965 m a frame is 20.7 frames from 0.5: a footfall every 4th")
	assert_eq(g.steps, 5)


func test_the_body_before_n37_slid() -> void:
	var g: KronkGait = KronkGait.new()
	g.planted = false
	@warning_ignore("return_value_discarded")
	_walk(g, 20.0)
	assert_eq(g.shear_m, Vector2.ZERO)
	assert_gt(g.slide_per_m(), 2.0, "0.55 m a frame under feet drawn for 0.965 m")


func test_the_dash_is_planted_too() -> void:
	var g: KronkGait = KronkGait.new()
	@warning_ignore("return_value_discarded")
	_walk(g, 5.0, 11.0)
	assert_lt(g.slide_per_m(), 0.001)


func test_turning_in_place_takes_steps() -> void:
	var g: KronkGait = KronkGait.new()
	for i: int in 37:
		g.step(Vector2.ZERO, Vector2.RIGHT.rotated(deg_to_rad(2.5) * float(i)), SIDE)
	var arc: float = deg_to_rad(90.0) * KronkGait.TURN_R_M
	assert_almost_eq(g.phase, 0.5 + arc / 0.965, 0.001)
	assert_eq(g.walked_m, 0.0, "a turn is not travel")


func test_a_stop_settles_on_a_footfall_frame_and_the_legs_come_back() -> void:
	var g: KronkGait = KronkGait.new()
	g.step(Vector2.ZERO, Vector2.RIGHT, SIDE)
	g.step(Vector2(0.965 * 1.3, 0.0), Vector2.RIGHT, SIDE)
	assert_eq(g.frame(), 1)
	var falls: int = 0
	for i: int in 60:
		g.step(Vector2(0.965 * 1.3, 0.0), Vector2.RIGHT, SIDE)
		falls += g.falls.size()
	assert_eq(g.phase, 4.5, "the walk ran on to the middle of the next footfall frame")
	assert_eq(falls, 1, "the last foot comes down once")
	assert_lt(g.shear_m.length(), 0.001)
	assert_eq(g.speed, 0.0)


func test_the_view_reads_speed_and_its_change() -> void:
	var g: KronkGait = KronkGait.new()
	g.step(Vector2.ZERO, Vector2.RIGHT, SIDE)
	g.step(Vector2(WALK_MPS * SimClock.TICK_DT, 0.0), Vector2.RIGHT, SIDE)
	assert_almost_eq(g.speed, WALK_MPS, 0.001)
	assert_almost_eq(g.accel, WALK_MPS, 0.001)


func test_backing_away_the_walk_runs_backwards_and_stays_planted() -> void:
	var g: KronkGait = KronkGait.new()
	var falls: int = 0
	for i: int in 120:  # facing right, stepping left: 2.2 m/s for 2 s
		g.step(Vector2(-2.2 * SimClock.TICK_DT * float(i), 0.0), Vector2.RIGHT, SIDE)
		falls += g.falls.size()
	assert_lt(g.phase, 0.5 - 4.0, "frames ran backwards: 4.4 m is over 4 frames")
	assert_lt(g.slide_per_m(), 0.001)
	assert_eq(falls, 2, "frames 0 and -4 are footfalls")


func test_off_the_ground_no_step_is_taken() -> void:
	var g: KronkGait = KronkGait.new()
	g.step(Vector2.ZERO, Vector2.RIGHT, SIDE)
	for i: int in 20:
		g.glide(Vector2(0.18 * float(i + 1), 0.0), Vector2.RIGHT, SIDE)
	assert_eq(g.frame(), KronkGait.WIDE[SIDE], "the legs split in a bound")
	var phase: float = g.phase
	g.glide(Vector2(0.18 * 21.0, 0.0), Vector2.RIGHT, SIDE)
	assert_eq(g.phase, phase, "and hold it through the air")
	assert_eq(g.walked_m, 0.0, "a hop is not walked ground")
	assert_almost_eq(g.speed, 0.18 / SimClock.TICK_DT, 0.01)
	g.step(Vector2(0.18 * 21.0, 0.0), Vector2.RIGHT, SIDE)
	assert_eq(g.slid_m, 0.0, "and coming down is a put-down, not a slide")
