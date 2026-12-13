extends GutTest
## n39 gfx round 4: roofs and facades print lighter under the look asked for by name or umbrella.


func after_each() -> void:
	LookN39.forced = -1


func test_the_default_look_does_not_lift_the_roofs() -> void:
	assert_false(RoofLift.on(), "the look is on by default, but not asked for")
	assert_eq(RoofLift.band_rid(true), RID())
	assert_eq(RoofLift.roof_grey(0.83), Color(0.83, 0.83, 0.83), "the gauntlet roofs as before")
	assert_eq(RoofLift.front_tone(), Color.WHITE)


func test_asked_for_the_roofs_band_takes_the_lift_and_nothing_else() -> void:
	LookN39.forced = 1
	assert_ne(RoofLift.band_rid(true), RID())
	assert_eq(RoofLift.band_rid(false), RID(), "ground, props and shadows untouched")


func test_asked_for_the_gauntlet_roofs_and_fronts_draw_lighter() -> void:
	LookN39.forced = 1
	assert_gt(RoofLift.roof_grey(0.76).r, 0.76)
	assert_gt(RoofLift.front_tone().r, 1.0)
