extends GutTest
## Torque beaten in his own sheets topples onto his side (TorqueTopple): exact turn, flatness,
## side and landing tick.


func test_he_falls_faster_as_he_goes_and_lands_on_his_side() -> void:
	assert_eq(TorqueTopple.angle(0, 1.0), 0.0, "standing at the kill")
	var half: float = TorqueTopple.angle(TorqueTopple.FALL_TICKS / 2, 1.0)
	assert_almost_eq(half, TorqueTopple.LIE * 0.25, 0.0001, "half the time, a quarter of the turn")
	var late: float = TorqueTopple.angle(TorqueTopple.FALL_TICKS - 1, 1.0) - half
	assert_gt(late, half, "the second half turns him further than the first")
	assert_almost_eq(TorqueTopple.angle(TorqueTopple.FALL_TICKS, -1.0), -TorqueTopple.LIE, 0.0001)


func test_he_rebounds_once_and_settles() -> void:
	var mid: int = TorqueTopple.FALL_TICKS + TorqueTopple.BOUNCE_TICKS / 2
	var top: float = TorqueTopple.LIE - TorqueTopple.BOUNCE
	assert_almost_eq(TorqueTopple.angle(mid, 1.0), top, 0.0001, "the rebound peaks mid-way")
	var settled: int = TorqueTopple.FALL_TICKS + TorqueTopple.BOUNCE_TICKS
	assert_eq(TorqueTopple.angle(settled, 1.0), TorqueTopple.LIE)
	assert_eq(TorqueTopple.angle(600, 1.0), TorqueTopple.LIE, "and lies still")


func test_lying_he_is_flatter_and_the_ground_rings_once() -> void:
	assert_eq(TorqueTopple.flat(0), 1.0)
	assert_eq(TorqueTopple.flat(TorqueTopple.FALL_TICKS), TorqueTopple.FLAT)
	assert_eq(TorqueTopple.flat(900), TorqueTopple.FLAT)
	assert_true(TorqueTopple.lands(TorqueTopple.FALL_TICKS))
	assert_false(TorqueTopple.lands(TorqueTopple.FALL_TICKS + 1))


func test_a_blow_from_the_front_sends_him_back() -> void:
	assert_eq(TorqueTopple.fall_side(Vector2.RIGHT), -1.0, "facing right he falls to the left")
	assert_eq(TorqueTopple.fall_side(Vector2.LEFT), 1.0)
	assert_eq(TorqueTopple.fall_side(Vector2.UP), 1.0, "straight up the screen: to his right")
