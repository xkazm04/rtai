extends GutTest
## n39 --squad-tactics: the answer to a parry (SquadParry).

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	arena.squad_ai.pit.tactics = SquadTactics.new()
	arena.guard = PlayerGuard.new()
	arena.rivet.pos = Vector2.ZERO
	arena.rivet.facing = Vector2.RIGHT
	arena.squad_ai.pit.rivet_pos = Vector2.ZERO
	return arena


func _raise(arena: CombatArena) -> void:
	arena.guard.step(true, true)
	assert_true(arena.guard.up(), "the guard is up")


func _foe(arena: CombatArena, at: Vector2, id: StringName = &"patrol_cop") -> EnemyAgent:
	var e: EnemyAgent = arena.squad_ai.pit.spawn(id, at)
	e.sees = true
	e.enter(EnemyAgent.State.ENGAGE)
	return e


func test_nobody_is_wary_before_a_parry_even_with_the_guard_up() -> void:
	var arena: CombatArena = _arena()
	var parry: SquadParry = arena.squad_ai.pit.tactics.parry
	var front: EnemyAgent = _foe(arena, Vector2(8, 0))
	_raise(arena)
	parry.note(arena)
	assert_false(parry.wary(front, arena.squad_ai.pit))
	assert_true(arena.squad_ai.pit.tactics.may_fire(front, arena.squad_ai.pit))


func test_a_deflect_makes_the_members_in_the_arc_hold_fire_and_step_out() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var parry: SquadParry = pit.tactics.parry
	var front: EnemyAgent = _foe(arena, Vector2(8, 0.5))
	var behind: EnemyAgent = _foe(arena, Vector2(-8, 0))
	_raise(arena)
	arena.guard.deflects += 1
	arena.tick = 100
	parry.note(arena)
	assert_true(parry.wary(front, pit))
	assert_false(parry.wary(behind, pit), "outside the arc: carries on")
	assert_false(pit.tactics.may_fire(front, pit))
	assert_true(pit.tactics.may_fire(behind, pit))
	var step: Vector2 = parry.sidestep(front, pit)
	assert_gt(step.y, 0.0, "it stands at +y of the guard's axis: out by the +y edge")
	assert_almost_eq(step.length(), front.arch.speed_mps, 0.001)
	assert_eq(parry.sidestep(behind, pit), Vector2.ZERO)


func test_the_hold_ends_after_its_ticks_or_when_the_guard_drops() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var parry: SquadParry = pit.tactics.parry
	var front: EnemyAgent = _foe(arena, Vector2(8, 0))
	_raise(arena)
	arena.guard.melee_blocks += 1
	arena.tick = 100
	parry.note(arena)
	assert_true(parry.wary(front, pit))
	arena.tick = 100 + SquadParry.HOLD_TICKS
	parry.note(arena)
	assert_false(parry.wary(front, pit), "the hold ran out")
	arena.guard.melee_blocks += 1
	parry.note(arena)
	assert_true(parry.wary(front, pit))
	arena.guard.lower()
	arena.tick += 1
	parry.note(arena)
	assert_false(parry.wary(front, pit), "the guard is down")


func test_a_wary_baton_does_not_start_the_same_swing() -> void:
	var arena: CombatArena = _arena()
	var squad: ArenaSquad = arena.squad_ai
	var g: Fighter = squad.spawn_member(arena, Vector2(1.0, 0.0), &"riot_cop")
	g.pos = Vector2(1.0, 0.0)
	var mind: SquadMind = squad.mind_for(g)
	mind.agent.pos = g.pos
	mind.agent.sees = true
	mind.agent.token = true
	mind.agent.cooldown = 0
	_raise(arena)
	arena.guard.melee_blocks += 1
	arena.tick = 50
	squad.pit.tactics.parry.note(arena)
	mind.swing(g, arena, map)
	assert_eq(g.swing_left, 0, "no new swing into the guard that just blocked")
	arena.guard.lower()
	arena.tick = 51
	squad.pit.tactics.parry.note(arena)
	mind.swing(g, arena, map)
	assert_gt(g.swing_left, 0, "the guard is down: it swings")
