extends GutTest
## n7-ranged it18: the view sees a molotov wind-up `wound` ticks in (and draws one frame behind),
## so the throw clip draws only the wind-up left: the claw whips through on the sim's release tick.

const WINDUP: int = 14


func test_the_whip_lands_on_the_release_tick() -> void:
	for wound: int in [1, 2, 3]:
		var sim_left: int = WINDUP - wound  # ticks until PlayerThrow releases the bottle
		var drawn: int = RigThrow.windup_left(WINDUP, wound) + 1  # + the frame drawn behind
		assert_eq(drawn, sim_left, "seen %d ticks in" % wound)


func test_a_wind_up_already_released_whips_at_once() -> void:
	assert_eq(RigThrow.windup_left(WINDUP, -1), 0)
