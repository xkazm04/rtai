extends "res://tests/support/new_foe_snapper_case.gd"
## n39 foes: the snapper's told strike and the ways out of it.


func test_the_strike_is_a_planted_tell_and_a_step_off_the_line_makes_it_shut_on_air() -> void:
	_until(SnapperBrain.P_WIND)
	assert_eq(foe.swing_left, row.ticks("windup_s"))
	assert_eq(_brain().pose, NewFoeBrain.TELL_A)
	var plant: Vector2 = foe.pos
	for i: int in row.ticks("windup_s") - row.ticks("lock_s"):
		_tick()
	assert_eq(foe.pos, plant, "planted through the tell")
	var hp: float = arena.rivet.hp
	arena.rivet.pos += Vector2(0, 2.0)
	_until(NewFoeBrain.P_RECOVER, 60)
	assert_eq(arena.rivet.hp, hp)
	assert_false(_brain().jaw_out)
	assert_gte(_brain().cooldown_until, _brain().until, "disarmed until the spring is wound")


func test_the_strike_bites_and_holds_a_rivet_who_stands() -> void:
	var hp: float = arena.rivet.hp
	_until(SnapperBrain.P_HOLD)
	assert_lt(arena.rivet.hp, hp)
	assert_true(_brain().holding)
	assert_eq(_brain().pose, NewFoeBrain.STRIKE_B, "braced, hauling with its teeth")


func test_a_raised_guard_saves_the_hp_and_is_held_all_the_same() -> void:
	var hp: float = arena.rivet.hp
	_until(SnapperBrain.P_HOLD, 600, true)
	assert_eq(arena.rivet.hp, hp, "the guard took the bite")
	assert_gt(guard.melee_blocks, 0)
	var at: Vector2 = arena.rivet.pos
	arena.rivet.pos += Vector2(0.5, 0)
	_tick(true)
	assert_eq(arena.rivet.pos, at, "but the jaw is shut on his arm: turtling is answered")


func test_a_timed_parry_shuts_it_on_the_guard_and_staggers_it() -> void:
	_open(true)
	_until(SnapperBrain.P_LUNGE)
	var hp: float = arena.rivet.hp
	for i: int in 40:
		_tick(_brain().jaw_at.distance_to(arena.rivet.pos) < 1.6)
		if _brain().phase != SnapperBrain.P_LUNGE:
			break
	assert_eq(_brain().phase, NewFoeBrain.P_STAGGER)
	assert_eq(arena.rivet.hp, hp)
	assert_eq(_brain().until - _brain().began, row.ticks("parry_stagger_s"))
	assert_false(_brain().jaw_out)


func test_a_hit_on_the_snapper_makes_it_let_go() -> void:
	_until(SnapperBrain.P_HOLD)
	_tick()
	arena.hit_dir = Vector2.LEFT
	arena.damage(foe, 0.5, arena.rivet.id, &"pistol", &"shot")
	_tick()
	assert_false(_brain().holding)
	assert_eq(_brain().phase, NewFoeBrain.P_STAGGER)
	var at: Vector2 = arena.rivet.pos
	arena.rivet.pos += Vector2(0.4, 0)
	_tick()
	assert_ne(arena.rivet.pos, at, "he is free")


func test_a_rivet_who_walks_into_the_coil_is_told_the_blow_is_nearer() -> void:
	_until(SnapperBrain.P_WIND)
	_tick()
	var booked: int = _brain().lands_at
	arena.rivet.pos = Vector2(1.2, 0)
	_tick()
	assert_lt(_brain().lands_at, booked, "the arrival follows him in, not a stale tick")
	var cue: FoeReaderCue = FoeReaderCue.of(_brain(), foe, now)
	assert_eq(cue.kind, FoeReaderCue.COIL, "before the lock the coil is what a person sees")
