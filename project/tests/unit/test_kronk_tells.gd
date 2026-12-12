extends GutTest
## Kronk's blows told by his body with the floor zones off (n38 gap 1, KronkPoses): the hunting
## magnet hangs over its ring and hitches up its cable on the lock tick; the jab draws the claw
## straight back, the backhand winds it across his body to the far side and swings back.

var _fight: BossFight
var _moves: KronkMoves
var _tick: int = 0


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	_fight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, reg)
	_fight.start()
	_fight.brain = BossBrain.new(_fight, reg.stream(&"tells_test"))
	_moves = _fight.moves as KronkMoves
	_tick = 0


func _step(at: Vector2) -> void:
	_tick += 1
	_fight.brain.feed(_fight, at)
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, at, 0.6)


func _tell(id: StringName, at: Vector2) -> void:
	_fight.brain.feed(_fight, at)
	_fight.begin(_fight.spec.attacks[id], at)
	_step(at)


func test_the_hunting_magnet_hitches_up_its_cable_at_the_lock() -> void:
	_tell(&"magnet_slam", Vector2(8.0, 0.0))
	var lock: int = KronkPoses.hitch_at(_fight)
	assert_eq(lock, _moves.press.lock_t)
	while _fight.t < lock - 1:
		_step(Vector2(8.0, 0.0))
	assert_almost_eq(KronkPoses.magnet(_fight).z, KronkPoses.HUNT_H_M, 0.001, "hangs low")
	for i: int in int(KronkPoses.HITCH_TICKS) + 1:
		_step(Vector2(8.0, 0.0))
	var up: float = KronkPoses.HUNT_H_M + KronkPoses.HITCH_M
	assert_almost_eq(KronkPoses.magnet(_fight).z, up, 0.001, "hitched up: move now")


func test_without_the_brain_the_magnet_does_not_hunt() -> void:
	_fight.brain = null
	_fight.begin(_fight.spec.attacks[&"magnet_slam"], Vector2(8.0, 0.0))
	_tick += 1
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, Vector2(8.0, 0.0), 0.6)
	assert_eq(KronkPoses.hitch_at(_fight), -1)


func test_the_jab_draws_back_and_the_backhand_winds_across_him() -> void:
	_tell(&"claw_jab", Vector2(4.5, 0.0))
	while _fight.state == BossFight.State.WINDUP and _fight.t < _fight.attack.windup - 1:
		_step(Vector2(4.5, 0.0))
	var jab: Vector2 = KronkPoses.claw_at(_fight) - _fight.body.pos
	assert_lt(jab.dot(_fight.aim), 0.0, "the jab's claw is drawn back behind him")
	var rest_side: float = signf(sin(-KronkPoses.CLAW_SIDE))  # the claw rests on this side
	_fight.state = BossFight.State.IDLE
	_tell(&"claw_back", Vector2(4.5, 0.0))
	while _fight.state == BossFight.State.WINDUP and _fight.t < _fight.attack.windup - 1:
		_step(Vector2(4.5, 0.0))
	var back: Vector2 = KronkPoses.claw_at(_fight) - _fight.body.pos
	assert_ne(signf(_fight.aim.cross(back)), rest_side, "wound across to the far side")
	assert_gt(back.length(), 2.0, "out wide, not tucked in")


func test_the_storm_crouch_is_longer_and_leans_toward_the_landing() -> void:
	var st: KronkStride = _moves.stride
	var w: KronkTuning = _moves.tuning
	assert_eq(st.crouch_for(w), w.crouch_ticks, "the yard's crouch")
	KronkQuake.storm(st, w)
	assert_eq(st.crouch_for(w), roundi(0.35 * 60.0), "the storm's")
	st.lurch = KronkStride.Lurch.CROUCH
	st.beat = st.crouch_for(w)
	st.land_at = _fight.body.pos + Vector2(5.0, 0.0)
	var lean: Vector3 = KronkCarriage.of(_fight, Vector2.LEFT)
	assert_almost_eq(lean.x, KronkCarriage.CROUCH_LEAN_PX, 0.01, "his weight goes where he lands")


func test_a_rivet_behind_him_leaves_the_giant_near_solid() -> void:
	assert_almost_eq(
		KronkCarriage.shade(_fight, 1.0).a, 0.75, 0.001, "KronkXray draws Rivet over him"
	)
	assert_almost_eq(KronkCarriage.shade(_fight, 0.0).a, 1.0, 0.001)


func test_a_reaction_snaps_his_trunk_at_rivet_at_the_tell_start() -> void:
	_tell(&"claw_jab", Vector2(4.5, 0.0))
	var plain: Vector3 = KronkCarriage.of(_fight, Vector2.LEFT)
	_fight.brain.why = BossPicker.REACTION
	var snap: Vector3 = KronkCarriage.of(_fight, Vector2.LEFT)
	var k: float = 1.0 - 1.0 / KronkCarriage.NOTICE_TICKS
	assert_almost_eq((snap - plain).x, KronkCarriage.NOTICE_PX * k, 0.01, "at Rivet: I saw that")


func test_the_hitch_is_heard_once_and_he_tugs_at_the_stuck_magnet() -> void:
	var beats: KronkBeats = KronkBeats.new()
	beats.sound = autofree(KronkSound.new())  # no service: it only counts what was asked
	_tell(&"magnet_slam", Vector2(8.0, 0.0))
	while _fight.state == BossFight.State.WINDUP:
		beats.watch(_fight, _moves)
		_step(Vector2(8.0, 0.0))
	var clanks: int = beats.sound.asked.get(KronkSound.HITCH, 0)
	assert_eq(clanks, 1, "one clank at the lock")
	while not _moves.magnet.stuck:
		_step(Vector2(20.0, 0.0))
	var tug: Vector3 = KronkCarriage.of(_fight, Vector2.LEFT)
	var to: Vector2 = (_fight.origin - _fight.body.pos).normalized()
	assert_gt(Vector2(tug.x, tug.y).dot(to), 0.0, "he leans after the magnet")


func test_the_stomp_hoists_the_magnet_out_of_the_way_and_never_drops_it_on_his_feet() -> void:
	_tell(&"stomp", Vector2(2.0, 0.0))
	while _fight.state == BossFight.State.WINDUP:
		_step(Vector2(2.0, 0.0))
	var m: Vector3 = KronkPoses.magnet(_fight)
	assert_eq(_fight.state, BossFight.State.ACTIVE)
	assert_almost_eq(m.z, KronkPoses.REST_H_M + KronkPoses.STOMP_HOIST_M, 0.001, "up, not down")
	assert_gt(Vector2(m.x, m.y).distance_to(_fight.body.pos), 3.0, "at his side, not over his feet")
