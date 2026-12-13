extends GutTest
## n39 --squad-tactics, round 3: the line a fallback formed comes on as a line (SquadPush): its
## centre walks at Rivet, each member keeps its place on it and walks gun up, it ends near him.

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -30, 80, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _pit_with(arena: CombatArena, n: int) -> Array[SquadMind]:
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	var pit: EnemyPit = arena.squad_ai.pit
	pit.tactics = SquadTactics.new()
	pit.bounds = Rect2(-40, -30, 80, 60)
	pit.rivet_pos = Vector2.ZERO
	var out: Array[SquadMind] = []
	for i: int in n:
		var at: Vector2 = Vector2(13.0, -1.4 + 1.4 * i)
		var h: Fighter = arena.squad_ai.spawn_member(arena, at, &"patrol_cop")
		h.pos = at
		var mind: SquadMind = arena.squad_ai.mind_for(h)
		mind.agent.pos = at
		mind.agent.sees = true
		pit.agents.append(mind.agent)
		out.append(mind)
	return out


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	return CombatArena.new(CombatTuning.shipped(), Events, rng)


func _places(cops: Array[SquadMind]) -> Dictionary[int, Vector2]:
	var out: Dictionary[int, Vector2] = {}
	for mind: SquadMind in cops:
		out[mind.agent.id] = mind.agent.pos
	return out


func test_the_line_walks_at_rivet_and_keeps_its_order() -> void:
	var arena: CombatArena = _arena()
	var cops: Array[SquadMind] = _pit_with(arena, 3)
	var pit: EnemyPit = arena.squad_ai.pit
	var push: SquadPush = SquadPush.new()
	push.start(_places(cops), Vector2(13, 0), pit)
	assert_true(push.active())
	assert_eq(push.calls, 1)
	var before: Array[float] = []
	for mind: SquadMind in cops:
		before.append(push.place(mind.agent.id).y)
	for tick: int in SimClock.TICK_RATE + SquadCall.SIGNAL_TICKS:  # round 4: the call first
		pit.tick = tick
		push.note(pit)
	assert_almost_eq(push.centre.x, 13.0 - SquadPush.PACE_MPS, 0.05, "a walk, not a run")
	for k: int in cops.size():
		assert_almost_eq(push.place(cops[k].agent.id).y, before[k], 0.01, "each keeps its place")
	var v: Vector2 = push.velocity(cops[1], map)
	assert_lt(v.x, 0.0, "it walks at him")
	assert_lte(v.length(), cops[1].agent.arch.speed_mps + 0.001)
	assert_eq(cops[1].agent.state, EnemyAgent.State.ENGAGE, "gun up, it may fire as it walks")


func test_it_ends_near_him_or_when_too_few_are_left() -> void:
	var arena: CombatArena = _arena()
	var cops: Array[SquadMind] = _pit_with(arena, 3)
	var pit: EnemyPit = arena.squad_ai.pit
	var push: SquadPush = SquadPush.new()
	push.start(_places(cops), Vector2(13, 0), pit)
	pit.rivet_pos = Vector2(13.0 - SquadPush.STOP_M + 0.5, 0)
	push.note(pit)
	assert_false(push.active(), "close enough: the brains carry on")
	assert_eq(push.velocity(cops[0], map), Vector2.INF)
	pit.rivet_pos = Vector2.ZERO
	push.start(_places(cops), Vector2(13, 0), pit)
	@warning_ignore("return_value_discarded")
	pit.agents.resize(1)
	push.note(pit)
	assert_false(push.active(), "one man is not a line")


func test_a_rally_released_from_its_hold_pushes_and_its_members_take_no_slot() -> void:
	var arena: CombatArena = _arena()
	var cops: Array[SquadMind] = _pit_with(arena, 3)
	var pit: EnemyPit = arena.squad_ai.pit
	var rally: SquadRally = pit.tactics.rally
	for mind: SquadMind in cops:
		mind.agent.pos = Vector2(7.0, mind.agent.pos.y)
	pit.tick = 100
	rally.note(pit, map, 0.5, 0)
	for mind: SquadMind in cops:
		mind.agent.pos = rally.place(mind.agent.id)
	pit.tick = 101
	rally.note(pit, map, 0.5, 0)
	pit.tick = 101 + SquadRally.HOLD_TICKS
	rally.note(pit, map, 0.5, 0)
	assert_true(rally.push.active())
	for mind: SquadMind in cops:
		assert_true(pit.tactics.busy(mind.agent.id), "on the line, not at a slot")
		assert_true(SquadMarksView.pushing(rally.push, mind.agent.id, pit.tick))
	var pushes: int = pit.tactics.counts()["pushes"]
	assert_eq(pushes, 1)


func test_a_fallback_that_timed_out_does_not_push() -> void:
	var arena: CombatArena = _arena()
	var cops: Array[SquadMind] = _pit_with(arena, 3)
	var pit: EnemyPit = arena.squad_ai.pit
	var rally: SquadRally = SquadRally.new()
	for mind: SquadMind in cops:
		mind.agent.pos = Vector2(7.0, mind.agent.pos.y)
	pit.tick = 10
	rally.note(pit, map, 0.5, 0)
	pit.tick = 10 + SquadRally.MAX_TICKS + SquadCall.SIGNAL_TICKS
	rally.note(pit, map, 0.5, 0)
	assert_false(rally.active())
	assert_false(rally.push.active(), "they never stood as a line")


func test_one_straggler_does_not_stop_the_line_from_forming_and_coming_on() -> void:
	var arena: CombatArena = _arena()
	var cops: Array[SquadMind] = _pit_with(arena, 3)
	var pit: EnemyPit = arena.squad_ai.pit
	var rally: SquadRally = SquadRally.new()
	for mind: SquadMind in cops:
		mind.agent.pos = Vector2(7.0, mind.agent.pos.y)
	pit.tick = 10
	rally.note(pit, map, 0.5, 0)
	for k: int in 2:
		cops[k].agent.pos = rally.place(cops[k].agent.id)
	pit.tick = 11
	rally.note(pit, map, 0.5, 0)
	pit.tick = 11 + SquadRally.HOLD_TICKS
	rally.note(pit, map, 0.5, 0)
	assert_false(rally.active())
	assert_true(rally.push.active(), "two of three on the line: it comes on")
	assert_true(rally.push.has(cops[2].agent.id), "the straggler walks with it")
