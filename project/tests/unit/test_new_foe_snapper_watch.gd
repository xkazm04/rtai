extends "res://tests/support/new_foe_snapper_case.gd"
## n39 foes: the snapper's watch. A roll begun near an armed jaw is bitten as it ends; a roll
## near a jaw that is re-cocking is free.


func test_it_watches_a_rivet_who_walks_and_does_him_nothing() -> void:
	_watch_only()
	var hp: float = arena.rivet.hp
	var at: Vector2 = arena.rivet.pos
	for i: int in 240:
		arena.rivet.pos = at + Vector2(0, sin(i * 0.05) * 0.2)
		_tick()
	assert_eq(arena.rivet.hp, hp)
	assert_eq(_brain().phase, NewFoeBrain.P_STALK)
	assert_true(_brain().armed(now), "jaw open, set")


func test_a_roll_near_the_armed_jaw_is_followed_and_bitten_as_it_ends() -> void:
	_watch_only()
	for i: int in 20:
		_tick()
	var hp: float = arena.rivet.hp
	_roll(13, Vector2(0, 0.05))
	assert_eq(_brain().phase, SnapperBrain.P_CATCH, "the jaw is after him")
	assert_eq(arena.rivet.hp, hp, "roll frames are roll frames")
	_until(SnapperBrain.P_HOLD, 6)
	assert_lt(arena.rivet.hp, hp, "bitten on the first ticks he can be hurt")
	var at: Vector2 = arena.rivet.pos
	arena.rivet.pos += Vector2(0.5, 0.5)
	_tick()
	assert_eq(arena.rivet.pos, at, "and held where he was bitten")
	_until(NewFoeBrain.P_RECOVER, row.ticks("hold_s") + 2)
	arena.rivet.pos += Vector2(0.5, 0.5)
	_tick()
	assert_ne(arena.rivet.pos, at, "it lets go by itself")
	assert_eq(_brain().until - _brain().began, row.ticks("recock_s"), "then it re-cocks")


func test_a_roll_outside_its_watch_is_left_alone() -> void:
	watching = true
	arena.rivet.pos = Vector2(row.num("watch_m") + 2.5, 0)
	for i: int in 5:
		_tick()
	_roll(13, Vector2(0, 0.2))
	assert_eq(_brain().phase, NewFoeBrain.P_STALK)


func test_a_roll_while_it_recocks_is_free() -> void:
	_until(SnapperBrain.P_WIND)
	for i: int in row.ticks("windup_s") - row.ticks("lock_s"):
		_tick()
	arena.rivet.pos += Vector2(0, 2.5)
	_until(NewFoeBrain.P_RECOVER, 60)
	assert_false(_brain().armed(now), "jaw shut")
	var hp: float = arena.rivet.hp
	_roll(13, Vector2(0, -0.2))
	for i: int in 10:
		_tick()
	assert_eq(_brain().phase, NewFoeBrain.P_RECOVER, "it is still winding the spring")
	assert_eq(arena.rivet.hp, hp)


func test_a_roll_through_its_strike_is_followed_to_the_rolls_end() -> void:
	_until(SnapperBrain.P_LUNGE)
	var hp: float = arena.rivet.hp
	_roll(13, Vector2(0, 0.2))
	assert_eq(arena.rivet.hp, hp)
	assert_eq(_brain().phase, SnapperBrain.P_CATCH, "the strike became the chase")
	_until(SnapperBrain.P_HOLD, 8)
	assert_lt(arena.rivet.hp, hp, "the reflex roll is the one wrong answer")


func test_a_roll_under_its_tell_is_caught_without_waiting_for_the_lock() -> void:
	_until(SnapperBrain.P_WIND)
	_tick()
	var hp: float = arena.rivet.hp
	arena.rivet.exposed = false
	_tick()
	assert_eq(_brain().phase, SnapperBrain.P_CATCH, "the coiled neck goes for the roll at once")
	for i: int in 12:
		arena.rivet.pos += Vector2(0, 0.2)
		_tick()
	arena.rivet.exposed = true
	_until(SnapperBrain.P_HOLD, 8)
	assert_lt(arena.rivet.hp, hp)
