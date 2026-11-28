extends GutTest
## n32 foes b9: a melee row's hit_half_width_m lands the strike only where Rivet's body circle
## overlaps the drawn weapon (a capsule along the locked aim, out to reach_m); a row without it
## keeps the legacy centre-within-+-60 test bit for bit.

const BODY_R: float = 0.6
const HALF_W: float = 0.1


func _weapon(half_w: float) -> EnemyWeapon:
	var w: EnemyWeapon = EnemyWeapon.new()
	w.melee = true
	w.reach_m = 1.6
	w.hit_half_width_m = half_w
	return w


func test_straight_on_is_hit() -> void:
	var w: EnemyWeapon = _weapon(HALF_W)
	assert_true(w.strikes(Vector2.RIGHT, Vector2(1.6, 0.0), BODY_R))
	assert_true(w.strikes(Vector2.RIGHT, Vector2(2.15, 0.0), BODY_R), "body edge past the tip")
	assert_true(w.strikes(Vector2.UP, Vector2(0.1, -1.9), BODY_R), "any aim")


func test_body_just_outside_the_capsule_is_missed() -> void:
	var w: EnemyWeapon = _weapon(HALF_W)
	var side: float = HALF_W + BODY_R
	assert_false(w.strikes(Vector2.RIGHT, Vector2(1.0, side + 0.05), BODY_R), "beside the shaft")
	assert_true(w.strikes(Vector2.RIGHT, Vector2(1.0, side - 0.05), BODY_R), "touching the shaft")
	var tip: Vector2 = Vector2(1.6, 0.0) + Vector2(1.0, 1.0).normalized() * (side + 0.05)
	assert_false(w.strikes(Vector2.RIGHT, tip, BODY_R), "past the round tip")


func test_reaction_sidestep_out_of_a_jab_is_missed() -> void:
	# b6 lab: riot cop 1.92 m ahead, a 3 m/s sidestep started 15 ticks into the tell.
	var w: EnemyWeapon = _weapon(HALF_W)
	assert_false(w.strikes(Vector2.RIGHT, Vector2(1.92, 1.02), BODY_R))
	assert_true(w.strikes(Vector2.RIGHT, Vector2(1.92, 0.42), BODY_R), "a late step is still hit")


func test_out_of_reach_is_not_hit() -> void:
	assert_false(_weapon(HALF_W).strikes(Vector2.RIGHT, Vector2(2.25, 0.0), BODY_R))


func test_absent_width_is_the_legacy_test() -> void:
	var w: EnemyWeapon = _weapon(0.0)
	for deg: int in range(-180, 181, 5):
		for d: float in [0.0, 0.5, 1.5, 2.1, 2.3]:
			var to: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(deg)) * d
			var aim: Vector2 = Vector2(0.6, 0.8)
			var old: bool = (
				to.length() <= w.reach_m + BODY_R
				and aim.dot(to.normalized()) >= EnemyPit.MELEE_ARC_COS
			)
			assert_eq(w.strikes(aim, to, BODY_R), old, "deg %d d %.1f" % [deg, d])


func test_body_behind_the_striker_measures_to_the_shaft_root() -> void:
	# b27a2: the capsule starts at the striker (clamp floor 0), not 1 m out.
	var w: EnemyWeapon = _weapon(HALF_W)
	assert_true(w.strikes(Vector2.RIGHT, Vector2(0.5, 0.65), BODY_R))
	assert_true(w.strikes(Vector2.RIGHT, Vector2(-0.3, 0.2), BODY_R), "behind the root")


func test_a_row_with_only_required_keys_reads_the_optional_defaults() -> void:
	# b27a2: every optional key absent -> 0 / false / 1, never a stray default.
	var t: DataTable = DataTable.parse("{}", "x", "t")
	var row: Dictionary = {
		"burst": 1,
		"burst_gap_s": 0.0,
		"cooldown_s": 1.0,
		"damage": 2.0,
		"reach_m": 1.5,
		"speed_mps": 3.0,
	}
	var w: EnemyWeapon = EnemyWeapon.new()
	w.read(t, &"w", row)
	assert_false(w.melee)
	assert_eq(w.splash_radius_m, 0.0)
	assert_eq(w.splash_damage, 0.0)
	assert_eq(w.lunge_m, 0.0)
	assert_eq(w.lunge_mps, 0.0)
	assert_eq(w.hit_half_width_m, 0.0)
	assert_eq(w.knockback_m, 0.0)
	assert_eq(w.spread_rad, 0.0)
	assert_eq(w.pellets, 1)
	assert_eq(w.round, &"small")
