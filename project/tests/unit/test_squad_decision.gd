extends GutTest
## Reconstructed from the wave-four contractor on seed 1 at tick 3679. No partner or moving
## player needed. With a view over the van and no path along the kerb, it ran in place.

const CAR: Rect2 = Rect2(113.2, 3.95, 4.6, 1.9)
const EDGE: float = 5.55
const START: Vector2 = Vector2(112.75, EDGE)
const PLAYER: Vector2 = Vector2(130.5389, 1.38278)

var _cli: PackedStringArray
var _rng: RandomNumberGenerator
var _arena: GauntletCombat
var _member: Fighter


func before_each() -> void:
	_cli = TestStateGuard.launch_args()


func after_each() -> void:
	LaunchArgs.parse(_cli)


func _street(mode: String, flip: bool = false, boss: bool = false, wide: bool = false) -> SquadMind:
	var args: PackedStringArray = [
		"--squad-tactics=on", "--squad-n40=on", "--squad-n41=on", "--mind-n42=" + mode
	]
	LaunchArgs.parse(args)
	_rng = RngRegistry.new(1).stream(&"combat")
	_arena = GauntletCombat.new(CombatTuning.shipped(), Events, _rng)
	var y: float = -1.0 if flip else 1.0
	var box: Rect2 = Rect2(113.2, 1.75, 4.6, 4.1) if wide else CAR
	if flip:
		box.position.y = -box.end.y
	_arena.walls = ArenaWalls.new()
	_arena.walls.boxes = [box]
	_arena.walls.kinds = ["cover_low"]
	var bounds: Rect2 = Rect2(95.0, -EDGE, 54.4, EDGE * 2)
	_arena.guard_map = GuardRouteMap.new(bounds, _arena.walls.boxes, null, 0.45)
	_arena.squad_ai = ArenaSquad.new(_arena.guard_map)
	_arena.squad_ai.pit.bounds = bounds
	_arena.rivet.pos = PLAYER * Vector2(1.0, y)
	_arena.run = GauntletRun.new()
	var roster: Array[StringName] = [&"contractor"]
	if boss:
		roster.append(GauntletComposer.BOSS)
	_arena.note_roster(&"gauntlet", roster)
	_arena.wave_live = true
	_member = _arena.squad_ai.spawn_member(_arena, START, &"contractor")
	_member.id = 48 if flip else 49
	_member.pos = START * Vector2(1.0, y)
	var m: SquadMind = _arena.squad_ai.mind_for(_member)
	m.agent.vel = Vector2(3.79, 1.81 * y)
	return m


func _advance(count: int) -> void:
	for i: int in count:
		_arena.tick += 1
		@warning_ignore_start("return_value_discarded")
		_arena.squad_ai.assign(_arena)
		_arena.squad_ai.step(_member, _arena, _rng)
		@warning_ignore_restore("return_value_discarded")
		_member.pos = _arena.walls.push_out(_member.pos, _member.radius_m)


func test_off_reproduces_the_entire_317_tick_wait() -> void:
	var m: SquadMind = _street("off")
	_advance(317)
	assert_null(m.decision)
	assert_true(m.agent.sees)
	assert_gt(m.agent.vel.length(), 1.0)
	assert_eq(_member.pos, START)


func test_mixed_boss_wave_add_does_not_get_a_new_order() -> void:
	var m: SquadMind = _street("on", false, true)
	_advance(317)
	assert_null(m.decision)
	assert_eq(_member.pos, START)


func test_the_contractor_turns_to_a_free_side_without_crossing_the_van() -> void:
	for flip: bool in [true, false]:
		var m: SquadMind = _street("on", flip)
		var start: Vector2 = _member.pos
		_advance(12)
		assert_eq(_member.pos, start, "no early reaction before observing failed progress")
		_advance(12)
		assert_not_null(m.decision)
		assert_eq(m.decision.why, SquadDecision.Why.BLOCKED)
		assert_lt(absf(m.decision.history[-1].goal.y), EDGE)
		_advance(55)
		assert_gt(_member.pos.distance_to(start), 0.5)
		assert_true(_arena.walls.push_out(_member.pos, 0.45).is_equal_approx(_member.pos))
		_advance(238)
		assert_gt(_member.pos.x, start.x + 2.5, "advance instead of sliding back to the kerb")
		assert_true(_arena.guard_map.clear_line(_member.pos, _arena.rivet.pos))
		assert_true(m.agent.has_shot_at(_arena.rivet.pos), "return control to the usual trigger")


func test_decision_history_is_bounded_and_repeated_holds_do_not_reset_the_clock() -> void:
	var d: SquadDecision = SquadDecision.new()
	for i: int in 20:
		d.note(SquadDecision.Why.POST, i, Vector2(i, 0))
	d.note(SquadDecision.Why.POST, 26, Vector2(19, 0))
	assert_eq(d.history.size(), SquadDecision.NOTES)
	assert_eq(d.history[-1].tick, 19)
	assert_eq(d.history[0].tick, 20 - SquadDecision.NOTES)


func test_a_stun_interrupts_a_turn_without_consuming_the_stun() -> void:
	var m: SquadMind = _street("on")
	_advance(24)
	m.stun_until = 100
	var at: Vector2 = _member.pos
	_advance(60)
	assert_eq(_member.pos, at)
	assert_eq(m.stun_until, 100)
	assert_eq(m.decision.why, SquadDecision.Why.STUN)


func test_flank_survives_while_making_progress_but_breaks_when_rivet_doubles_back() -> void:
	var m: SquadMind = _street("on")
	_advance(1)
	var pit: EnemyPit = _arena.squad_ai.pit
	m.motion = EnemyAgent.State.FLANK
	m.strafing = false
	m.agent.goal = START + Vector2(0, -6.0)
	m.decision.remember(m, pit)
	for i: int in 6:
		pit.tick += 12
		m.agent.pos.y -= 0.3
		m.decision.sense(m, pit)
		assert_true(m.decision.prefers(m, pit, m.agent.pos + Vector2(5.5, 0.0)))
	pit.rivet_pos = m.agent.pos + Vector2.LEFT * 6.0
	assert_false(m.decision.prefers(m, pit, m.agent.pos + Vector2(5.5, 0.0)))
	assert_eq(m.decision.why, SquadDecision.Why.DOUBLED_BACK)


func test_the_blind_member_cannot_see_rivet_double_back() -> void:
	var m: SquadMind = _street("on")
	_advance(1)
	var pit: EnemyPit = _arena.squad_ai.pit
	m.motion = EnemyAgent.State.FLANK
	m.strafing = false
	m.agent.goal = START + Vector2(0, -6.0)
	m.decision.remember(m, pit)
	m.agent.sees = false
	pit.tactics.sight.last = PLAYER
	pit.rivet_pos = m.agent.pos + Vector2.LEFT * 6.0
	assert_true(m.decision.prefers(m, pit, m.agent.pos + Vector2(5.5, 0.0)))
	assert_eq(m.decision.why, SquadDecision.Why.KEPT)
	pit.tactics.sight.last = pit.rivet_pos
	assert_false(m.decision.prefers(m, pit, m.agent.pos + Vector2(5.5, 0.0)))
	assert_eq(m.decision.why, SquadDecision.Why.DOUBLED_BACK)


func test_walking_in_circles_does_not_count_as_progress() -> void:
	var m: SquadMind = _street("on")
	_advance(1)
	var pit: EnemyPit = _arena.squad_ai.pit
	m.motion = EnemyAgent.State.FLANK
	m.strafing = false
	m.agent.goal = START + Vector2(0, -6.0)
	m.decision.remember(m, pit)
	for i: int in SquadDecision.RECONSIDER:
		pit.tick += 1
		m.agent.pos.x += 0.2 if i % 2 == 0 else -0.2
		m.decision.sense(m, pit)
	assert_eq(m.decision.why, SquadDecision.Why.NO_PROGRESS)
	assert_true(m.plan_pending)
	assert_false(m.decision.target.is_finite())


func test_same_side_replans_are_free_to_follow_a_moving_destination() -> void:
	var m: SquadMind = _street("on")
	_advance(1)
	var pit: EnemyPit = _arena.squad_ai.pit
	m.motion = EnemyAgent.State.FLANK
	m.strafing = false
	m.agent.goal = START + Vector2(0, -6.0)
	m.decision.remember(m, pit)
	assert_false(m.decision.prefers(m, pit, START + Vector2(1.0, -4.0)))


func test_a_blind_member_can_follow_a_wall_toward_the_open_street() -> void:
	var m: SquadMind = _street("on", false, false, true)
	_arena.tick = 3679
	_advance(2)
	assert_false(m.agent.sees)
	assert_false(_arena.squad_ai.pit.tactics.sight.last.is_finite())
	_advance(315)
	assert_true(m.agent.has_shot_at(_arena.rivet.pos))
	assert_true(_arena.guard_map.clear_line(_member.pos, _arena.rivet.pos))
