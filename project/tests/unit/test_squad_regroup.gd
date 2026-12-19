extends GutTest
## Two members left. A call needs a witnessed loss, a partner and two reachable places.
## A broken call should not freeze a survivor through the rest of the tell.

const W := SquadDecision.Why

var _cli: PackedStringArray
var _arena: GauntletCombat
var _squad: ArenaSquad
var _line: Array[Fighter]
var _rally: SquadRally


func before_each() -> void:
	_cli = TestStateGuard.launch_args()
	_line = []


func after_each() -> void:
	LaunchArgs.parse(_cli)


func _street(mode: String = "on", boxes: Array[Rect2] = [], boss: bool = false) -> void:
	LaunchArgs.parse(
		["--squad-tactics=on", "--squad-n40=on", "--squad-n41=on", "--mind-n42=" + mode]
	)
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	_arena = GauntletCombat.new(CombatTuning.shipped(), Events, rng)
	var bounds: Rect2 = Rect2(-20, -5.55, 40, 11.1)
	_arena.guard_map = GuardRouteMap.new(bounds, boxes, null, 0.45)
	_squad = ArenaSquad.new(_arena.guard_map)
	_arena.squad_ai = _squad
	_squad.pit.bounds = bounds
	_rally = _squad.pit.tactics.rally
	_arena.rivet.pos = Vector2.ZERO
	_arena.run = GauntletRun.new()
	var roster: Array[StringName] = []
	for at: Vector2 in [Vector2(8, -2), Vector2(8, 2), Vector2(10, -1), Vector2(10, 1)]:
		var h: Fighter = _squad.spawn_member(_arena, at, &"patrol_cop")
		h.pos = at
		_line.append(h)
		roster.append(&"patrol_cop")
	if boss:
		roster.append(GauntletComposer.BOSS)
	_arena.note_roster(&"gauntlet", roster)
	_arena.wave_live = true
	_tick()


func _tick() -> void:
	_arena.tick += 1
	@warning_ignore("return_value_discarded")
	_squad.assign(_arena)


func _loss() -> void:
	_line[2].hp = 0.0
	_line[3].hp = 0.0
	_tick()


func test_pair_that_saw_the_loss_calls_then_meets_at_separate_places() -> void:
	_street()
	assert_false(_rally.active())
	_loss()
	assert_true(_rally.active())
	assert_eq(_rally.ordered_tick, _arena.tick)
	assert_eq(_rally.call.caller, _line[0].id)
	assert_true(_rally.call.holds(_line[0].id, _arena.tick))
	var a: Vector2 = _rally.place(_line[0].id)
	var b: Vector2 = _rally.place(_line[1].id)
	assert_almost_eq(a.distance_to(b), SquadRally.LINE_GAP_M, 0.001)
	assert_lt(a.y, b.y)
	for h: Fighter in [_line[0], _line[1]]:
		var at: Vector2 = _rally.place(h.id)
		assert_true(_squad.pit.bounds.has_point(at))
		assert_true(_arena.guard_map.clear_line(h.pos, at))
		assert_eq(_squad.minds[h.id].decision.why, W.REGROUP)
	for i: int in SquadCall.SIGNAL_TICKS:
		assert_true(_rally.call.signalling(_arena.tick))
		_tick()
	assert_false(_rally.call.signalling(_arena.tick))
	assert_true(_rally.active())


func test_hidden_loss_cannot_be_called() -> void:
	_street("on", [Rect2(8.9, -5.55, 0.2, 11.1)])
	_loss()
	assert_false(_rally.active())


func test_separated_partners_cannot_be_called() -> void:
	_street("on", [Rect2(4, -0.5, 10, 1)])
	_loss()
	assert_false(_rally.active())


func test_a_stunned_caller_cancels_the_tell_at_once() -> void:
	_street()
	_loss()
	assert_true(_rally.active())
	_squad.minds[_line[0].id].stun_until = 100
	_tick()
	assert_false(_rally.active())
	assert_false(_rally.call.signalling(_arena.tick))
	assert_eq(_squad.minds[_line[1].id].decision.why, W.PARTNER_LOST)
	assert_false(_rally.push.active())


func test_losing_the_partner_releases_the_caller_at_once() -> void:
	_street()
	_loss()
	assert_true(_rally.active())
	_line[1].hp = 0.0
	_tick()
	assert_false(_rally.active())
	assert_false(_rally.call.signalling(_arena.tick))
	assert_eq(_squad.minds[_line[0].id].decision.why, W.PARTNER_LOST)


func test_no_pair_in_stock() -> void:
	_street("off")
	_loss()
	assert_null(_rally.regroup)
	assert_false(_rally.active())


func test_no_pair_in_boss_wave() -> void:
	_street("on", [], true)
	_loss()
	assert_null(_rally.regroup)
	assert_false(_rally.active())


func test_an_overlap_into_a_boss_wave_cancels_the_pair() -> void:
	_street()
	_loss()
	assert_true(_rally.active())
	_arena.note_roster(&"gauntlet", [GauntletComposer.BOSS])
	_tick()
	assert_null(_rally.regroup)
	assert_false(_rally.active())
	assert_false(_rally.call.signalling(_arena.tick))


func test_no_tracking_the_player_through_a_wall() -> void:
	_street("on", [Rect2(4, -5.55, 1, 11.1)])
	_loss()
	assert_false(_rally.active())


func test_saw_the_loss_but_too_late_to_regroup_when_stun_ends() -> void:
	_street()
	_squad.minds[_line[0].id].stun_until = 100
	_loss()
	assert_false(_rally.active())
	_arena.tick += 100
	_tick()
	assert_false(_rally.active())


func test_partner_leaves_old_order_at_call_and_moves_after_its_tell() -> void:
	_street()
	var m: SquadMind = _squad.minds[_line[1].id]
	var pit: EnemyPit = _squad.pit
	var old: Vector2 = Vector2(6.5, 3.0)
	var car: Rect2 = Rect2(4.0, 3.5, 4.6, 1.9)
	_arena.walls = ArenaWalls.new()
	_arena.walls.boxes = [car]
	_arena.walls.kinds = ["cover_low"]
	pit.tactics.n40.cars._take(m.agent.id, car, old)
	m.agent.goal = old
	m.motion = EnemyAgent.State.FLANK
	m.decision.remember(m, pit, true)
	assert_eq(m.decision.why, W.POST)
	_loss()
	assert_true(_rally.ordered(m.agent.id))
	assert_ne(_rally.call.caller, m.agent.id)
	for i: int in SquadCall.SIGNAL_TICKS:
		var wait: Vector2 = pit.tactics.order(m, pit, _arena.guard_map)
		assert_eq(wait, Vector2.ZERO)
		assert_false(pit.tactics.n40.cars.held.has(m.agent.id))
		assert_eq(m.decision.why, W.REGROUP)
		assert_eq(m.decision.history[-1].goal, _rally.place(m.agent.id))
		_tick()
	m.agent.token = true
	m.agent.sees = true
	var step: Vector2 = pit.tactics.order(m, pit, _arena.guard_map)
	assert_gt(step.dot(_rally.place(m.agent.id) - m.agent.pos), 0.0)
	assert_eq(m.decision.why, W.REGROUP)
