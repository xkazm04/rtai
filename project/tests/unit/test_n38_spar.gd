extends GutTest
## Dev-only spar. The engine is real, only the opponent's positions and actions are scripted.

var _fight: BossFight
var _moves: SparMoves
var _brain: BossBrain
var _spec: BossSpec


func before_each() -> void:
	_spec = SparHook.spec_of()
	var rng: RandomNumberGenerator = RngRegistry.new(1).stream(_spec.rng)
	_fight = BossFight.new(_spec, rng, Vector2.ZERO)
	_moves = SparMoves.new()
	_fight.moves = _moves
	_brain = BossBrain.new(_fight, rng)
	_fight.brain = _brain
	_fight.start()
	_brain.feed(_fight, Vector2.RIGHT * 2.0)


func test_dev_only_and_all_strokes_reachable() -> void:
	assert_false(SparHook.ID in BossSpec.ids())
	assert_eq(_spec.phases.size(), 2)
	assert_true(_spec.arena.parked.is_empty())
	for id: StringName in _spec.attacks:
		var a: BossAttack = _spec.attacks[id]
		assert_true(id in _spec.phases[1].attacks)
		assert_gt(a.lock, 0)
		assert_lt(a.lock, a.windup)
		assert_true(a.parryable or a.windup >= 54)
		for next: StringName in a.follows:
			assert_true(_spec.attacks.has(next))
	for p: BossSpec.Phase in _spec.phases:
		for id: StringName in p.attacks:
			assert_true(_spec.attacks.has(id))


func test_face_tracks_until_lock_then_misses_a_late_crossing() -> void:
	var a: BossAttack = _spec.attacks[SparMoves.KNOCK]
	_fight.begin(a, Vector2.RIGHT)
	for t: int in range(1, a.windup - a.lock + 1):
		_step(t, Vector2.LEFT * 1.8)
		assert_eq(_fight.locked, t == 24)
	assert_eq(_fight.aim, Vector2.LEFT)
	var origin: Vector2 = _fight.origin
	for t: int in range(25, a.windup + a.active + 1):
		_step(t, Vector2.RIGHT)
		assert_eq(_fight.aim, Vector2.LEFT)
		assert_eq(_fight.origin, origin)
	assert_false(_fight.landed)


func test_abandoned_tell_does_not_turn_into_an_instant_hit() -> void:
	_fight.begin(_spec.attacks[SparMoves.KNOCK], Vector2.RIGHT)
	_step(1, Vector2.RIGHT * 8.0)
	assert_eq(_moves.escapes, 1)
	assert_eq(_fight.attack.id, SparMoves.DRIVE)
	assert_eq(_fight.tell_left(), 36)
	assert_eq(_fight.hits, 0)


func test_footwork_closes_and_cuts_the_orbit_in_recovery() -> void:
	_fight.begin(_spec.attacks[SparMoves.KNOCK], Vector2.RIGHT)
	_fight.state = BossFight.State.RECOVER
	_brain.seen.vel = Vector2.DOWN * 5.0
	_step(1, Vector2.RIGHT * 6.0)
	assert_almost_eq(_fight.body.pos.length(), 0.125, 0.00001)
	assert_gt(_fight.body.pos.y, 0.0)
	assert_eq(_fight.body.facing, Vector2.RIGHT)


func test_held_beat_only_in_catch_and_no_guard_shortcut() -> void:
	_brain.seen.guarding = true
	for i: int in 60:
		_brain.settle()
	assert_eq(_moves.choice(_fight, _brain, false, false), SparMoves.KNOCK)
	_fight.start(1)
	assert_eq(_moves.choice(_fight, _brain, false, false), SparMoves.HOLD)
	var a: BossAttack = _spec.attacks[SparMoves.HOLD]
	assert_false(a.blockable or a.parryable)
	assert_eq(a.windup, 60)
	assert_eq(a.tier, &"heavy")
	_brain.seen.guarding = false
	_brain.habits = BossHabits.new(_brain.table)
	_brain.seen.rolled = true
	_brain.settle()
	_brain.settle()
	assert_eq(_moves.choice(_fight, _brain, true, false), SparMoves.HOLD)


func test_shield_answers_a_stream_and_yields_on_a_parry() -> void:
	_moves.settle(_fight, false, false)
	assert_eq(_fight.body.damage_k, 0.15)
	assert_true(_moves.shrugs(60))
	_moves.impact(1)
	assert_false(_moves.counter)
	_moves.impact(37)
	assert_true(_moves.counter)
	_fight.t = 18
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.attack.id, SparMoves.HINGE)
	assert_eq(_moves.counters, 1)
	_moves.settle(_fight, true, false)
	assert_eq(_fight.state, BossFight.State.DOWN)
	assert_eq(_fight.body.damage_k, 1.0)
	assert_eq(_fight.down_ticks, 72)
	assert_false(_moves.shrugs(60))
	assert_eq(_moves.beat, 0)
	assert_eq(_moves.parries, 1)


func test_dodge_opens_once_and_otherwise_a_pair_gives_ground() -> void:
	_moves.impact(1)
	_moves.impact(38)
	assert_false(_moves.counter)
	_moves.beat = 2
	_moves.settle(_fight, false, false)
	assert_false(_moves.braced)
	_moves.settle(_fight, false, true)
	_moves.settle(_fight, false, true)
	assert_eq(_moves.dodges, 1)
	assert_eq(_fight.state, BossFight.State.DOWN)


func test_a_drive_has_to_reach_the_player_and_cannot_turn() -> void:
	var a: BossAttack = _spec.attacks[SparMoves.DRIVE]
	_fight.begin(a, Vector2.RIGHT * 6.0)
	_fight.state = BossFight.State.ACTIVE
	_fight.locked = true
	_step(1, Vector2.DOWN * 3.0)
	assert_eq(_fight.hits, 0)
	assert_almost_eq(_fight.body.pos.x, 0.4, 0.00001)
	for t: int in range(2, 22):
		_step(t, Vector2.DOWN * 3.0)
	assert_almost_eq(_fight.body.pos.x, 8.0, 0.00001)
	assert_eq(_fight.body.pos.y, 0.0)
	assert_eq(_fight.hits, 0)


func test_hinge_pose_loads_sideways_without_steering_the_blow() -> void:
	_fight.begin(_spec.attacks[SparMoves.HINGE], Vector2.RIGHT)
	_fight.t = 15
	assert_almost_eq(SparBody.turn(_fight), PI * 0.5, 0.001)
	assert_eq(SparBody.row(_fight), 1)
	assert_eq(_fight.aim, Vector2.RIGHT)
	_fight.state = BossFight.State.ACTIVE
	assert_eq(SparBody.row(_fight), 2)


func test_a_stream_accelerates_the_reply_but_preserves_the_link_and_breath() -> void:
	_fight.t = 39
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.attack.id, SparMoves.KNOCK)
	_fight.state = BossFight.State.IDLE
	_fight.t = 1
	_moves.counter = true
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.attack.id, SparMoves.HINGE)
	assert_eq(_brain.chains, 1)
	_fight.state = BossFight.State.IDLE
	_moves.counter = true
	_moves.settle(_fight, false, false)
	assert_false(_moves.braced)
	_fight.t = 17
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.state, BossFight.State.IDLE)
	_fight.t = 18
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.attack.id, SparMoves.KNOCK)
	assert_eq(_moves.beat, 1)


func test_catch_opens_edge_first_then_holds_then_knocks_under_pressure() -> void:
	_fight.start(1)
	_fight.t = 39
	for move: StringName in [SparMoves.HINGE, SparMoves.HOLD, SparMoves.KNOCK]:
		_moves.counter = true
		_moves.brain_step(_fight, _brain)
		assert_eq(_fight.attack.id, move)
		_fight.state = BossFight.State.IDLE
		_fight.t = 1
	assert_eq(_moves.beat, 3)
	assert_eq(_brain.chains, 2)


func _step(t: int, pos: Vector2) -> void:
	@warning_ignore("return_value_discarded")
	_fight.step(t, pos, 0.5)


func test_an_outward_sprint_can_still_draw_a_second_drive() -> void:
	_brain.feed(_fight, Vector2.RIGHT * 5.0)
	_moves.brain_step(_fight, _brain)
	_fight.landed = true
	_fight.state = BossFight.State.IDLE
	_brain.seen.rel = Vector2.RIGHT * 2.8
	_brain.seen.closing = -4.51
	_moves.brain_step(_fight, _brain)
	assert_eq([_brain.chains, _fight.attack.id], [1, SparMoves.DRIVE])
