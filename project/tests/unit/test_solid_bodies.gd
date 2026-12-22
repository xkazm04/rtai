extends GutTest
## --solid-n44 (SolidBodies): street enemies are solid to Rivet, and nothing pens him in.

const STEP: float = 6.75 / 60.0  # his walk
const SPRINT: float = 9.3 / 60.0
const TALL: Rect2 = Rect2(-20.0, 0.0, 40.0, 1.0)


func _arena(walled: bool = false) -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat")
	)
	arena.settle = BodySettle.new()
	arena.solid = SolidBodies.new()
	arena.walls = ArenaWalls.new()
	if walled:
		arena.walls.boxes.append(TALL)
		arena.walls.kinds.append("wall_high")
	return arena


func _foe(arena: CombatArena, at: Vector2, machine: bool = false) -> Fighter:
	var foe: Fighter = Fighter.make(Fighter.Kind.GUARD, 10 + arena.hostiles.size(), at, 1.0)
	foe.machine = machine
	arena.hostiles.append(foe)
	return foe


## One tick: Rivet asks for `move`, everybody is resolved, the walls have the last word.
func _tick(arena: CombatArena, move: Vector2) -> void:
	var from: Vector2 = arena.rivet.pos
	var clear: Callable = func(p: Vector2) -> Vector2:
		return BodySettle.step_of(arena.rivet.pos, p, arena.rivet.radius_m, arena.walls)
	arena.settle.begin(arena.hostiles)
	arena.rivet.pos = clear.call(from + move)
	@warning_ignore("return_value_discarded")
	ArenaBodies.resolve(arena, (arena.rivet.pos - from) / SimClock.TICK_DT, clear)
	arena.rivet.pos = clear.call(arena.rivet.pos)
	for foe: Fighter in arena.hostiles:
		foe.pos = arena.settle.place(foe, arena.walls)


func _deepest(arena: CombatArena) -> float:
	var deep: float = 0.0
	for foe: Fighter in arena.hostiles:
		var gap: float = foe.pos.distance_to(arena.rivet.pos)
		deep = maxf(deep, arena.solid.rules.reach(foe) - gap)
	return deep


func test_a_man_in_his_way_is_shouldered_aside_and_never_inside_him() -> void:
	var arena: CombatArena = _arena()
	var man: Fighter = _foe(arena, Vector2(2.0, 0.0))
	for i: int in 60:
		_tick(arena, Vector2(STEP, 0.0))
		assert_lt(_deepest(arena), 0.01, "tick %d" % i)
	assert_gt(arena.rivet.pos.x, 5.0, "he walks on")
	assert_lt(man.pos.x, 3.0, "not pushed along the street in front of him")
	assert_gt(absf(man.pos.y), 0.8, "out of his way")


func _after_a_lunge(swings: bool) -> float:
	var arena: CombatArena = _arena()
	var man: Fighter = _foe(arena, Vector2(1.1, 0.15))
	var read: RivetRead = RivetRead.new()
	read.swinging = swings
	arena.rivet.set_meta(RivetRead.META, read)
	for i: int in 16:
		_tick(arena, Vector2(0.6 / 16.0, 0.0))
	return Vector2.RIGHT.dot(arena.rivet.pos.direction_to(man.pos))


func test_a_swing_keeps_the_man_in_front_of_the_blade() -> void:
	assert_gt(_after_a_lunge(true), 0.95, "pushed straight back")
	assert_lt(_after_a_lunge(false), 0.92, "a walk shoulders him aside")


func test_a_robot_in_his_way_is_walked_round_and_does_not_move() -> void:
	var arena: CombatArena = _arena()
	var robot: Fighter = _foe(arena, Vector2(2.0, 0.0), true)
	for i: int in 60:
		_tick(arena, Vector2(STEP, 0.0))
		assert_lt(_deepest(arena), 0.01, "tick %d" % i)
	assert_eq(robot.pos, Vector2(2.0, 0.0))
	assert_gt(arena.rivet.pos.x, 3.5, "round it, the stick never let go")


func test_a_sprint_knocks_a_man_down_and_the_fallen_do_not_block() -> void:
	var arena: CombatArena = _arena()
	var man: Fighter = _foe(arena, Vector2(2.0, 0.0))
	man.swing_left = 12
	for i: int in 40:
		_tick(arena, Vector2(SPRINT, 0.0))
	assert_eq(arena.solid.tackles, 1)
	assert_gt(arena.areas.effect(man).down_ticks, 0, "down for the matrix's time")
	assert_eq(man.swing_left, 0, "his blow is over")
	assert_almost_eq(man.pos.x, 3.6, 0.1, "thrown the matrix's length")
	assert_almost_eq(arena.rivet.pos.x, 40.0 * SPRINT, 0.05, "and he runs on over him")


func test_a_rivet_who_stands_still_is_moved_by_nobody() -> void:
	for machine: bool in [false, true]:
		var arena: CombatArena = _arena()
		var foe: Fighter = _foe(arena, Vector2(2.0, 0.1), machine)
		for i: int in 40:
			foe.pos.x -= 3.0 / 60.0
			_tick(arena, Vector2.ZERO)
			assert_eq(arena.rivet.pos, Vector2.ZERO)
			assert_lt(_deepest(arena), 0.01)


func test_the_dead_and_a_boss_are_not_street_bodies() -> void:
	var arena: CombatArena = _arena()
	var dead: Fighter = _foe(arena, Vector2(0.5, 0.0))
	dead.hp = 0.0
	var boss: Fighter = _foe(arena, Vector2(0.0, -9.0))
	boss.brain_owned = true
	assert_false(SolidBodies.covers(boss))
	_tick(arena, Vector2(STEP, 0.0))
	assert_almost_eq(arena.rivet.pos.x, STEP, 0.0001)
	assert_eq(dead.pos, Vector2(0.5, 0.0))


## Six bodies shoulder to shoulder round him, a wall at his back.
func _ring(machine: bool) -> CombatArena:
	var arena: CombatArena = _arena(true)
	arena.rivet.pos = Vector2(0.0, -0.6)
	for i: int in 6:
		var foe: Fighter = _foe(arena, Vector2.ZERO, machine)
		var way: Vector2 = Vector2.from_angle(PI + PI * i / 5.0)
		foe.pos = arena.walls.push_out(
			arena.rivet.pos + way * arena.solid.rules.reach(foe), foe.radius_m
		)
	return arena


func test_a_ring_of_six_against_a_wall_is_walked_out_of_in_any_direction() -> void:
	for machine: bool in [false, true]:
		for turn: int in 7:
			var arena: CombatArena = _ring(machine)
			var way: Vector2 = Vector2.from_angle(PI + PI * turn / 6.0)
			var out_at: int = -1
			for i: int in 150:
				_tick(arena, way * STEP)
				assert_lt(arena.rivet.pos.y, -0.59, "never into the wall")
				if out_at < 0 and arena.rivet.pos.distance_to(Vector2(0.0, -0.6)) > 2.4:
					out_at = i
			assert_between(out_at, 0, 90, "robots %s, way %s" % [machine, way])


func test_a_roll_leaves_the_ring_at_once_and_never_ends_in_a_body() -> void:
	var motion: PlayerMotion = PlayerMotion.shipped()
	for turn: int in 7:
		var arena: CombatArena = _ring(true)
		var way: Vector2 = Vector2.from_angle(PI + PI * turn / 6.0)
		for i: int in motion.roll_ticks:
			arena.rivet.exposed = i < motion.iframe_from or i > motion.iframe_to
			var left: float = 1.0 - float(i) / motion.roll_ticks
			var next: float = 1.0 - float(i + 1) / motion.roll_ticks
			_tick(arena, way * motion.roll_m * (left * left - next * next))
		arena.rivet.exposed = true
		for i: int in 12:
			_tick(arena, Vector2.ZERO)
		assert_lt(_deepest(arena), 0.01, "way %s" % way)
		assert_gt(arena.rivet.pos.distance_to(Vector2(0.0, -0.6)), 1.9, "way %s" % way)


func test_two_bolted_turrets_side_by_side_are_walked_round() -> void:
	var arena: CombatArena = _arena()
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	for y: float in [-0.7, 0.6]:
		var turret: Fighter = _foe(arena, Vector2(2.0, y), true)
		arena.squad_ai.mounts.anchors[turret] = turret.pos
	for i: int in 150:
		_tick(arena, Vector2(STEP, 0.0))
		assert_lt(_deepest(arena), 0.01, "tick %d" % i)
	assert_eq(arena.hostiles[0].pos, Vector2(2.0, -0.7), "it is bolted down")
	assert_gt(arena.rivet.pos.x, 4.0, "the notch between them does not hold him")


func test_a_dash_cannot_jump_a_robot() -> void:
	var arena: CombatArena = _arena()
	var robot: Fighter = _foe(arena, Vector2(1.6, 0.0), true)
	for i: int in 4:
		_tick(arena, Vector2(0.8, 0.0))
		assert_lt(_deepest(arena), 0.01, "tick %d" % i)
	assert_eq(robot.pos, Vector2(1.6, 0.0))


func test_off_builds_nothing_and_a_ring_on_main_holds_him() -> void:
	assert_null(SolidBodies.make(), "the flag is off by default")
	var arena: CombatArena = _ring(true)
	arena.solid = null
	for foe: Fighter in arena.hostiles:
		foe.body_class = &"robot"
	for i: int in 150:
		_tick(arena, Vector2(-STEP, 0.0))
	assert_lt(arena.rivet.pos.distance_to(Vector2(0.0, -0.6)), 1.0, "what the lane is for")
