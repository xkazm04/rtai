extends GutTest
## n34 foes F3: FoeSigWallHold keeps the riot rank's order, slides slots out of props, damps shoves.

var arena: CombatArena
var squad: ArenaSquad
var map: GuardRouteMap
var box: Rect2 = Rect2(4, -1, 1, 2)


func before_each() -> void:
	LaunchArgs.parse(["--foe-sig=riot_cop", "--foe-wall=hold"])
	arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(22).stream(&"combat"))
	map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [box], null, 0.45)
	squad = ArenaSquad.new(map)
	arena.squad_ai = squad
	arena.rivet.pos = Vector2(10, 0)


func after_each() -> void:
	LaunchArgs.parse()


func _agent(id: int, at: Vector2) -> EnemyAgent:
	var e: EnemyAgent = EnemyAgent.new()
	e.id = id
	e.arch = squad.pit.roster.archetype(&"riot_cop")
	e.pos = at
	return e


func test_flag_and_row_decide() -> void:
	var sig: FoeSigRow = FoeSigRow.new()
	assert_true(FoeSigWallHold.on(sig))
	LaunchArgs.parse(["--foe-wall=off"])
	sig.rank_hold = true
	assert_false(FoeSigWallHold.on(sig))
	LaunchArgs.parse([])
	assert_true(FoeSigWallHold.on(sig))
	sig.rank_hold = false
	assert_false(FoeSigWallHold.on(sig))


func test_kept_order_survives_a_small_crossing() -> void:
	var a: EnemyAgent = _agent(1, Vector2(0, 0.1))
	var b: EnemyAgent = _agent(2, Vector2(0, -0.1))
	var slot_at: Callable = func(i: int) -> Vector2: return Vector2(0, -0.55 + 1.1 * i)
	var sorted: Array[EnemyAgent] = [b, a]
	var kept: Array[int] = [1, 2]
	var got: Array[EnemyAgent] = FoeSigWallHold.order(sorted, kept, slot_at)
	assert_eq(got[0].id, 1, "a 0.2 m crossing keeps the last order")
	a.pos = Vector2(0, 3)
	b.pos = Vector2(0, -3)
	got = FoeSigWallHold.order(sorted, kept, slot_at)
	assert_eq(got[0].id, 2, "a real crossing re-sorts")


func test_new_or_lost_member_resorts() -> void:
	var a: EnemyAgent = _agent(1, Vector2.ZERO)
	var b: EnemyAgent = _agent(2, Vector2.ONE)
	var slot_at: Callable = func(i: int) -> Vector2: return Vector2(0, i)
	var sorted: Array[EnemyAgent] = [b, a]
	assert_eq(FoeSigWallHold.order(sorted, [1], slot_at), sorted)
	assert_eq(FoeSigWallHold.order(sorted, [1, 7], slot_at), sorted)


func test_a_slot_behind_a_prop_slides_toward_rivet() -> void:
	var behind: Vector2 = Vector2(3.5, 0)
	assert_false(map.clear_line(behind, arena.rivet.pos))
	var moved: Vector2 = FoeSigWallHold.nudge(behind, arena.rivet.pos, map)
	assert_true(map.clear_line(moved, arena.rivet.pos))
	assert_gt(moved.x, box.end.x)
	assert_lte(moved.distance_to(behind), FoeSigWallHold.NUDGE_MAX_M + 0.001)
	var open: Vector2 = Vector2(3.5, 4)
	assert_eq(FoeSigWallHold.nudge(open, arena.rivet.pos, map), open)
	assert_eq(FoeSigWallHold.nudge(behind, arena.rivet.pos, null), behind)


func test_line_slides_its_slots_out_of_the_prop() -> void:
	var up: Fighter = squad.spawn_member(arena, Vector2(3.5, 0.2), &"riot_cop")
	var down: Fighter = squad.spawn_member(arena, Vector2(3.5, 3), &"riot_cop")
	for h: Fighter in [up, down]:
		h.facing = Vector2.RIGHT
	@warning_ignore("return_value_discarded")
	_tick(up)
	var line: FoeSigWall.Line = squad.pit.get_meta(FoeSigWall.LINE)
	for id: int in line.slots:
		assert_true(map.clear_line(line.slots[id], arena.rivet.pos), "every slot sees Rivet")
	assert_eq(line.kept.size(), 2)
	assert_eq(line.rank.size(), 2)


func test_a_rivet_sidestep_drags_no_slot() -> void:
	arena.rivet.pos = Vector2(10, -10)
	var up: Fighter = squad.spawn_member(arena, Vector2(2, -9), &"riot_cop")
	var down: Fighter = squad.spawn_member(arena, Vector2(2, -11), &"riot_cop")
	for h: Fighter in [up, down]:
		h.facing = Vector2.RIGHT
	var mind: SquadMind = _tick(up)
	var line: FoeSigWall.Line = squad.pit.get_meta(FoeSigWall.LINE)
	var before: Dictionary[int, Vector2] = line.slots.duplicate()
	arena.rivet.pos = Vector2(10, -4)
	mind = _tick(up)
	var walk: float = mind.agent.arch.speed_mps * SimClock.TICK_DT
	for id: int in line.slots:
		assert_lt(line.slots[id].distance_to(before[id]), walk * 4.0, "a sidestep drags no slot")
	LaunchArgs.parse(["--foe-sig=riot_cop", "--foe-wall=off"])
	before = line.slots.duplicate()
	mind = _tick(up)
	var moved: float = 0.0
	for id: int in line.slots:
		moved = maxf(moved, line.slots[id].distance_to(before[id]))
	assert_gt(moved, walk * 4.0, "the n33 line jumps with Rivet")


func test_pace_caps_walk_and_turn() -> void:
	var prev: Array[Vector2] = [Vector2.ZERO, Vector2.RIGHT]
	var got: Array[Vector2] = FoeSigWallHold.pace(prev, [Vector2(10, 0), Vector2.UP], 3.0)
	assert_almost_eq(got[0].x, 3.0 * FoeSigWallHold.PACE_K * SimClock.TICK_DT, 0.0001)
	var turned: float = rad_to_deg(absf(Vector2.RIGHT.angle_to(got[1])))
	assert_almost_eq(turned, FoeSigWallHold.TURN_DEG_S * SimClock.TICK_DT, 0.001)
	var fresh: Array[Vector2] = [Vector2(1, 1), Vector2.UP]
	assert_eq(FoeSigWallHold.pace([], fresh, 3.0), fresh)


func _tick(h: Fighter) -> SquadMind:
	arena.tick += 1
	squad.pit.tick = arena.tick
	@warning_ignore("return_value_discarded")
	squad.assign(arena)
	var mind: SquadMind = squad.minds[h.id]
	@warning_ignore("return_value_discarded")
	mind.sig.velocity(mind, squad.pit, map)
	return mind
