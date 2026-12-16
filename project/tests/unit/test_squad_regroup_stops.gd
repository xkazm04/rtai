extends GutTest
## Two officers on the way to a six-member line stopped at the same divider.
## A partner already there, or still walking, should be allowed to wait.

const W := SquadDecision.Why
const GO: int = SquadCall.SIGNAL_TICKS
const LIMIT: int = SquadRegroup.STOPPED
const WALL: Rect2 = Rect2(82.375, 1.6, 0.6, 4.0)

var _map: GuardRouteMap
var _squad: ArenaSquad
var _group: SquadRegroup
var _rally: SquadRally


func before_each() -> void:
	_map = GuardRouteMap.new(Rect2(60, -5.55, 40, 11.1), [WALL], null, 0.45)
	_squad = ArenaSquad.new(_map)
	_group = SquadRegroup.new()
	_rally = SquadRally.new()
	_rally.regroup = _group
	_rally.ordered_tick = 0
	_rally._until = SquadRally.MAX_TICKS
	_rally.call.give_by(21, Vector2.RIGHT, 0)
	_place(21, Vector2(81.925, 5.55), Vector2(87.43, 5.55))
	_place(17, Vector2(81.925, 3.67), Vector2(86.87, 4.97))
	_place(19, Vector2(86, 0.25), Vector2(86, 0.25))


func _place(id: int, from: Vector2, to: Vector2) -> void:
	var h: Fighter = Fighter.new()
	h.id = id
	h.pos = from
	var m: SquadMind = SquadMind.new(h, _squad.pit.roster.archetype(&"patrol_cop"))
	m.decision = SquadDecision.new()
	_squad.minds[id] = m
	_squad.pit.agents.append(m.agent)
	_rally._place[id] = to


func _prune(tick: int) -> int:
	_squad.pit.tick = tick
	_group.observe(_squad, _map)
	var released: int = _group.prune(_rally._place, _rally.call, tick)
	_group.report(_squad, _rally)
	return released


func test_stalled_members_release_together_and_the_waiting_one_loses_a_partner() -> void:
	assert_eq(_prune(0), 0)
	assert_eq(_prune(GO), 0)
	assert_eq(_prune(GO + LIMIT - 1), 0)
	assert_eq(_prune(GO + LIMIT), 3)
	assert_eq(_squad.minds[21].decision.why, W.NO_PROGRESS)
	assert_eq(_squad.minds[17].decision.why, W.NO_PROGRESS)
	assert_eq(_squad.minds[19].decision.why, W.PARTNER_LOST)
	assert_true(_squad.minds[19].plan_pending)


func test_jitter_does_not_count_but_a_real_step_keeps_the_order() -> void:
	assert_eq(_prune(0), 0)
	assert_eq(_prune(GO), 0)
	_squad.minds[21].agent.pos.x -= 0.01
	_squad.minds[17].agent.pos.y -= 0.2
	assert_eq(_prune(GO + LIMIT), 1)
	assert_false(_rally.ordered(21))
	assert_true(_rally.ordered(17))
	assert_true(_rally.ordered(19))


func test_release_of_an_old_post_is_recorded_before_regroup_resumes() -> void:
	assert_eq(_prune(0), 0)
	var d: SquadDecision = _squad.minds[17].decision
	d.note(W.REMOVED, GO, Vector2(81, 4.9))
	assert_eq(_prune(GO + 1), 0)
	assert_eq(d.why, W.REGROUP)
	assert_eq(d.history[-2].why, W.REMOVED)
	assert_eq(d.history[-1].goal, _rally.place(17))
