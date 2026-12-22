extends GutTest
## --hunt-n43 (BodySettle): a pushed body stops at the near face of a wall, a tackle slides.

const WALL: Rect2 = Rect2(5.0, -5.0, 1.0, 10.0)
const RADIUS: float = 0.45


func _walls() -> ArenaWalls:
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(WALL)
	walls.kinds.append("wall_high")
	return walls


func _foe(at: Vector2) -> Fighter:
	var foe: Fighter = Fighter.make(Fighter.Kind.GUARD, 3, at, 1.0)
	foe.radius_m = RADIUS
	return foe


func test_a_throw_into_a_wall_stops_at_its_near_face() -> void:
	var settle: BodySettle = BodySettle.new()
	var foe: Fighter = _foe(Vector2(4.4, 0.0))
	settle.begin([foe])
	foe.pos += Vector2(1.6, 0.4)
	var before: Vector2 = _walls().push_out(foe.pos, RADIUS)
	assert_gt(before.x, WALL.end.x, "the old rule takes the shortest way out: the far side")
	var after: Vector2 = settle.place(foe, _walls())
	assert_almost_eq(after.x, WALL.position.x - RADIUS, 0.001)
	assert_almost_eq(after.y, 0.4, 0.001, "and he still slides along it")


func test_an_ordinary_step_is_the_old_rule() -> void:
	var settle: BodySettle = BodySettle.new()
	var foe: Fighter = _foe(Vector2(4.4, 0.0))
	settle.begin([foe])
	foe.pos += Vector2(0.25, 0.0)
	assert_eq(settle.place(foe, _walls()), _walls().push_out(foe.pos, RADIUS))


func test_a_tackle_is_slid_to_its_whole_length_and_eases_out() -> void:
	var settle: BodySettle = BodySettle.new()
	var foe: Fighter = _foe(Vector2.ZERO)
	settle.throw(foe, Vector2(1.6, 0.0))
	var last: float = INF
	for i: int in BodySettle.SLIDE_TICKS:
		var from: Vector2 = foe.pos
		settle.slide([foe])
		var step: float = foe.pos.distance_to(from)
		assert_lt(step, last, "each tick shorter than the one before")
		assert_lt(step, BodySettle.STEP_M + 0.01)
		last = step
	assert_almost_eq(foe.pos.x, 1.6, 0.001)
	settle.slide([foe])
	assert_almost_eq(foe.pos.x, 1.6, 0.001, "and then it is over")


func test_nothing_is_built_with_the_flag_off() -> void:
	assert_null(BodySettle.make())
