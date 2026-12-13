extends GutTest
## n39 foes, round 2: the ground the winch and the lobber choose (NewFoeGround).

var arena: CombatArena
var now: int


func after_each() -> void:
	LaunchArgs.parse()


func _open(boxes: Array[Rect2]) -> void:
	LaunchArgs.parse(["--new-foes=on"])
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -20, 60, 40), boxes, null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.squad_ai.pit.cover = boxes
	arena.guard = PlayerGuard.new()
	arena.rivet.pos = Vector2(10, 0)
	arena.rivet.hp = 100000.0
	now = 0


func _spawn(id: StringName, at: Vector2) -> Fighter:
	var foe: Fighter = arena.squad_ai.spawn_member(arena, at, id)
	foe.pos = at
	return foe


func _run(ticks: int) -> void:
	for i: int in ticks:
		now += 1
		arena.guard.step(false, true)
		arena.step(now)


func _bearing(p: Vector2) -> float:
	return (p - arena.rivet.pos).angle()


func test_the_winch_walks_round_to_stand_behind_the_melee_line() -> void:
	_open([])
	var winch: Fighter = _spawn(NewFoes.WINCH, Vector2(1.6, 8.6))
	var cops: Array[Fighter] = [
		_spawn(&"riot_cop", Vector2(-8, 1)), _spawn(&"riot_cop", Vector2(-8, -1))
	]
	var off_before: float = absf(angle_difference(_bearing(winch.pos), _bearing(cops[0].pos)))
	var closest: float = off_before
	for i: int in 300:
		_run(1)
		arena.squad_ai.minds[winch.id].agent.token = false  # it only walks in this test
		var line: Vector2 = (cops[0].pos + cops[1].pos) * 0.5
		if line.distance_to(arena.rivet.pos) < NewFoeGround.LINE_NEAR_M + 1.0:
			break
		closest = minf(closest, absf(angle_difference(_bearing(winch.pos), _bearing(line))))
	assert_gt(off_before, 0.7, "it starts well off the line's bearing")
	assert_lt(closest, off_before - 0.25, "and comes round behind it: %.2f rad" % closest)


func test_the_winch_alone_just_holds_its_ring() -> void:
	_open([])
	var winch: Fighter = _spawn(NewFoes.WINCH, Vector2(-2, 0))
	var pit: EnemyPit = arena.squad_ai.pit
	_run(2)
	var e: EnemyAgent = arena.squad_ai.minds[winch.id].agent
	var row: NewFoeTable.Row = NewFoeTable.shipped().row(NewFoes.WINCH)
	assert_false(NewFoeGround.behind_line(e, pit, row).is_finite(), "no line, no spot")


func test_the_lobber_goes_behind_a_prop_and_lobs_from_there() -> void:
	var box: Rect2 = Rect2(0, -1, 2, 2)
	_open([box])
	var lobber: Fighter = _spawn(NewFoes.LOBBER, Vector2(-4, 5))
	_run(1)
	var brain: LobberBrain = NewFoes.brain_for(arena, lobber) as LobberBrain
	var lobs: int = 0
	var hidden: int = 0
	for i: int in 600:
		_run(1)
		arena.squad_ai.minds[lobber.id].agent.token = true
		if i >= 300:
			hidden += int(not arena.guard_map.sight_line(lobber.pos, arena.rivet.pos))
		if brain.phase == LobberBrain.P_WIND and brain.began == now:
			lobs += 1
	assert_true(brain.den.has_area(), "it chose the prop")
	assert_gt(hidden, 250, "it stands out of his sight (%d of 300 ticks)" % hidden)
	assert_gt(lobs, 1, "and still lobs over it (%d lobs)" % lobs)


func test_no_prop_in_range_leaves_the_lobber_on_its_ring() -> void:
	_open([Rect2(-29, -19, 2, 2)])
	var lobber: Fighter = _spawn(NewFoes.LOBBER, Vector2(0, 0))
	_run(30)
	assert_false((NewFoes.brain_for(arena, lobber) as LobberBrain).den.has_area())
