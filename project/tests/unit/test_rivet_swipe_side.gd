extends GutTest
## n33 fight 04e: the crescent trails on the side the hit cuts (RivetSwipeTip.trail_of).


## n33 fight 04e: the trail is on the sim's swing side (the side the hit cuts) in both swings,
## whichever way the short way to the wind-up tip goes; that tip only shortens it.
func test_the_trail_keeps_the_sims_swing_side() -> void:
	assert_almost_eq(
		RivetSwipeTip.trail_of(0.0, 2.0, -0.7, 1.2), -1.9, 0.0001, "swing 1: wind-up far"
	)
	assert_almost_eq(
		RivetSwipeTip.trail_of(0.0, -2.0, 1.2, -0.7), 1.9, 0.0001, "swing 2: wind-up far"
	)
	assert_almost_eq(RivetSwipeTip.trail_of(0.0, 1.0, 1.2, -0.7), 1.0, 0.0001, "swing 2: shortened")
	assert_almost_eq(RivetSwipeTip.trail_of(1.5, -1.6, 1.2, -0.7), 3.4, 0.0001, "about PI apart")
	for lead: float in [-3.0, -1.0, 0.0, 2.0, 3.1]:
		for from: float in [-3.1, -1.5, 0.4, 2.5, NAN]:
			for dir: float in [-1.0, 1.0]:
				var a: float = RivetSwipeTip.trail_of(lead, from, 0.0, dir * 0.8)
				assert_lt(
					signf(a - lead) * dir, 0.0, "behind the lead %s %s %s" % [lead, from, dir]
				)
				assert_lte(absf(a - lead), 0.8 + 0.0001, "never past the sim span")
