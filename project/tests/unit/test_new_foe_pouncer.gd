extends GutTest
## n39 foes: the pouncer's tell, leap, answers (sidestep, roll, guard, parry) and its rake.

const ID: StringName = NewFoes.POUNCER

var arena: CombatArena
var guard: PlayerGuard
var foe: Fighter
var row: NewFoeTable.Row = NewFoeTable.shipped().row(ID)
var now: int


func before_each() -> void:
	_open(false, [])


func _open(stance: bool, boxes: Array[Rect2]) -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.duel = Duel.make(true, false) if stance else null
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), boxes, null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	guard = PlayerGuard.new()
	arena.guard = guard
	DuelParry.arm(arena, guard)
	foe = arena.squad_ai.spawn_member(arena, Vector2.ZERO, ID)
	foe.pos = Vector2.ZERO
	foe.facing = Vector2.RIGHT
	arena.rivet.pos = Vector2(6, 0)
	arena.rivet.facing = Vector2.LEFT
	now = 0


func _tick(guard_up: bool = false) -> void:
	now += 1
	guard.step(guard_up, true)
	arena.step(now)


func _brain() -> PouncerBrain:
	return NewFoes.brain_for(arena, foe) as PouncerBrain


func _until(phase: int, limit: int = 600) -> void:
	for i: int in limit:
		_tick()
		if _brain().phase == phase:
			return
	fail_test("never reached phase %d" % phase)


## Steps through the crouch into the first tick of the leap.
func _to_leap() -> void:
	_until(PouncerBrain.P_CROUCH)
	_until(PouncerBrain.P_LEAP, row.ticks("crouch_s") + 2)


func test_the_crouch_is_a_planted_body_tell_and_the_leap_hurts_a_rivet_who_stands() -> void:
	_until(PouncerBrain.P_CROUCH)
	assert_eq(_brain().pose, NewFoeBrain.TELL_A)
	assert_eq(foe.swing_left, row.ticks("crouch_s"))
	var plant: Vector2 = foe.pos
	var hp: float = arena.rivet.hp
	for i: int in row.ticks("crouch_s") - 1:
		_tick()
		assert_eq(foe.pos, plant, "planted through the crouch")
		assert_eq(_brain().pose, NewFoeBrain.TELL_A)
	assert_eq(arena.rivet.hp, hp, "nothing lands during the tell")
	_until(NewFoeBrain.P_RECOVER, 60)
	assert_lt(arena.rivet.hp, hp, "the leap landed")
	assert_eq(_brain().until - _brain().began, row.ticks("land_hit_s"))


func test_a_sidestep_inside_the_lock_makes_it_skid_past_and_land_open() -> void:
	_until(PouncerBrain.P_CROUCH)
	for i: int in row.ticks("crouch_s") - row.ticks("lock_s"):
		_tick()
	var hp: float = arena.rivet.hp
	arena.rivet.pos += Vector2(0, 2.0)
	_until(NewFoeBrain.P_RECOVER, 80)
	assert_eq(arena.rivet.hp, hp, "the locked line missed him")
	assert_gt(foe.pos.x, 6.0, "it overshoots where he stood")
	assert_almost_eq(foe.pos.y, 0.0, 0.3, "along the locked line, not at him")
	assert_eq(_brain().until - _brain().began, row.ticks("land_miss_s"), "the long landing")
	var landed: Vector2 = foe.pos
	for i: int in row.ticks("land_miss_s") - 1:
		_tick()
		assert_eq(foe.pos, landed, "open and still for the whole landing")
		assert_eq(_brain().phase, NewFoeBrain.P_RECOVER)


func test_a_sidestep_before_the_lock_is_followed() -> void:
	_until(PouncerBrain.P_CROUCH)
	arena.rivet.pos = Vector2(5, 3)
	_tick()
	assert_almost_eq(
		_brain().aim.angle(), Vector2(5, 3).angle(), 0.05, "the aim tracks until the lock"
	)
	var hp: float = arena.rivet.hp
	_until(NewFoeBrain.P_RECOVER, 120)
	assert_lt(arena.rivet.hp, hp, "an early dodge does not save him")


func test_roll_frames_pass_through_the_leap() -> void:
	_to_leap()
	var hp: float = arena.rivet.hp
	arena.rivet.exposed = false
	_until(NewFoeBrain.P_RECOVER, 80)
	assert_eq(arena.rivet.hp, hp)
	assert_eq(_brain().until - _brain().began, row.ticks("land_miss_s"))


func test_a_raised_guard_bounces_it_into_a_shorter_window() -> void:
	_to_leap()
	var hp: float = arena.rivet.hp
	for i: int in 80:
		_tick(true)
		if _brain().phase == NewFoeBrain.P_RECOVER:
			break
	assert_eq(arena.rivet.hp, hp)
	assert_eq(guard.melee_blocks, 1)
	var cost: float = (guard.tuning.melee_drain + row.num("block_strain")) / guard.tuning.meter_max
	assert_almost_eq(guard.meter(), 1.0 - cost, 0.001, "the landing strains the guard: no turtling")
	assert_eq(_brain().until - _brain().began, row.ticks("land_block_s"))


func test_a_timed_parry_drops_it_for_the_long_stagger() -> void:
	_open(true, [])
	_to_leap()
	var hp: float = arena.rivet.hp
	for i: int in 80:
		_tick(foe.pos.distance_to(arena.rivet.pos) < 2.2)
		if _brain().phase != PouncerBrain.P_LEAP:
			break
	assert_eq(arena.rivet.hp, hp, "a parry takes the whole blow")
	assert_eq(_brain().phase, NewFoeBrain.P_STAGGER)
	assert_eq(_brain().pose, NewFoeBrain.STAGGER)
	assert_eq(_brain().until - _brain().began, row.ticks("parry_stagger_s"))
	var gap: float = foe.pos.distance_to(arena.rivet.pos)
	assert_gt(gap, 1.5, "thrown back off his arm, not left standing in him")
