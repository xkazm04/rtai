extends GutTest
## n45 who-nearer: a boss and the standing pieces (WhoNearer).

const KING: int = 9000


func after_each() -> void:
	WhoNearer.pinned = -1


func _crates(at: Vector2) -> ArenaOrder.Thing:
	return ArenaOrder.thing(-1, at, Vector2.RIGHT, Vector2(0.8, 0.8), 1.2)


func _king(at: Vector2) -> ArenaOrder.Thing:
	return ArenaOrder.thing(KING, at, Vector2.DOWN, Vector2(3.3, 1.25), 5.5)


func test_the_switch_is_off_until_asked_for() -> void:
	assert_false(WhoNearer.on())
	WhoNearer.pinned = 1
	assert_true(WhoNearer.on())


func test_a_boss_is_as_wide_as_his_arms_for_a_piece() -> void:
	var torque: ArenaOrder.Thing = ArenaOrder.thing(
		KING, Vector2.ZERO, Vector2.RIGHT, Vector2(0.4, 0.4), 4.0
	)
	var crates: ArenaOrder.Thing = _crates(Vector2(2.0, 0.0))
	assert_false(torque.box.intersects(crates.box), "his feet alone do not reach it")
	assert_true(WhoNearer.meets(torque, crates))
	assert_false(WhoNearer.meets(torque, _crates(Vector2(4.0, 0.0))))


func test_the_crates_know_which_side_his_car_is_on() -> void:
	var crates: ArenaOrder.Thing = _crates(Vector2.ZERO)
	assert_true(ArenaOrder.nearer(_king(Vector2(0.0, 4.4)), crates), "before them")
	assert_false(ArenaOrder.nearer(_king(Vector2(0.0, -4.4)), crates), "behind them")


func test_one_who_stands_beside_the_crates_is_not_behind_them() -> void:
	var half: Vector2 = Vector2(1.5, 1.5)
	var servo: ArenaOrder.Thing = ArenaOrder.thing(
		KING, Vector2(2.4, -0.6), Vector2.RIGHT, half, 4.0
	)
	assert_false(WhoNearer.is_behind(servo, _crates(Vector2.ZERO)), "beside")
	assert_true(WhoNearer.is_behind(_king(Vector2(0.0, -4.4)), _crates(Vector2.ZERO)))
	assert_false(WhoNearer.is_behind(_king(Vector2(0.0, 4.4)), _crates(Vector2.ZERO)))


func test_a_thing_moved_twice_goes_back_to_where_it_was() -> void:
	var order: WhoNearer = autofree(WhoNearer.new())
	var view: Node2D = autofree(Node2D.new())
	view.z_index = 100
	order._give(view, ArenaDepth.LIFT_Z)
	order._give(view, 100)
	assert_eq(view.z_index, 301)
	order._put_back()
	assert_eq(view.z_index, 100)
