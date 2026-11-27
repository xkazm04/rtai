extends GutTest
## n32-melee: the per-weapon round drawing is a pure plan, so each branch is pinned here.

const ORIGIN: Vector2 = Vector2(10.0, 5.0)


func _shot(weapon: StringName, rivet: bool) -> Shot:
	var s: Shot = Shot.new()
	s.from_rivet = rivet
	s.weapon = weapon
	s.origin = ORIGIN
	s.vel = Vector2.RIGHT * 20.0
	return s


func _plan(s: Shot, out_m: float) -> ShotDraw.Plan:
	return ShotDraw.plan(s, ORIGIN, ORIGIN + Vector2.RIGHT * out_m, Vector2(9.0, 4.0))


func test_pistol_plan() -> void:
	var p: ShotDraw.Plan = _plan(_shot(&"pistol", false), 3.0)
	assert_true(p.own_look)
	assert_eq(p.head, ORIGIN + Vector2.RIGHT * 3.0)
	assert_almost_eq(p.tail.x, ORIGIN.x + 3.0 - 0.45, 0.001)
	assert_eq(p.widths, Vector2(9.0, 5.0))
	assert_true(p.dot)
	assert_eq(p.dot_r, 6.0)
	assert_eq(p.rim, EnemyRoundLook.SMALL_RIM)
	assert_eq(p.fill, EnemyRoundLook.SMALL_CORE)
	assert_almost_eq(p.core_from.x, p.tail.x + (p.head.x - p.tail.x) * 0.3, 0.001)


func test_rifle_plan_has_no_dot_and_clamps_at_the_muzzle() -> void:
	var p: ShotDraw.Plan = _plan(_shot(&"rifle", false), 0.4)
	assert_true(p.own_look)
	assert_almost_eq(p.tail.x, ORIGIN.x, 0.001)
	assert_eq(p.widths, Vector2(4.0, 2.0))
	assert_false(p.dot)
	assert_eq(p.dot_r, 3.0)
	assert_eq(p.rim, EnemyRoundLook.RIFLE_RIM)
	assert_eq(p.fill, EnemyRoundLook.RIFLE_CORE)
	var far: ShotDraw.Plan = _plan(_shot(&"rifle", false), 3.0)
	assert_almost_eq(far.tail.x, ORIGIN.x + 1.5, 0.001)


func test_shotgun_keeps_caller_geometry_size_colours_and_dot() -> void:
	var s: Shot = _shot(&"shotgun", false)
	s.size = Shot.LARGE
	s.size_known = true
	var p: ShotDraw.Plan = _plan(s, 3.0)
	assert_false(p.own_look)
	assert_eq(p.tail, ORIGIN)
	assert_eq(p.widths, Vector2(9.0, 4.0))
	assert_true(p.dot)
	assert_eq(p.dot_r, 5.0)
	assert_eq(p.rim, EnemyRoundLook.LARGE_RIM)
	assert_eq(p.fill, EnemyRoundLook.LARGE_CORE)


func test_rivet_round_is_ink_and_cream_with_a_dot() -> void:
	var p: ShotDraw.Plan = _plan(_shot(&"pistol", true), 3.0)
	assert_false(p.own_look)
	assert_eq(p.tail, ORIGIN)
	assert_eq(p.widths, Vector2(9.0, 4.0))
	assert_eq(p.rim, Ink.INK)
	assert_eq(p.fill, Ink.CREAM)
	assert_true(p.dot)
	assert_eq(p.dot_r, 5.0)


func test_gunner_cannon_plan_is_the_fattest_ice_blue_bolt() -> void:
	var p: ShotDraw.Plan = _plan(_shot(&"cannon", false), 3.0)
	assert_true(p.own_look)
	assert_almost_eq(p.tail.x, ORIGIN.x + 3.0 - EnemyRoundLook.CANNON_LENGTH_M, 0.001)
	assert_eq(p.widths, Vector2(EnemyRoundLook.CANNON_RIM_PX, EnemyRoundLook.CANNON_CORE_PX))
	assert_true(p.dot)
	assert_eq(p.rim, EnemyRoundLook.LARGE_RIM)
	assert_eq(p.fill, EnemyRoundLook.LARGE_CORE)
	var pistol: ShotDraw.Plan = _plan(_shot(&"pistol", false), 3.0)
	assert_gt(p.head.x - p.tail.x, pistol.head.x - pistol.tail.x)
	assert_gt(p.widths.x, pistol.widths.x)
