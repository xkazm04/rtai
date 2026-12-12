extends GutTest
## n38 core: BossRespawn puts a destroyed Rivet 20-25 m from the boss on open ground.

const FLOOR: Rect2 = Rect2(-40.0, -15.0, 80.0, 30.0)


func _open(_p: Vector2, _sight: bool) -> bool:
	return true


func test_angles_fan_out_from_the_preferred_side() -> void:
	var a: Array[float] = BossRespawn.angles()
	assert_eq(a.slice(0, 5), [0.0, 22.5, -22.5, 45.0, -45.0] as Array[float])
	var last: float = a.back()
	assert_eq(last, 180.0)
	assert_eq(a.size(), 16)


func test_open_floor_puts_him_22_m_towards_the_middle() -> void:
	var boss: Vector2 = Vector2(-30.0, 0.0)
	var p: Vector2 = BossRespawn.spot(boss, FLOOR.get_center() - boss, FLOOR, _open)
	assert_almost_eq(p.distance_to(boss), BossRespawn.DIST_M, 0.001)
	assert_almost_eq(p, Vector2(-8.0, 0.0), Vector2(0.001, 0.001))


func test_a_wall_on_the_line_turns_the_spot_round_the_boss() -> void:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(-10.0, -2.0, 4.0, 4.0))  # covers (-8, 0)
	var boss: Vector2 = Vector2(-30.0, 0.0)
	var clear: Callable = BossRespawn.clear_fn(walls, null, 0.5, boss)
	var p: Vector2 = BossRespawn.spot(boss, Vector2.RIGHT, FLOOR, clear)
	assert_almost_eq(p.distance_to(boss), 22.0, 0.001)
	assert_false(walls.blocks(p, boss), "the boss is in sight")
	assert_eq(walls.push_out(p, 0.5), p, "clear of the wall")
	assert_almost_eq(rad_to_deg(absf((p - boss).angle())), 22.5, 0.01)


func test_a_small_floor_takes_as_far_as_it_reaches() -> void:
	var pit: Rect2 = Rect2(-18.0, -13.0, 36.0, 26.0)  # 36 x 26: 20 m fits nowhere from its middle
	var p: Vector2 = BossRespawn.spot(Vector2.ZERO, Vector2.LEFT, pit, _open)
	assert_almost_eq(p.distance_to(Vector2.ZERO), 16.5 / cos(deg_to_rad(22.5)), 0.01)
	assert_lt(p.x, 0.0, "still on the preferred side")


func test_a_tiny_floor_takes_its_far_corner() -> void:
	var tiny: Rect2 = Rect2(-5.0, -5.0, 10.0, 10.0)
	var p: Vector2 = BossRespawn.spot(Vector2.ZERO, Vector2.LEFT, tiny, _open)
	assert_almost_eq(p.length(), 3.5 * sqrt(2.0), 0.001)


func test_reach_runs_to_the_rect_edge() -> void:
	var r: Rect2 = Rect2(0.0, 0.0, 10.0, 4.0)
	assert_almost_eq(BossRespawn.reach(Vector2(2.0, 2.0), Vector2.RIGHT, r), 8.0, 0.001)
	assert_almost_eq(BossRespawn.reach(Vector2(2.0, 2.0), Vector2.UP, r), 2.0, 0.001)
	assert_eq(BossRespawn.reach(Vector2(20.0, 2.0), Vector2.LEFT, r), 0.0)
