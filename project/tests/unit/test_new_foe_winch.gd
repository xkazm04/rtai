extends GutTest
## n39 foes: the winch's throw, the reel, the punch, and every way out of them.

const ID: StringName = NewFoes.WINCH

var arena: CombatArena
var guard: PlayerGuard
var foe: Fighter
var row: NewFoeTable.Row = NewFoeTable.shipped().row(ID)
var now: int


func before_each() -> void:
	_open(false)


func _open(stance: bool) -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.duel = Duel.make(true, false) if stance else null
	var boxes: Array[Rect2] = []
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), boxes, null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	guard = PlayerGuard.new()
	arena.guard = guard
	DuelParry.arm(arena, guard)
	foe = arena.squad_ai.spawn_member(arena, Vector2.ZERO, ID)
	foe.pos = Vector2.ZERO
	foe.facing = Vector2.RIGHT
	arena.rivet.pos = Vector2(7, 0)
	arena.rivet.facing = Vector2.LEFT
	now = 0


func _tick(guard_up: bool = false) -> void:
	now += 1
	guard.step(guard_up, true)
	arena.step(now)


func _brain() -> WinchBrain:
	return NewFoes.brain_for(arena, foe) as WinchBrain


func _until(phase: int, limit: int = 600, guard_up: bool = false) -> void:
	for i: int in limit:
		_tick(guard_up)
		if _brain().phase == phase:
			return
	fail_test("never reached phase %d" % phase)


func test_the_windup_is_planted_and_the_hook_reels_a_standing_rivet_into_the_punch() -> void:
	_until(WinchBrain.P_WINDUP)
	assert_eq(_brain().pose, NewFoeBrain.TELL_A)
	var plant: Vector2 = foe.pos
	for i: int in row.ticks("windup_s") - 1:
		_tick()
		assert_eq(foe.pos, plant)
		assert_false(_brain().hook_out, "the hook stays on the arm through the tell")
	_until(WinchBrain.P_REEL, 40)
	assert_true(_brain().latched)
	var hp: float = arena.rivet.hp
	var dist: float = foe.pos.distance_to(arena.rivet.pos)
	_tick()
	assert_lt(foe.pos.distance_to(arena.rivet.pos), dist, "he is dragged toward the winch")
	assert_eq(arena.rivet.hp, hp, "the hook itself costs no hp")
	_until(WinchBrain.P_PUNCH, 140)
	assert_almost_eq(foe.pos.distance_to(arena.rivet.pos), row.num("reel_stop_m"), 0.2)
	assert_false(_brain().hook_out, "the cable lets go for the punch's tell")
	assert_eq(_brain().pose, NewFoeBrain.TELL_B)
	_until(NewFoeBrain.P_RECOVER, row.ticks("haul_tell_s") + 2)
	var full: float = arena.squad_ai.pit.roster.archetype(ID).production_damage
	assert_almost_eq(hp - arena.rivet.hp, full, 0.01, "the punch after a reel is the full blow")
	assert_gt(full, row.num("punch_damage") * 2.0, "and it hurts more than the rush's answer")


func test_a_sidestep_inside_the_lock_leaves_it_reeling_the_cable_in() -> void:
	_until(WinchBrain.P_WINDUP)
	for i: int in row.ticks("windup_s") - row.ticks("lock_s"):
		_tick()
	arena.rivet.pos += Vector2(0, 2.0)
	_until(WinchBrain.P_RETRACT, 60)
	assert_false(_brain().latched)
	var plant: Vector2 = foe.pos
	for i: int in row.ticks("retract_s") - 1:
		_tick()
		assert_eq(foe.pos, plant, "it stands open while the cable comes home")
		assert_true(_brain().hook_out)
	_tick()
	assert_false(_brain().hook_out)
	assert_gt(_brain().cooldown_until, now, "and waits before the next throw")


func test_roll_frames_let_the_hook_through() -> void:
	_until(WinchBrain.P_THROW)
	arena.rivet.exposed = false
	_until(WinchBrain.P_RETRACT, 60)
	assert_false(_brain().latched)
	assert_almost_eq(arena.rivet.pos.x, 7.0, 0.001)


func test_a_raised_guard_does_not_stop_the_hook() -> void:
	_until(WinchBrain.P_THROW)
	_until(WinchBrain.P_REEL, 40, true)
	assert_true(_brain().latched, "turtling is answered by the hook itself")
	assert_eq(guard.melee_blocks, 0)


func test_a_timed_parry_turns_the_hook_and_opens_the_winch() -> void:
	_open(true)
	_until(WinchBrain.P_THROW)
	for i: int in 40:
		_tick(_brain().hook_at.distance_to(arena.rivet.pos) < 1.6)
		if _brain().phase != WinchBrain.P_THROW:
			break
	assert_eq(_brain().phase, NewFoeBrain.P_STAGGER)
	assert_false(_brain().hook_out)
	assert_eq(_brain().until - _brain().began, row.ticks("parry_stagger_s"))
	assert_almost_eq(arena.rivet.pos.x, 7.0, 0.001, "never dragged")


func test_a_hit_on_the_winch_cuts_the_cable() -> void:
	_until(WinchBrain.P_REEL)
	_tick()
	arena.hit_dir = Vector2.LEFT
	arena.damage(foe, 0.5, arena.rivet.id, &"pistol", &"shot")
	_tick()
	assert_false(_brain().latched)
	assert_eq(_brain().phase, NewFoeBrain.P_STAGGER)
	assert_eq(_brain().until - _brain().began, row.ticks("cut_stagger_s"))
	var at: Vector2 = arena.rivet.pos
	_tick()
	assert_eq(arena.rivet.pos, at, "the drag stops with the cable")


func test_a_roll_slips_the_reel() -> void:
	_until(WinchBrain.P_REEL)
	arena.rivet.exposed = false
	_tick()
	assert_eq(_brain().phase, WinchBrain.P_RETRACT)
	assert_false(_brain().latched)


func test_a_rush_meets_a_told_punch_that_knocks_him_back() -> void:
	arena.rivet.pos = Vector2(1.8, 0)
	_until(WinchBrain.P_PUNCH)
	assert_eq(foe.swing_left, row.ticks("punch_tell_s"))
	var hp: float = arena.rivet.hp
	_until(NewFoeBrain.P_RECOVER, row.ticks("punch_tell_s") + 2)
	assert_almost_eq(hp - arena.rivet.hp, row.num("punch_damage"), 0.01, "a close answer's cost")
	assert_gt(arena.rivet.pos.x, 1.8 + 1.0, "knocked back out of reach")
	assert_eq(_brain().pose, NewFoeBrain.STRIKE_B)


func test_a_parried_punch_staggers_the_winch() -> void:
	_open(true)
	arena.rivet.pos = Vector2(1.8, 0)
	_until(WinchBrain.P_PUNCH)
	var hp: float = arena.rivet.hp
	for i: int in row.ticks("punch_tell_s") + 2:
		_tick(_brain().until - now <= 3)
		if _brain().phase != WinchBrain.P_PUNCH:
			break
	assert_eq(arena.rivet.hp, hp)
	assert_eq(_brain().phase, NewFoeBrain.P_STAGGER)
	assert_almost_eq(arena.rivet.pos.x, 1.8, 0.001, "a parried punch does not shove him")


func test_a_held_guard_does_not_stop_the_punch_that_follows_a_reel() -> void:
	_until(WinchBrain.P_THROW)
	_until(WinchBrain.P_PUNCH, 200, true)
	var hp: float = arena.rivet.hp
	for i: int in row.ticks("haul_tell_s") + 2:
		_tick(true)
		if _brain().phase != WinchBrain.P_PUNCH:
			break
	assert_lt(arena.rivet.hp, hp, "the hook had his guard arm")
	assert_eq(guard.melee_blocks, 0)


func test_a_held_guard_blocks_the_punch_a_rush_meets() -> void:
	arena.rivet.pos = Vector2(1.8, 0)
	_until(WinchBrain.P_PUNCH, 600, true)
	var hp: float = arena.rivet.hp
	for i: int in row.ticks("punch_tell_s") + 2:
		_tick(true)
		if _brain().phase != WinchBrain.P_PUNCH:
			break
	assert_eq(arena.rivet.hp, hp)
	assert_eq(guard.melee_blocks, 1)
