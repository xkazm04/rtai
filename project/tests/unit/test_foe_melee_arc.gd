extends GutTest
## n32 foes b6: a melee row's hit_arc_deg narrows the strike to the drawn sector (Rivet's body
## circle against it); a row without it keeps the legacy centre-within-+-60 test bit for bit.

const BODY_R: float = 0.42


func _weapon(arc_deg: float) -> EnemyWeapon:
	var w: EnemyWeapon = EnemyWeapon.new()
	w.melee = true
	w.reach_m = 2.0
	w.hit_arc_deg = arc_deg
	return w


func test_still_rivet_straight_on_is_hit() -> void:
	assert_true(_weapon(70.0).strikes(Vector2.RIGHT, Vector2(2.0, 0.0), BODY_R))
	assert_true(_weapon(20.0).strikes(Vector2.RIGHT, Vector2(2.4, 0.0), BODY_R))


func test_body_fully_outside_the_sector_is_not_hit() -> void:
	var w: EnemyWeapon = _weapon(70.0)
	var to: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(55.0)) * 1.8
	assert_false(w.strikes(Vector2.RIGHT, to, BODY_R), "35 deg half + 0.42 m body: 55 deg misses")
	assert_true(_weapon(0.0).strikes(Vector2.RIGHT, to, BODY_R), "the legacy +-60 test hits it")


func test_body_edge_touching_the_sector_is_hit() -> void:
	var w: EnemyWeapon = _weapon(70.0)
	var to: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(42.0)) * 1.8
	assert_true(w.strikes(Vector2.RIGHT, to, BODY_R), "the body circle overlaps the 35 deg edge")
	assert_true(w.strikes(Vector2.RIGHT, Vector2(0.0, 0.3), BODY_R), "overlapping the striker")


func test_out_of_reach_is_not_hit() -> void:
	assert_false(_weapon(70.0).strikes(Vector2.RIGHT, Vector2(2.5, 0.0), BODY_R))


func test_absent_arc_is_the_legacy_test() -> void:
	var w: EnemyWeapon = _weapon(0.0)
	for deg: int in range(-180, 181, 5):
		for d: float in [0.0, 0.5, 1.5, 2.3, 2.5]:
			var to: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(deg)) * d
			var aim: Vector2 = Vector2(0.6, 0.8)
			var old: bool = (
				to.length() <= w.reach_m + BODY_R
				and aim.dot(to.normalized()) >= EnemyPit.MELEE_ARC_COS
			)
			assert_eq(w.strikes(aim, to, BODY_R), old, "deg %d d %.1f" % [deg, d])
