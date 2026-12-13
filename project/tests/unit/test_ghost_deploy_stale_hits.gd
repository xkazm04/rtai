extends GutTest
## n39 r4: a second drop's charge never redraws the first drop's hits (Ohm's 25 m teal bands).


func test_hits_of_this_release_show() -> void:
	assert_true(GhostDeployEffects.shows_hits(256, 256, 238))


func test_hits_of_the_last_press_hide_while_the_next_charges() -> void:
	# Press at 1200, the strike still names the release at 737 that the hits came from.
	assert_false(GhostDeployEffects.shows_hits(737, 737, 1200))


func test_hits_from_another_tick_hide() -> void:
	assert_false(GhostDeployEffects.shows_hits(700, 737, 719))


func test_a_release_on_the_press_tick_shows() -> void:
	assert_true(GhostDeployEffects.shows_hits(500, 500, 500))
