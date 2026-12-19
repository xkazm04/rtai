extends GutTest

var _pool: RigPool
var _rig: CutRig
var _patrol: RigVariant


func before_each() -> void:
	_pool = RigPool.new()
	add_child_autoqfree(_pool)
	@warning_ignore("return_value_discarded")
	_pool.prewarm(BodyPlan.Kind.COP, 1)
	_patrol = RigVariant.make(BodyPlan.Kind.COP, "patrol", "head_cap", "torso", false)
	_rig = _pool.acquire(BodyPlan.Kind.COP, _patrol, Vector2(32, 32), 0.3)
	StreetParts.prepare()


func _dress() -> StreetPerformancePose:
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"contractor"
	beat.facing = Vector2.RIGHT
	beat.tell = 6
	beat.hurt_age = 20
	beat.draw_rig(_rig, true, true)
	return beat


func test_return_to_live_rig_restores_hat_shoulders_and_rim() -> void:
	var count: int = _rig.sprites.size()
	var hat: Texture2D = _rig.head_spr.texture
	var coat: Texture2D = _rig.torso_spr.texture
	var brim: Texture2D = PartLibrary.texture("ped", StreetParts.BRIM)
	var original: Transform2D = _rig.torso.transform
	var beat: StreetPerformancePose = _dress()
	assert_eq(_rig.sprites.size(), count)
	assert_same(_rig.head_spr.texture, brim)
	assert_ne(_rig.torso.transform, original)
	assert_true(_rig.halos.any(func(spr: Sprite2D) -> bool: return spr.texture == brim))
	beat.restore()
	assert_same(_rig.head_spr.texture, hat)
	assert_same(_rig.torso_spr.texture, coat)
	assert_eq(_rig.torso.transform, original)
	assert_false(_rig.halos.any(func(spr: Sprite2D) -> bool: return spr.texture == brim))


func test_release_after_a_lethal_frame_cannot_dress_the_next_officer() -> void:
	var hat: Texture2D = _rig.head_spr.texture
	var size_before: Vector2 = _rig.head_spr.scale
	var coat_before: Material = _rig.torso_spr.material
	var beat: StreetPerformancePose = _dress()
	assert_eq(beat.kind, &"contractor")
	assert_ne(_rig.head_spr.texture, hat)
	_pool.release(_rig)
	var cop: CutRig = _pool.acquire(BodyPlan.Kind.COP, _patrol, Vector2.ZERO, 0.0)
	assert_same(cop, _rig)
	assert_same(cop.head_spr.texture, hat)
	assert_eq(cop.head_spr.scale, size_before)
	assert_same(cop.torso_spr.material, coat_before)


func test_whole_cut_inherits_exact_flat_kit_and_pose() -> void:
	var beat: StreetPerformancePose = _dress()
	var expected: Transform2D = _rig.head_spr.global_transform
	expected.origin -= _rig.position
	var groups: Array[Node2D] = GibCut.cut(_rig, true)
	var body: Node2D = groups[SignatureKill.BODY]
	var seen: int = 0
	for child: Node in body.get_children():
		var spr: Sprite2D = child as Sprite2D
		if spr.texture == _rig.head_spr.texture and spr.material == _rig.head_spr.material:
			seen += 1
			assert_true((body.transform * spr.transform).is_equal_approx(expected))
			assert_eq(spr.offset, _rig.head_spr.offset)
	assert_eq(seen, 1)
	for piece: Node2D in groups:
		piece.free()
	beat.restore()


func test_frontal_reach_moves_the_ink_instead_of_the_contact_mark() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.name = &"chassis"
	card.hframes = 5
	card.vframes = 4
	card.offset = Vector2(-250, -224)
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p55/robot_thug_attack.png")
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"robot_thug"
	beat.facing = Vector2.DOWN
	var expected: Array[float] = [-250.0, -340.0, -326.0, -250.0]
	for row: int in 4:
		card.frame_coords = Vector2i(0, row)
		beat.draw_card(card, true, false)
		assert_eq(card.global_position, Vector2.ZERO)
		assert_eq(card.offset.x, expected[row])
		var copy: Sprite2D = autofree(GibCut._copy(card))
		assert_eq(copy.offset, card.offset)
		beat.restore()
		assert_eq(card.offset.x, -250.0)
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p70/robot_thug_attack.png")
	card.frame_coords = Vector2i(0, 1)
	assert_eq(StreetBuild.frontal_reach(card), -28.0)
	card.flip_h = true
	assert_eq(StreetBuild.frontal_reach(card), 28.0)
	card.frame_coords = Vector2i(1, 1)
	assert_eq(StreetBuild.frontal_reach(card), 0.0)


func test_thug_seats_the_boot_at_rest_and_keeps_the_loaded_pose_in_the_fold() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p55/robot_thug_attack.png")
	card.hframes = 5
	card.vframes = 4
	card.frame_coords = Vector2i(3, 3)
	card.flip_h = true
	var beat: StreetPerformancePose = StreetPerformancePose.new()
	beat.kind = &"robot_thug"
	beat.shot_age = -1
	assert_eq(StreetBuild.rest_x(card, beat), -34.0)
	beat.tell = 3
	assert_eq(StreetBuild.rest_x(card, beat), -24.0)
	beat.tell = 0
	beat.shot_age = 5
	assert_eq(StreetBuild.rest_x(card, beat), -24.0)
	beat.shot_age = 12
	assert_eq(StreetBuild.rest_x(card, beat), -34.0)
	card.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p70/robot_thug_attack.png")
	card.frame_coords = Vector2i(1, 3)
	assert_eq(StreetBuild.rest_x(card, beat), -42.0)
	beat.tell = 2
	assert_eq(StreetBuild.rest_x(card, beat), -22.0)
