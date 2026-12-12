extends GutTest
## Check the live flag paths and the actual boss scripts, including first-tick lock writers.

## n38 merge: true while --boss-track and KronkPress both steer the slam ring
## (see the two pending tests).
const SKIP_KRONK: String = (
	"n38 merge: Kronk tracks his own ring (KronkPress); --boss-track must skip"
	+ " bosses that track themselves before this holds"
)

var _kronk_owns_ring: bool = true


func after_each() -> void:
	LaunchArgs.parse()


func _fight(id: StringName, flags: PackedStringArray) -> BossFight:
	LaunchArgs.parse(flags)
	var spec: BossSpec = BossSpec.shipped(id)
	var rng: RngRegistry = RngRegistry.new(5)
	var f: BossFight = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	f.moves.bind(f, rng)
	f.brain = BossBrain.enrol(f, rng.stream(spec.rng))
	f.start()
	f.body.facing = Vector2.RIGHT
	return f


func _tracked(id: StringName) -> BossFight:
	return _fight(id, ["--boss-brain=on", "--boss-track=on"])


func _step(f: BossFight, at: Vector2) -> void:
	f.brain.feed(f, at)
	@warning_ignore("return_value_discarded")
	f.step(f.now() + 1, at, 0.4)


func test_needs_both_flags_and_leaves_existing_early_lock_alone() -> void:
	assert_null(_fight(&"king", ["--boss-track=on"]).track)
	var f: BossFight = _fight(&"king", ["--boss-brain=on"])
	assert_null(f.track)
	assert_null(_fight(&"king", ["--boss-brain=on", "--boss-track=off"]).track)
	f.begin(f.spec.attacks[&"hunt_ram"], Vector2.RIGHT * 10.0)
	_step(f, Vector2.RIGHT * 10.0)
	assert_true(f.locked)
	assert_null(BossTrackRow.shipped(&"king_gang"))


func test_turn_budget_and_lead_are_per_tick_even_on_a_led_snap_row() -> void:
	for id: StringName in [&"king", &"servo", &"kronk", &"torque", &"krump"]:
		var f: BossFight = _tracked(id)
		var a: BossAttack = BossAttack.new()
		a.snap = true
		a.lead = 30
		f.begin(a, Vector2.UP * 8.0)
		var per_tick: float = f.track.row.turn_dps * SimClock.TICK_DT
		assert_almost_eq(rad_to_deg(f.aim.angle()), -per_tick, 0.001)
		_step(f, Vector2.UP * 8.0)
		assert_almost_eq(rad_to_deg(f.aim.angle()), -2.0 * per_tick, 0.001)


func test_linear_lead_and_close_range_cap() -> void:
	var f: BossFight = _tracked(&"king")
	f.brain.feed(f, Vector2(10.0, -0.05))
	f.brain.feed(f, Vector2(10.0, 0.0))
	f.begin(BossAttack.new(), Vector2.RIGHT * 10.0)
	assert_almost_eq(f.aim.angle(), atan2(3.0 * 0.19, 10.0), 0.0001)
	f.brain.seen.vel = Vector2.DOWN * 20.0
	for i: int in 10:
		@warning_ignore("return_value_discarded")
		f.step(i + 1, Vector2.RIGHT, 0.4)
	assert_almost_eq(f.aim.angle(), atan2(0.5, 1.0), 0.0001)


func test_torque_leads_a_runner_for_twelve_ticks_then_holds_the_lunge() -> void:
	var f: BossFight = _tracked(&"torque")
	var a: BossAttack = f.spec.attacks[&"lunge"]
	var at: Vector2 = Vector2(6.0, -0.1 * (a.windup - 18))
	f.brain.feed(f, at)
	f.begin(a, at)
	while f.tell_left() > 18:
		at.y += 0.1
		_step(f, at)
	assert_true(f.locked)
	assert_almost_eq(f.aim.angle(), atan2(1.2, 6.0), 0.0001)
	var aim: Vector2 = f.aim
	_step(f, Vector2(6.0, -1.0))
	assert_eq(f.aim, aim)


func test_every_placement_keeps_aim_and_origin_from_the_exact_plant() -> void:
	var cases: Dictionary[StringName, StringName] = {
		&"hunt_ram": &"king",
		&"duel_slam": &"king",
		&"rotor_swipe": &"servo",
		&"rotor_vault": &"servo",
		&"pad_slam": &"servo",
		&"magnet_slam": &"kronk",
		&"airstrike": &"krump",
		&"spin_kick": &"torque",
		&"wall_kick": &"torque",
	}
	for id: StringName in cases:
		_check_plant(_tracked(cases[id]), id)


func _check_plant(f: BossFight, id: StringName) -> void:
	var a: BossAttack = f.spec.attacks[id]
	var at: Vector2 = Vector2.RIGHT * 5.0
	f.begin(a, at)
	f.locked = true  # plant an old led-row write
	assert_false(f.locked, id)
	while f.tell_left() > 18:  # the crane applies its duel timings on the first step
		_step(f, at + Vector2.DOWN * 0.02 * f.t)
		assert_eq(f.locked, f.tell_left() == 18, id)
	assert_true(f.locked, id)
	assert_gt(f.aim.y, 0.0, id)
	var spot: Vector2 = f.origin
	var aim: Vector2 = f.aim
	for i: int in 18 + a.active:
		_step(f, Vector2.LEFT * 10.0)
		assert_eq(f.origin, spot, id)
		assert_eq(f.aim, aim, id)
	assert_eq(f.state, BossFight.State.RECOVER, id)
	assert_false(f.landed, id)


func test_crane_respects_the_actual_boom_length() -> void:
	if _kronk_owns_ring:
		pending(SKIP_KRONK)
		return
	var f: BossFight = _tracked(&"kronk")
	f.begin(f.spec.attacks[&"magnet_slam"], Vector2.RIGHT * 30.0)
	_step(f, Vector2.RIGHT * 30.0)
	assert_eq(f.origin, Vector2.RIGHT * 12.0)
	_step(f, Vector2.RIGHT * 1.0)
	assert_almost_eq(f.origin.x, 3.2, 0.001)


func test_checked_swing_has_a_short_punishable_step_and_no_completion_signal() -> void:
	var f: BossFight = _tracked(&"king")
	f.moves = BossMoves.new()
	var a: BossAttack = f.spec.attacks[&"press_jab"]
	var at: Vector2 = Vector2.RIGHT * 3.0
	watch_signals(f)
	f.begin(a, at)
	var ready: int = f.ready_at[a.id]
	for i: int in a.windup - 19:
		_step(f, at)
	assert_eq(f.state, BossFight.State.WINDUP)
	at = Vector2.RIGHT * 8.0
	_step(f, at)
	assert_eq(f.state, BossFight.State.CHECK)
	assert_false(f.locked)
	assert_almost_eq(f.hurt(1.0), a.punish_k, 0.001)
	assert_eq(f.track.row.check_ticks, 21)
	for i: int in 20:
		var before: Vector2 = f.body.pos
		_step(f, at)
		assert_eq(f.state, BossFight.State.CHECK)
		assert_ne(before, f.body.pos)
	_step(f, at)
	assert_eq(f.state, BossFight.State.IDLE)
	assert_eq(f.ready_at[a.id], ready)
	assert_signal_not_emitted(f, "attack_active")
	assert_signal_not_emitted(f, "attack_recovered")
	assert_eq(f.brain.chain_from, &"")


func test_charge_reach_is_swept_contact_limited_by_active_ticks() -> void:
	var f: BossFight = _tracked(&"king")
	f.body.radius_m = 1.0
	var a: BossAttack = f.spec.attacks[&"royal_charge"]
	a.width_m = 1.0
	a.active = 12  # 15 m/s for 12 ticks, plus 1.0 + 0.5 + 0.5 contact
	f.begin(a, Vector2.RIGHT * 3.0)
	assert_true(BossTrackCheck.reaches(f, Vector2(5.0, 0.0), 0.5))
	assert_false(BossTrackCheck.reaches(f, Vector2(5.01, 0.0), 0.5))
	assert_false(BossTrackCheck.reaches(f, Vector2(2.0, 2.01), 0.5))
	a.active = 120
	assert_false(BossTrackCheck.reaches(f, Vector2(15.1, 0.0), 0.5))


func test_aborted_slam_cannot_leave_a_stuck_magnet() -> void:
	if _kronk_owns_ring:
		pending(SKIP_KRONK)
		return
	var f: BossFight = _tracked(&"kronk")
	var crane: KronkMoves = f.moves as KronkMoves
	f.begin(f.spec.attacks[&"magnet_slam"], Vector2.RIGHT * 6.0)
	while f.state == BossFight.State.WINDUP:
		_step(f, Vector2.RIGHT * 21.0)
	assert_eq(f.state, BossFight.State.CHECK)
	_step(f, Vector2.RIGHT * 21.0)
	assert_false(crane.magnet.stuck)


func test_a_feint_or_drone_call_can_still_play_out_of_range() -> void:
	var f: BossFight = _tracked(&"servo")
	f.begin(f.spec.attacks[&"rack_spit"], Vector2.RIGHT)
	assert_true(BossTrackCheck.reaches(f, Vector2.LEFT * 40.0, 0.5))
