extends GutTest
## KingDiscs: the King's coins, dust and smoke as one shape are the circles they were, and a rig
## nobody can see any more is not stepped.


func test_a_disc_has_the_corners_and_the_ink_of_the_circle_it_stands_for() -> void:
	var discs: KingDiscs = KingDiscs.new()
	var at: Vector2 = Vector2(3318.4, -352.4)
	discs.add(at, 5.0, Color.BLACK)
	discs.add(at + Vector2(2.0, 1.0), 1.4, Color(Color.GOLD, 0.4))
	assert_eq(discs.count(), 2)
	for i: int in KingDiscs.CORNERS:
		var out: Vector2 = Vector2.from_angle(TAU * float(i) / KingDiscs.CORNERS)
		assert_almost_eq(discs.points()[i], at + out * 5.0, Vector2.ONE * 0.001)
		assert_eq(discs.inks()[i], Color.BLACK)
	assert_eq(discs.inks()[KingDiscs.CORNERS], Color(Color.GOLD, 0.4))


func test_the_lower_disc_is_cut_first_and_every_cut_stays_in_its_disc() -> void:
	for n: int in [3, 1, 2]:
		var cuts: PackedInt32Array = KingDiscs.cuts(n)
		assert_eq(cuts.size(), n * (KingDiscs.CORNERS - 2) * 3)
		for i: int in cuts.size():
			assert_eq(cuts[i] / KingDiscs.CORNERS, i / ((KingDiscs.CORNERS - 2) * 3))


func test_only_a_rig_nobody_will_see_again_is_gone() -> void:
	var fight: BossFight = BossFight.new(
		BossSpec.shipped(&"king_gang"), RngRegistry.new(3).stream(&"boss"), Vector2.ZERO
	)
	var rig: CutRig = autofree(CutRig.new())
	var rigs: Dictionary[int, CutRig] = {fight.body.id: rig, KingRigs.RIDER_ID: rig}
	fight.state = BossFight.State.DEFEATED
	assert_false(GangFade.gone(rigs, fight.body.id, fight), "he lies there")
	rig.visible = false
	assert_true(GangFade.gone(rigs, fight.body.id, fight))
	assert_false(GangFade.gone(rigs, KingRigs.RIDER_ID, fight), "a rider may come back in phase 1")
	fight.phase = 1
	assert_true(GangFade.gone(rigs, KingRigs.RIDER_ID, fight))
	assert_false(GangFade.gone(rigs, KingRigs.RIDER_ID + 1, fight), "no rig yet: he gets one")
	fight.state = BossFight.State.IDLE
	assert_false(GangFade.gone(rigs, fight.body.id, fight))
