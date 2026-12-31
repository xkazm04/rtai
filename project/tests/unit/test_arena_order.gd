extends GutTest
## n45 king-behind: who is painted over whom among a boss fight's cars and bodies (ArenaOrder).

const SEDAN: Vector2 = Vector2(2.3, 0.95)
const THRONE: Vector2 = Vector2(3.3, 1.25)
const KING: int = 9000


func _car(at: Vector2, head: Vector2 = Vector2.RIGHT) -> ArenaOrder.Thing:
	return ArenaOrder.thing(1, at, head, SEDAN, 1.6)


func _king(at: Vector2, head: Vector2 = Vector2.RIGHT) -> ArenaOrder.Thing:
	return ArenaOrder.thing(KING, at, head, THRONE, 5.5)


func _man(id: int, at: Vector2) -> ArenaOrder.Thing:
	return ArenaOrder.thing(id, at, Vector2.RIGHT, Vector2(0.35, 0.35), 2.7)


func _solved(
	push: bool, cars: Array, heavies: Array, bodies: Array[ArenaOrder.Thing] = []
) -> ArenaOrder:
	var o: ArenaOrder = ArenaOrder.new()
	o.cars.assign(cars)
	o.heavies.assign(heavies)
	o.bodies = bodies
	o.solve(push)
	return o


func test_the_king_far_before_a_sedan_puts_it_under_him() -> void:
	var head: Vector2 = Vector2.from_angle(0.8)
	assert_true(_solved(true, [_car(Vector2.ZERO)], [_king(Vector2(1.5, 4.6), head)]).low[0])


func test_the_old_box_misses_him_there() -> void:
	var front: VehicleFront = VehicleFront.new()
	front.add(Vector2(1.5, 4.6))
	assert_false(front.blocks(Vector2.ZERO), "why the sedan was painted over his face")


func test_the_king_behind_a_sedan_leaves_it_over_him() -> void:
	assert_false(_solved(true, [_car(Vector2(0.0, 3.0))], [_king(Vector2.ZERO)]).low[0])


func test_rivet_behind_the_sedan_goes_under_it_with_the_king_before_it() -> void:
	var men: Array[ArenaOrder.Thing] = [_man(1, Vector2(0.0, -1.6))]
	var o: ArenaOrder = _solved(true, [_car(Vector2.ZERO)], [_king(Vector2(0.0, 3.0))], men)
	assert_true(o.low[0])
	assert_eq(o.step[1], -1)


func test_rivet_before_the_sedan_is_lifted_over_it_with_the_king_behind() -> void:
	var men: Array[ArenaOrder.Thing] = [_man(1, Vector2(0.0, 4.6)), _man(2, Vector2(0.3, 5.4))]
	var o: ArenaOrder = _solved(true, [_car(Vector2(0.0, 3.0))], [_king(Vector2.ZERO)], men)
	assert_false(o.low[0])
	assert_eq(o.step[1], 1)
	assert_eq(o.step[2], 1, "the man before him is not covered by him")


func test_a_boss_with_a_floor_of_his_own_is_lifted_when_rivet_stands_behind_the_car() -> void:
	var servo: ArenaOrder.Thing = ArenaOrder.thing(
		KING, Vector2(0.0, 2.5), Vector2.RIGHT, Vector2(1.5, 1.5), 4.0
	)
	var men: Array[ArenaOrder.Thing] = [_man(1, Vector2(0.0, -1.6))]
	var o: ArenaOrder = _solved(false, [_car(Vector2.ZERO)], [servo], men)
	assert_false(o.low[0], "the car stays over Rivet")
	assert_eq(o.step[KING], 1)
	assert_eq(o.step[1], 0)


func test_nearer_follows_the_outline_of_a_turned_car() -> void:
	var car: ArenaOrder.Thing = _king(Vector2.ZERO, Vector2(1.0, 1.0))
	assert_true(ArenaOrder.nearer(_man(1, Vector2(-2.5, -0.2)), car), "south-west of its flank")
	assert_false(ArenaOrder.nearer(_man(1, Vector2(2.5, 0.2)), car), "north-east of it")


func test_nobody_near_leaves_the_car_over_the_actors() -> void:
	var o: ArenaOrder = _solved(false, [_car(Vector2.ZERO)], [], [_man(1, Vector2(9.0, 0.0))])
	assert_false(o.low[0])
	assert_eq(o.step[1], 0)
	assert_eq(o.car_at(Vector2(0.2, 0.0)), 0)
	assert_eq(o.car_at(Vector2(5.0, 0.0)), -1)
