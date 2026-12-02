extends GutTest
## StageCells.first_solid (w07 VC-15, signature frozen for 04): the DDA over 1 m cells on a planted
## grid: the entry point into the first solid cell, clear segments, a start inside a solid, every
## direction, and a diagonal through a corner next to a solid.

var _solid: Dictionary[Vector2i, bool] = {}


func _at(cx: int, cy: int) -> bool:
	return _solid.has(Vector2i(cx, cy))


func _first(a: Vector2, b: Vector2) -> Vector2:
	return StageCells.first_solid_in(a, b, _at)


func before_each() -> void:
	_solid.clear()


func test_a_clear_segment_is_inf() -> void:
	_solid[Vector2i(10, 10)] = true
	assert_eq(_first(Vector2(0.5, 0.5), Vector2(8.5, 0.5)), Vector2.INF)


func test_east_stops_on_the_near_face() -> void:
	_solid[Vector2i(5, 0)] = true
	assert_almost_eq(
		_first(Vector2(0.5, 0.5), Vector2(9.5, 0.5)), Vector2(5.0, 0.5), Vector2.ONE * 1e-5
	)


func test_every_axis_direction() -> void:
	_solid[Vector2i(0, 0)] = true
	assert_almost_eq(
		_first(Vector2(4.5, 0.5), Vector2(-3.5, 0.5)), Vector2(1.0, 0.5), Vector2.ONE * 1e-5, "west"
	)
	assert_almost_eq(
		_first(Vector2(0.5, 4.5), Vector2(0.5, -3.5)),
		Vector2(0.5, 1.0),
		Vector2.ONE * 1e-5,
		"north"
	)
	assert_almost_eq(
		_first(Vector2(0.5, -4.5), Vector2(0.5, 3.5)),
		Vector2(0.5, 0.0),
		Vector2.ONE * 1e-5,
		"south"
	)


func test_the_segment_end_counts() -> void:
	_solid[Vector2i(5, 0)] = true
	assert_eq(_first(Vector2(0.5, 0.5), Vector2(4.99, 0.5)), Vector2.INF, "ends short of it")
	assert_almost_eq(
		_first(Vector2(0.5, 0.5), Vector2(5.01, 0.5)), Vector2(5.0, 0.5), Vector2.ONE * 1e-5
	)


func test_a_start_inside_a_solid_is_the_start() -> void:
	_solid[Vector2i(2, 2)] = true
	assert_eq(_first(Vector2(2.5, 2.5), Vector2(9.5, 9.5)), Vector2(2.5, 2.5))


func test_a_shallow_diagonal_meets_the_right_cell() -> void:
	_solid[Vector2i(6, 2)] = true
	var hit: Vector2 = _first(Vector2(0.5, 0.5), Vector2(10.5, 3.5))
	assert_almost_eq(
		hit, Vector2(6.0, 0.5 + 3.0 * 0.55), Vector2.ONE * 1e-4, "enters (6, 2) from the west"
	)


func test_no_slipping_between_diagonal_solids() -> void:
	_solid[Vector2i(1, 0)] = true
	_solid[Vector2i(0, 1)] = true
	var hit: Vector2 = _first(Vector2(0.5, 0.5), Vector2(3.5, 3.5))
	assert_almost_eq(hit, Vector2(1.0, 1.0), Vector2.ONE * 1e-5, "stopped at the corner")
	_solid.clear()
	assert_eq(_first(Vector2(0.5, 0.5), Vector2(3.5, 3.5)), Vector2.INF, "an open diagonal passes")


func test_one_solid_beside_a_corner_still_stops() -> void:
	_solid[Vector2i(1, 0)] = true
	assert_almost_eq(
		_first(Vector2(0.5, 0.5), Vector2(3.5, 3.5)), Vector2(1.0, 1.0), Vector2.ONE * 1e-5
	)
