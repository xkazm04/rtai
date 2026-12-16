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
