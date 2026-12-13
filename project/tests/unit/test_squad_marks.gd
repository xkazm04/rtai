extends GutTest
## n39 --squad-tactics, round 2: the marks over a head (SquadMarksView): the order to fall back
## and the search.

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
	arena.squad_ai.pit.tactics = SquadTactics.new()
	arena.squad_ai.pit.bounds = Rect2(-40, -30, 80, 60)
	arena.rivet.pos = Vector2.ZERO
	arena.squad_ai.pit.rivet_pos = Vector2.ZERO
	return arena


func _member(arena: CombatArena, at: Vector2, id: StringName = &"patrol_cop") -> SquadMind:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, id)
	h.pos = at
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	mind.agent.pos = at
	mind.agent.sees = true
	arena.squad_ai.pit.agents.append(mind.agent)
	return mind


func _line(arena: CombatArena, n: int, id: StringName = &"patrol_cop") -> Array[SquadMind]:
	var out: Array[SquadMind] = []
	for i: int in n:
		out.append(_member(arena, Vector2(7.0, -3.0 + 2.0 * i), id))
	return out


func test_an_ordered_member_wears_the_mark_for_a_moment_and_a_searcher_until_found() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _line(arena, 3)
	var rally: SquadRally = pit.tactics.rally
	pit.tick = 50
	rally.note(pit, map, 0.5, 0)
	var id: int = cops[0].agent.id
	assert_true(SquadMarksView.ordered(rally, id, 50))
	assert_true(SquadMarksView.ordered(rally, id, 50 + SquadMarksView.SHOW_TICKS - 1))
	assert_false(SquadMarksView.ordered(rally, id, 50 + SquadMarksView.SHOW_TICKS))
	var h: Fighter = arena.hostiles[0]
	assert_false(SquadMarksView.searching(arena, h), "they see him")
	for mind: SquadMind in cops:
		mind.agent.sees = false
	pit.tactics.sight.note(pit)
	pit.tactics.sight.last = Vector2(3, 3)
	pit.tactics.sight.blind = SquadSight.LOST_TICKS + 1
	assert_true(SquadMarksView.searching(arena, h), "nobody has a line: the hook")
	cops[0].agent.sees = true
	assert_false(SquadMarksView.searching(arena, h), "this one found him")
