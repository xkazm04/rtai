extends GutTest
## n32-melee rifle tail: a fresh enemy round draws no further back than its muzzle.


func _len(id: StringName, out_m: float) -> float:
	var look: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(id)
	var origin: Vector2 = Vector2(10.0, 5.0)
	var dir: Vector2 = Vector2.RIGHT
	var seg: PackedVector2Array = EnemyRoundLook.streak(look, origin + dir * out_m, origin, dir)
	assert_eq(seg[1], origin + dir * out_m)
	return seg[0].distance_to(seg[1])


func test_rifle_streak_is_clamped_near_the_muzzle() -> void:
	assert_almost_eq(_len(&"rifle", 0.4), 0.4, 0.001)
	assert_almost_eq(_len(&"rifle", 3.0), 1.5, 0.001)


func test_pistol_streak_is_clamped_and_full() -> void:
	assert_almost_eq(_len(&"pistol", 0.2), 0.2, 0.001)
	assert_almost_eq(_len(&"pistol", 3.0), 0.45, 0.001)


func test_tail_never_passes_the_origin() -> void:
	var look: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(&"rifle")
	var seg: PackedVector2Array = EnemyRoundLook.streak(
		look, Vector2(0.4, 0.0), Vector2.ZERO, Vector2.RIGHT
	)
	assert_gte(seg[0].x, 0.0)


func test_head_dot_and_widths() -> void:
	var p: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(&"pistol")
	var r: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(&"rifle")
	assert_true(p.head_dot)
	assert_false(r.head_dot)
	assert_eq(Vector2(p.rim_px, p.core_px), Vector2(9.0, 5.0))
	assert_eq(Vector2(r.rim_px, r.core_px), Vector2(4.0, 2.0))


func test_rocket_keeps_the_size_look() -> void:
	assert_not_null(EnemyRoundLook.for_weapon(&"cannon"), "the gunner bolt has its own look")
	assert_null(EnemyRoundLook.for_weapon(&"rocket"))
