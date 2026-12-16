extends GutTest
## Ownership spans a car approach, a break for the open street and a return after
## a peek. A new assignment cannot displace a partner who got there first.

const CAR: Rect2 = Rect2(-2.3, -0.95, 4.6, 1.9)
const FRONT: Vector2 = Vector2(0, -9)
const W := SquadDecision.Why

var _cli: PackedStringArray
var _arena: GauntletCombat
var _pit: EnemyPit
var _cars: SquadCars
var _map: GuardRouteMap


func before_each() -> void:
	_cli = TestStateGuard.launch_args()
	LaunchArgs.parse(["--n41=on", "--squad-n41=on", "--mind-n42=on"])
	_arena = GauntletCombat.new(
		CombatTuning.shipped(), Events, RngRegistry.new(3).stream(&"combat")
	)
	_arena.walls = ArenaWalls.new()
	_arena.walls.boxes = [CAR]
	_arena.walls.kinds = ["cover_low"]
	_map = GuardRouteMap.new(Rect2(-20, -14, 40, 28), [CAR], null, 0.4)
	_arena.guard_map = _map
	_arena.squad_ai = ArenaSquad.new(_map)
	_arena.run = GauntletRun.new()
	_arena.note_roster(&"gauntlet", [&"patrol_cop", &"patrol_cop"])
	_arena.wave_live = true
	_arena.rivet.pos = FRONT
	_pit = _arena.squad_ai.pit
	_pit.rivet_pos = FRONT
	_cars = _pit.tactics.n40.cars
	_cars.note(_arena, _pit)


func after_each() -> void:
	LaunchArgs.parse(_cli)


func _cop(x: float, y: float = 1.7) -> SquadMind:
	var at: Vector2 = Vector2(x, y)
	var h: Fighter = _arena.squad_ai.spawn_member(_arena, at, &"patrol_cop")
	h.pos = at
	var m: SquadMind = _arena.squad_ai.mind_for(h)
	m.agent.pos = at
	_pit.agents.append(m.agent)
	SquadDecision.observe(_arena)
	return m


func _order(m: SquadMind) -> Vector2:
	_pit.tick += posmod(-m.agent.id - _pit.tick, SquadCars.LOOK_TICKS)
	return _cars.order(m, _pit, _map)


func _taken() -> void:
	_arena.walls.boxes.clear()
	_arena.walls.kinds.clear()
	_pit.tick += 1
	_cars.note(_arena, _pit)


func test_two_officers_seeking_the_same_post_get_distinct_goals() -> void:
	var a: SquadMind = _cop(-1.3, 3.2)
	var b: SquadMind = _cop(-1.3, 3.2)
	assert_true(_order(a).is_finite())
	assert_true(_order(b).is_finite())
	assert_eq(_cars.held.size(), 2)
	assert_gt(a.agent.goal.distance_to(b.agent.goal), SquadPosts.GAP_M)
	assert_false(SquadPosts.accepts(b, _pit, a.agent.goal))
	assert_eq(b.decision.why, W.TAKEN)


func test_a_returning_member_yields_to_the_current_occupant() -> void:
	var a: SquadMind = _cop(-1.3)
	var b: SquadMind = _cop(1.3)
	b.agent.sees = false
	var hide: Vector2 = a.agent.pos
	assert_true(SquadPosts.returning(b, _pit, hide, _pit.tick + 12))
	a.agent.state = EnemyAgent.State.COVER
	a.agent.goal = hide
	assert_false(SquadPosts.returning(b, _pit, hide, _pit.tick + 12))
	assert_eq(b.decision.why, W.TAKEN)
	a.agent.state = EnemyAgent.State.ENGAGE
	assert_true(SquadPosts.returning(b, _pit, hide, _pit.tick + 12))


func test_a_taken_post_is_forgotten_before_the_order_phase() -> void:
	var a: SquadMind = _cop(-1.3)
	assert_true(_order(a).is_finite())
	_taken()
	assert_false(_cars.held.has(a.agent.id))
	assert_false(a.decision.target.is_finite())
	assert_eq(a.decision.why, W.REMOVED)
	assert_true(a.plan_pending)


func test_an_exit_closing_in_front_of_a_member_gets_one_retry_under_the_old_clock() -> void:
	var a: SquadMind = _cop(-1.3)
	assert_true(_order(a).is_finite())
	_taken()
	var first: int = _pit.tick
	assert_true(_cars.order(a, _pit, _map).is_finite())
	var original: Vector2 = a.agent.goal
	assert_eq(a.decision.why, W.EXIT)
	_pit.tick += 1
	_pit.bounds.position.x = -2.0
	assert_true(_cars.order(a, _pit, _map).is_finite())
	assert_ne(a.agent.goal, original)
	assert_true(_pit.bounds.has_point(a.agent.goal))
	assert_eq(_cars.scatter.exits[a.agent.id].tick, first)
	_pit.bounds = Rect2(-2, 1, 1, 1)
	_pit.tick += 1
	assert_eq(_cars.order(a, _pit, _map), Vector2.INF)
	assert_eq(a.decision.why, W.NO_EXIT)
	assert_false(_cars.scatter.exits.has(a.agent.id))
	assert_true(_cars.scatter.reactions.has(a.agent.id))


func test_evasive_orders_cancel_when_actual_progress_stops() -> void:
	var a: SquadMind = _cop(1.3, 6)
	assert_true(_order(a).is_finite())
	assert_true(_cars.held.has(a.agent.id))
	_pit.tick += SquadDecision.RECONSIDER
	a.decision.sense(a, _pit)
	assert_false(_cars.held.has(a.agent.id))
	assert_eq(a.decision.why, W.NO_PROGRESS)
	assert_eq(_order(a), Vector2.INF, "do not rebook the failed approach immediately")


func test_a_lone_blind_member_leaves_the_car_when_the_search_starts() -> void:
	var m: SquadMind = _cop(-1.3)
	assert_true(_order(m).is_finite())
	m.agent.pos = m.agent.goal
	m.agent.sees = false
	m.agent.token = true
	var limit: int = SquadSight.LOST_TICKS + 1
	for tick: int in limit - 1:
		_pit.tick += 1
		_pit.tactics.sight.note(_pit)
		m.decision.sense(m, _pit)
		assert_eq(_cars.order(m, _pit, _map), Vector2.ZERO)
	assert_true(_cars.held.has(m.agent.id))
	_pit.tick += 1
	_pit.tactics.sight.note(_pit)
	m.decision.sense(m, _pit)
	assert_eq(m.decision.why, W.LOST)
	assert_false(_cars.held.has(m.agent.id))
	assert_true(m.plan_pending)
	_pit.tick += SquadSight.LEG_TICKS
	_pit.tick += posmod(-m.agent.id - _pit.tick, SquadCars.LOOK_TICKS)
	m.decision.sense(m, _pit)
	assert_eq(_cars.order(m, _pit, _map), Vector2.INF)


func test_live_sight_or_another_member_preserves_a_stop() -> void:
	var m: SquadMind = _cop(-1.3)
	assert_true(_order(m).is_finite())
	m.agent.pos = m.agent.goal
	m.agent.sees = true
	_pit.tactics.sight.blind = SquadSight.GIVE_UP_TICKS
	m.decision.sense(m, _pit)
	assert_true(_cars.held.has(m.agent.id))
	assert_eq(m.decision.why, W.REACHED)
	var peer: SquadMind = _cop(1.3)
	m.agent.sees = false
	peer.agent.sees = false
	m.decision.sense(m, _pit)
	assert_true(_cars.held.has(m.agent.id))
	assert_eq(m.decision.why, W.REACHED)
