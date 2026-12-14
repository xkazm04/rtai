extends GutTest
## n40 --squad-n40: a Rivet who stands behind his raised guard is answered by men who run round
## to his back (SquadTurtle).

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -30, 80, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	arena.guard = PlayerGuard.new()
	arena.rivet = Fighter.make(Fighter.Kind.RIVET, 0, Vector2.ZERO, 100.0)
	arena.rivet.facing = Vector2.RIGHT
	var pit: EnemyPit = arena.squad_ai.pit
	pit.tactics = SquadTactics.new()
	pit.tactics.n40 = SquadN40.new()
	pit.bounds = Rect2(-40, -30, 80, 60)
	return arena


func _member(arena: CombatArena, at: Vector2) -> SquadMind:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, &"patrol_cop")
	h.pos = at
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	mind.agent.pos = at
	arena.squad_ai.minds[h.id] = mind
	arena.squad_ai.pit.agents.append(mind.agent)
	return mind


func _stand(arena: CombatArena, turtle: SquadTurtle, ticks: int) -> void:
	var pit: EnemyPit = arena.squad_ai.pit
	for i: int in ticks:
		pit.tick += 1
		turtle.note(arena, pit, func(_id: int) -> bool: return false)


func test_round_a_standing_guard_the_man_in_front_runs_round_to_his_back() -> void:
	var arena: CombatArena = _arena()
	_hold_guard(arena)
	var front: SquadMind = _member(arena, Vector2(10, 1))
	var behind: SquadMind = _member(arena, Vector2(-10, 0))
	var turtle: SquadTurtle = arena.squad_ai.pit.tactics.n40.turtle
	_stand(arena, turtle, SquadTurtle.STAND_TICKS)
	assert_true(turtle.runs.is_empty(), "not before he has stood")
	_stand(arena, turtle, 2)
	assert_true(turtle.runs.has(front.agent.id), "the man in front of the guard runs")
	assert_false(turtle.runs.has(behind.agent.id), "the man behind him stays")
	var v: Vector2 = turtle.order(front, arena.squad_ai.pit, map)
	assert_gt(v.y, 0.0, "round his own side (south), not through him")
	front.agent.pos = Vector2(-7.4, 5.0)
	@warning_ignore("return_value_discarded")
	turtle.order(front, arena.squad_ai.pit, map)
	assert_eq(turtle.arrived, 1, "at his back the run ends")


func test_a_rivet_who_moves_or_drops_the_guard_ends_the_runs() -> void:
	var arena: CombatArena = _arena()
	_hold_guard(arena)
	var front: SquadMind = _member(arena, Vector2(10, 1))
	var turtle: SquadTurtle = arena.squad_ai.pit.tactics.n40.turtle
	_stand(arena, turtle, SquadTurtle.STAND_TICKS + 2)
	assert_true(turtle.runs.has(front.agent.id))
	arena.squad_ai.pit.rivet_vel = Vector2(3, 0)
	_stand(arena, turtle, 1)
	assert_true(turtle.runs.is_empty())


func _hold_guard(arena: CombatArena) -> void:
	for i: int in 60:
		arena.guard.step(true, true)
	assert_true(arena.guard.up(), "the guard is up")
