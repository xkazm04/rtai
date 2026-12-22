extends GutTest
## n43 run: where a broken man runs to, and whom a bot goes for.

const ROAD: Rect2 = Rect2(0.0, -6.0, 80.0, 12.0)


func _foe(id: int, x: float) -> Fighter:
	var foe: Fighter = Fighter.new()
	foe.id = id
	foe.pos = Vector2(x, 2.0)
	return foe


func test_he_runs_away_from_rivet_and_keeps_his_exit() -> void:
	var orders: RouteOrders = RouteOrders.new()
	orders.break_off(_foe(1, 45.0), 10, 40.0, ROAD)
	orders.break_off(_foe(2, 35.0), 10, 40.0, ROAD)
	assert_almost_eq(orders.exits[1].x, ROAD.end.x, 2.0)
	assert_almost_eq(orders.exits[2].x, ROAD.position.x, 2.0)
	orders.break_off(_foe(1, 20.0), 90, 40.0, ROAD)
	assert_almost_eq(orders.exits[1].x, ROAD.end.x, 2.0, "he does not turn back")
	assert_eq(orders.runners[1], 10)


func test_an_exit_in_the_picture_sends_him_the_long_way() -> void:
	var orders: RouteOrders = RouteOrders.new()
	orders.break_off(_foe(1, 70.0), 10, 66.0, ROAD)
	assert_almost_eq(orders.exits[1].x, ROAD.position.x, 2.0)


func test_a_caller_who_breaks_has_no_post() -> void:
	var orders: RouteOrders = RouteOrders.new()
	orders.posts[1] = Vector2(60, 0)
	orders.break_off(_foe(1, 60.0), 10, 40.0, ROAD)
	assert_true(orders.posts.is_empty())
	orders.clear()
	assert_true(orders.runners.is_empty())
	assert_true(orders.exits.is_empty())
