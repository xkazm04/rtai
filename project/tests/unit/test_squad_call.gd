extends GutTest
## n39 --squad-tactics, round 4: the fallback's tell (SquadCall) and who is ordered (SquadPick).
## One cop calls the order: he stands, turns his back on Rivet, holds fire and shouts; the line
## moves only after the call. The man Rivet is on is not ordered back unless a mate covers him.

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


func _member(arena: CombatArena, at: Vector2) -> SquadMind:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, &"patrol_cop")
	h.pos = at
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	mind.agent.pos = at
	mind.agent.sees = true
	mind.agent.facing = Vector2.LEFT
	arena.squad_ai.pit.agents.append(mind.agent)
	return mind


func _three(arena: CombatArena) -> Array[SquadMind]:
	return [
		_member(arena, Vector2(6, -2)), _member(arena, Vector2(9, 0)), _member(arena, Vector2(6, 2))
	]


func test_the_farthest_man_calls_it_stands_turned_away_and_holds_fire() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _three(arena)
	var rally: SquadRally = pit.tactics.rally
	rally.note(pit, map, 0.5, 0)
	assert_true(rally.active())
	assert_eq(rally.call.caller, cops[1].agent.id, "the man farthest from Rivet")
	var calls: int = pit.tactics.counts()["calls"]
	assert_eq(calls, 1)
	var caller: SquadMind = cops[1]
	for _k: int in SquadCall.SIGNAL_TICKS - 1:
		assert_eq(rally.velocity(caller, map), Vector2.ZERO, "he plants his feet")
	assert_gt(caller.agent.facing.x, 0.5, "turned toward the way back, his back to Rivet")
	assert_false(pit.tactics.may_fire(caller.agent, pit), "no round while he calls")
	assert_true(pit.tactics.may_fire(cops[0].agent, pit), "his mates still fight")
	assert_eq(rally.velocity(cops[0], map), Vector2.INF, "the line has not moved yet")
	pit.tick = SquadCall.SIGNAL_TICKS
	rally.note(pit, map, 0.5, 0)
	assert_ne(rally.velocity(cops[0], map), Vector2.INF, "after the call they go")
	assert_ne(rally.velocity(caller, map), Vector2.ZERO, "and so does he")
	assert_true(pit.tactics.may_fire(caller.agent, pit))


func test_the_push_opens_with_a_call_and_the_line_waits_for_it() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = []
	for y: float in [-1.4, 0.0, 1.4]:
		cops.append(_member(arena, Vector2(13, y)))
	var places: Dictionary[int, Vector2] = {}
	for mind: SquadMind in cops:
		places[mind.agent.id] = mind.agent.pos
	var push: SquadPush = pit.tactics.rally.push
	push.start(places, Vector2(13, 0), pit)
	assert_eq(push.call.caller, cops[0].agent.id, "a man at the end of the line")
	for tick: int in SquadCall.SIGNAL_TICKS:
		pit.tick = tick
		push.note(pit)
	assert_almost_eq(push.centre.x, 13.0, 0.001, "the line waits for the call")
	assert_eq(push.velocity(cops[0], map), Vector2.ZERO)
	pit.tick = SquadCall.SIGNAL_TICKS
	push.note(pit)
	assert_lt(push.centre.x, 13.0, "then it walks")


func test_the_man_rivet_runs_at_is_not_ordered_back() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _three(arena)
	var fourth: SquadMind = _member(arena, Vector2(8, 4))
	pit.rivet_vel = Vector2(5, 0).rotated(atan2(-2.0, 6.0))
	var who: Array[EnemyAgent] = SquadPick.called(pit, Vector2.RIGHT)
	assert_false(who.has(cops[0].agent), "Rivet runs at him: he fights on")
	assert_true(who.has(cops[2].agent))
	assert_true(who.has(fourth.agent))
	assert_true(SquadPick.hunted(_member(arena, Vector2(0, 3.5)).agent, pit), "inside his reach")


func test_a_hunted_man_covered_by_a_mate_goes_with_the_others() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var far: SquadMind = _member(arena, Vector2(10, 0))
	var mate: SquadMind = _member(arena, Vector2(5, 0.3))
	pit.rivet_vel = Vector2(5, 0)
	assert_true(SquadPick.hunted(far.agent, pit))
	assert_true(SquadPick.covered(far.agent, pit), "a body between him and Rivet")
	assert_false(SquadPick.covered(mate.agent, pit), "nobody is in front of the front man")


func test_too_few_free_to_go_waits_and_orders_when_rivet_lets_go() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _three(arena)
	var rally: SquadRally = pit.tactics.rally
	pit.rivet_vel = Vector2(5, 0).rotated(atan2(-2.0, 6.0))
	rally.note(pit, map, 0.5, 0)
	assert_false(rally.active(), "one free man is no fallback")
	assert_false(cops[0].agent.broke)
	pit.rivet_vel = Vector2.ZERO
	pit.tick = 1
	rally.note(pit, map, 0.5, 0)
	assert_true(rally.active(), "the order comes when he stops")
	assert_eq(rally.calls, 1)


func test_the_call_is_heard_once_at_the_caller_and_drawn_over_him_alone() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _three(arena)
	var heard: Array = []
	var play: Callable = func(id: StringName, at: Vector2, tick: int) -> void:
		heard.append([id, at, tick])
	var cue: SquadShoutCue = SquadShoutCue.new()
	cue.step(arena, play)
	assert_eq(heard.size(), 0, "no call, no sound")
	pit.tactics.rally.note(pit, map, 0.5, 0)
	cue.step(arena, play)
	cue.step(arena, play)
	assert_eq(heard.size(), 1, "once")
	var first: Array = heard[0]
	var id: StringName = first[0]
	var at: Vector2 = first[1]
	assert_eq(id, SquadShoutCue.CUE)
	assert_eq(at, Vector2(9, 0), "at the caller")
	assert_gte(SquadMarksView.shouting(pit.tactics, cops[1].agent.id, 0), 0.0)
	assert_lt(SquadMarksView.shouting(pit.tactics, cops[0].agent.id, 0), 0.0)
	var late: int = SquadMarksView.SHOUT_TICKS
	assert_lt(SquadMarksView.shouting(pit.tactics, cops[1].agent.id, late), 0.0, "it fades")
	assert_not_null(AudioTables.shipped().cue(SquadShoutCue.CUE), "the cue row exists")


func test_a_man_rivet_catches_on_the_way_back_is_let_go_and_fights() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var cops: Array[SquadMind] = _three(arena)
	var rally: SquadRally = pit.tactics.rally
	rally.note(pit, map, 0.5, 0)
	assert_true(rally.active())
	pit.rivet_pos = Vector2(2, -1)
	pit.rivet_vel = (cops[0].agent.pos - pit.rivet_pos).normalized() * 5.0
	pit.tick = 1
	rally.note(pit, map, 0.5, 0)
	assert_true(rally.ordered(cops[0].agent.id), "not while the call is given")
	pit.tick = SquadCall.SIGNAL_TICKS
	rally.note(pit, map, 0.5, 0)
	assert_false(rally.ordered(cops[0].agent.id), "caught on the way: let go")
	assert_eq(rally.velocity(cops[0], map), Vector2.INF, "his own brain turns and fights")
	assert_true(rally.ordered(cops[1].agent.id), "in the run's cone but 7 m off: still going")
	assert_true(rally.ordered(cops[2].agent.id))
	assert_eq(rally.released, 1)
