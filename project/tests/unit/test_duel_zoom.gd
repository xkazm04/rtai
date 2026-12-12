extends GutTest
## n38 core: DuelZoom eases the view in on a close duel and back out, never past the player's zoom.


func test_close_duel_eases_in_to_the_duel_zoom() -> void:
	var z: DuelZoom = DuelZoom.new()
	var ppm: float = 32.0
	ppm = z.step(ppm, 5.0)
	assert_almost_eq(ppm, 32.0 + DuelZoom.RATE_PPM, 0.0001, "one frame's step, not a jump")
	for i: int in 100:
		ppm = z.step(ppm, 5.0)
	assert_almost_eq(ppm, DuelZoom.DUEL_PPM, 0.0001)


func test_far_apart_it_is_back_at_the_players_zoom() -> void:
	var z: DuelZoom = DuelZoom.new()
	var ppm: float = 32.0
	for i: int in 100:
		ppm = z.step(ppm, 5.0)
	for i: int in 100:
		ppm = z.step(ppm, BossCam.FAR_M + 1.0)
	assert_almost_eq(ppm, 32.0, 0.0001)


func test_a_closer_zoom_of_the_players_is_kept() -> void:
	var z: DuelZoom = DuelZoom.new()
	assert_almost_eq(z.step(64.0, 2.0), 64.0, 0.0001)


func test_a_zoom_set_by_hand_becomes_the_base() -> void:
	var z: DuelZoom = DuelZoom.new()
	var ppm: float = z.step(32.0, BossCam.FAR_M + 5.0)
	assert_almost_eq(ppm, 32.0, 0.0001)
	ppm = z.step(64.0, BossCam.FAR_M + 5.0)  # the player pressed zoom
	assert_almost_eq(z.base, 64.0, 0.0001)
	assert_almost_eq(ppm, 64.0, 0.0001)
