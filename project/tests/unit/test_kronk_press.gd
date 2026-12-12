extends GutTest
## Kronk keeps at Rivet through his own blows (KronkPress, kronk.json `press`, --boss-brain): the
## slam's ring follows Rivet until its lock and then stays put (d8), a tell whose target got away
## before the lock is dropped, the jab aims until its own lock, he walks on through a tell while
## Rivet is beyond keep_m, and in a recovery he turns to Rivet at turn_k of his rate.

var _p: KronkPressTuning = KronkPressTuning.shipped()
var _t: KronkTuning = KronkTuning.shipped()
var _fight: BossFight
var _moves: KronkMoves
var _tick: int = 0


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	_fight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, reg)
	_fight.start()
	_fight.brain = BossBrain.new(_fight, reg.stream(&"press_test"))
	_moves = _fight.moves as KronkMoves
	_moves.press.tuning = _p
	_tick = 0


## One tick with Rivet at `at` (the brain reads him first, as BossHook does in the game).
func _step(at: Vector2) -> void:
	_tick += 1
	_fight.brain.feed(_fight, at)
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, at, 0.6)


func _begin(id: StringName, at: Vector2) -> BossAttack:
	var a: BossAttack = _fight.spec.attacks[id]
	_fight.brain.feed(_fight, at)
	_fight.begin(a, at)
	return a


func test_the_table_loads_clean() -> void:
	assert_eq(_p.errors, [] as Array[String])
	assert_true(_p.on)
	for id: StringName in _p.lock_s:
		assert_true(_fight.spec.attacks.has(id), "%s is one of his rows" % id)
	assert_almost_eq(_p.lock_s[&"magnet_slam"], 0.7, 0.0001)


func test_the_ring_follows_a_walking_rivet_then_stays_put_from_the_lock() -> void:
	var at: Vector2 = Vector2(8.0, 0.0)
	var a: BossAttack = _begin(&"magnet_slam", at)
	var vel: Vector2 = Vector2(0.0, 3.0)
	var locked_at: Vector2 = Vector2.INF
	for i: int in a.windup:
		at += vel * SimClock.TICK_DT
		_step(at)
		if _fight.t == _moves.press.lock_t:
			locked_at = _fight.origin
		elif _fight.t > _moves.press.lock_t and _fight.state == BossFight.State.WINDUP:
			assert_eq(_fight.origin, locked_at, "fixed from the lock (d8)")
	assert_eq(_moves.press.lock_t, a.windup - roundi(0.7 * 60.0))
	assert_ne(locked_at, Vector2.INF)
	assert_gt(locked_at.y, 1.0, "it went with him")
	var miss: float = _fight.origin.distance_to(at)
	assert_lt(miss, a.radius_m, "a Rivet who walks on is under it at the drop")


func test_a_rivet_who_turns_back_at_the_lock_gets_out() -> void:
	var at: Vector2 = Vector2(8.0, 0.0)
	var a: BossAttack = _begin(&"magnet_slam", at)
	_step(at)
	var dealt: float = 0.0
	while _fight.state == BossFight.State.WINDUP or _fight.state == BossFight.State.ACTIVE:
		var away: bool = _fight.state == BossFight.State.ACTIVE or _fight.t >= _moves.press.lock_t
		at += Vector2(0.0, -5.5 if away else 3.0) * SimClock.TICK_DT
		_tick += 1
		_fight.brain.feed(_fight, at)
		dealt += _fight.step(_tick, at, 0.6)
	assert_gt(a.damage, 0.0)
	assert_eq(dealt, 0.0, "running back at 5.5 m/s from the lock clears the ring")


func test_a_slam_whose_target_got_away_before_the_lock_is_dropped() -> void:
	var a: BossAttack = _begin(&"magnet_slam", Vector2(10.0, 0.0))
	_step(Vector2(10.0, 0.0))
	_step(Vector2(a.max_m + _p.cancel_m + 0.5, 0.0))
	assert_eq(_fight.state, BossFight.State.IDLE, "he lets it go")
	assert_eq(_moves.press.cancels, 1)
	assert_eq(_fight.ready_at[a.id], _tick + roundi(_p.cancel_cd_s * 60.0))
	assert_eq(_fight.dazed, 0, "dropping a blow dazes nobody")


func test_after_the_lock_the_blow_comes_whatever_rivet_does() -> void:
	var a: BossAttack = _begin(&"magnet_slam", Vector2(10.0, 0.0))
	_step(Vector2(10.0, 0.0))
	while _fight.t < _moves.press.lock_t:
		_step(Vector2(10.0, 0.0))
	_step(Vector2(40.0, 0.0))
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_eq(_moves.press.cancels, 0)
	assert_eq(a.id, _fight.attack.id)


func test_the_jab_aims_at_rivet_until_its_own_lock() -> void:
	var a: BossAttack = _begin(&"claw_jab", Vector2(4.5, 0.0))
	_step(Vector2(4.5, 0.0))
	assert_eq(a.lock, roundi(_p.lock_s[&"claw_jab"] * 60.0), "not frozen at the pick")
	assert_false(_fight.locked, "let free on the first tick")
	var side: Vector2 = Vector2(4.5, 1.5)
	while _fight.t < a.windup - a.lock:
		_step(side)
	assert_almost_eq(_fight.aim, side.normalized(), Vector2(0.001, 0.001))
	var fixed: Vector2 = _fight.aim
	_step(Vector2(4.5, -2.0))
	assert_true(_fight.locked)
	assert_eq(_fight.aim, fixed, "fixed from its lock")


func test_he_walks_on_through_a_tell_while_rivet_is_beyond_keep() -> void:
	var a: BossAttack = _begin(&"magnet_slam", Vector2(10.0, 0.0))
	_step(Vector2(10.0, 0.0))
	while _fight.t < _moves.press.lock_t:
		_step(Vector2(10.0, 0.0))
	var moved: float = _fight.body.pos.x
	assert_gt(moved, 0.2, "he came on while the boom swung")
	for i: int in 12:
		_step(Vector2(10.0, 0.0))
	var stopped: float = _fight.body.pos.x
	_step(Vector2(10.0, 0.0))
	assert_eq(_fight.body.pos.x, stopped, "planted for the drop")
	assert_lt(_fight.t, a.windup)


func test_in_a_recovery_he_turns_to_rivet_at_his_slower_rate() -> void:
	var a: BossAttack = _begin(&"magnet_slam", Vector2(8.0, 0.0))
	while _fight.state != BossFight.State.RECOVER:
		_step(Vector2(8.0, 0.0))
	var before: Vector2 = _fight.body.facing
	for i: int in 20:
		_step(Vector2(-6.0, 0.5))
	var turned: float = rad_to_deg(absf(before.angle_to(_fight.body.facing)))
	var rate: float = BossAttack.opt(_fight.spec.brain, "turn_dps", 0.0) * _p.turn_k
	assert_almost_eq(turned, rate * 21.0 / 60.0, 1.5, "%.0f deg/s" % rate)
	assert_eq(a.tier, &"heavy")


func test_off_the_ring_is_fixed_at_the_pick_and_he_stands() -> void:
	var off: KronkPressTuning = KronkPressTuning.new()
	off.on = false
	_moves.press.tuning = off
	var at: Vector2 = Vector2(8.0, 0.0)
	assert_not_null(_begin(&"magnet_slam", at))
	_step(at)
	var first: Vector2 = _fight.origin
	for i: int in 30:
		at += Vector2(0.0, 0.05)
		_step(at)
	assert_eq(_fight.origin, first)
	assert_eq(_fight.body.pos, Vector2.ZERO)
	assert_gt(_moves.press.meter.live_ticks, 0, "the meter still counts")
	assert_eq(
		_moves.press.meter.still_ticks,
		_moves.press.meter.live_ticks,
		"he neither walked nor turned"
	)


func test_a_swing_seen_mid_blow_is_let_go_so_he_answers_what_he_sees_once_free() -> void:
	var r: BossReactions = _fight.brain.reactions
	var row: BossReactions.Row = null
	for each: BossReactions.Row in r.rows:
		row = each if each.on == &"windup" else row
	assert_not_null(row, "bosses.json kronk: a swing winding up -> the jab")
	assert_true(&"windup" in _p.fresh)
	assert_not_null(_begin(&"magnet_slam", Vector2(5.0, 0.0)))
	while _fight.state != BossFight.State.RECOVER:
		_step(Vector2(5.0, 0.0))
	row.seen = _tick
	_step(Vector2(5.0, 0.0))
	assert_eq(row.seen, -1, "let go while he is busy")
	assert_eq(row.ready, 0, "no cooldown started")
	assert_eq(r.missed, 0, "not a miss")
	assert_eq(_moves.press.unseen, 1)


func test_he_comes_on_through_a_far_blows_whole_tell() -> void:
	assert_true(&"magnet_pull" in _p.advance)
	var a: BossAttack = _begin(&"magnet_pull", Vector2(16.0, 0.0))
	_fight.locked = a.lead > 0  # as BossBrain.idle does: a led row is fixed from its first tick
	var zone: Vector2 = _fight.origin
	while _fight.state == BossFight.State.WINDUP:
		_step(Vector2(16.0, 0.0))
	assert_gt(_fight.body.pos.x, 0.3, "he walked on while the magnet charged")
	assert_eq(_fight.origin, zone, "the pull comes from where its tell began")
	assert_eq(_fight.attack, a)
