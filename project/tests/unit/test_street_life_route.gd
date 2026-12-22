extends GutTest
## n43 street: people run away from Rivet and from every foe, never over the line between them.

const PX: float = SimConst.PX_PER_M
const KERB: float = 4.0 * PX


static func _env(rivet_m: Vector2, foe_m: Vector2) -> StreetEnv:
	var env: StreetEnv = StreetEnv.new()
	env.open_street = true
	env.rivet = rivet_m * PX
	env.foes = PackedVector2Array([foe_m * PX])
	return env


func test_the_far_door_away_from_the_fight_beats_the_near_one_past_the_gun() -> void:
	var env: StreetEnv = _env(Vector2(-12.0, 0.0), Vector2(4.0, 0.0))
	env.rivet = Vector2(6.0, 0.0) * PX
	var ways: Array[Vector2] = [Vector2(7.0, -0.5) * PX, Vector2(-14.0, -0.5) * PX]
	var path: PackedVector2Array = StreetRoute.pick(Vector2.ZERO, ways, KERB, env)
	assert_eq(path[-1], ways[1])
	assert_lt(StreetRoute.price(Vector2.ZERO, path, env), StreetRoute.BROKEN, "no rule broken")


func test_caught_between_them_people_leave_by_the_kerb() -> void:
	var env: StreetEnv = _env(Vector2(-6.0, 0.0), Vector2(4.0, 0.0))
	var ways: Array[Vector2] = [Vector2(12.0, -0.5) * PX, Vector2(6.0, -0.5) * PX]
	var from: Vector2 = Vector2(0.0, 0.5) * PX
	var path: PackedVector2Array = StreetRoute.pick(from, ways, KERB, env)
	assert_eq(path.size(), 3, "out, along, in")
	assert_eq(path[-1], ways[0], "well past him, not the door beside him")
	assert_lt(StreetRoute.price(from, path, env), StreetRoute.BROKEN)


func test_nothing_crosses_the_line_when_another_way_is_open() -> void:
	var env: StreetEnv = _env(Vector2(-5.0, 2.0), Vector2(5.0, 2.0))
	var ways: Array[Vector2] = [Vector2(0.0, 6.0) * PX, Vector2(0.0, -9.0) * PX]
	var path: PackedVector2Array = StreetRoute.pick(Vector2.ZERO, ways, KERB, env)
	assert_eq(path[-1], ways[1])


func test_from_behind_the_line_people_cross_it_rather_than_brush_past_the_gun() -> void:
	var env: StreetEnv = _env(Vector2(-7.0, 0.5), Vector2(4.0, 0.5))
	var ways: Array[Vector2] = [Vector2(9.0, -0.5) * PX]
	var path: PackedVector2Array = StreetRoute.pick(Vector2.ZERO, ways, KERB, env)
	assert_eq(path.size(), 3)
	var a: Vector2 = Vector2.ZERO
	for b: Vector2 in path:
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(env.foes[0], a, b)
		assert_gt(near.distance_to(env.foes[0]), 2.5 * PX)
		a = b
