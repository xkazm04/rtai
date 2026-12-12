extends GutTest

var f: BossFight


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var rng: RandomNumberGenerator = RngRegistry.new(11).stream(spec.rng)
	f = BossFight.new(spec, rng, Vector2.ZERO)
	f.moves = BossMoves.new()
	f.brain = BossBrain.new(f, rng)
	f.track = BossTrack.new(BossTrackRow.shipped(spec.id))
	f.track.target_r = 0.4
	f.start()


func test_cut_uses_velocity_and_preserves_a_steps_length() -> void:
	var at: Vector2 = Vector2.RIGHT * 10.0
	f.brain.feed(f, at)
	f.brain.seen.vel = Vector2.DOWN * 5.0
	f.body.pos = Vector2.RIGHT * 0.2
	f.track.walk.idle(f, Vector2.ZERO, at)
	assert_almost_eq(f.body.pos.length(), 0.2, 0.0001)
	assert_almost_eq(f.body.pos.angle(), atan2(3.0, 10.0), 0.0001)
	assert_eq(BossTrackWalk.intercept(at, Vector2.LEFT * 100.0, 0.6), Vector2.RIGHT)
	assert_eq(BossTrackWalk.intercept(Vector2.ZERO, Vector2.UP, 0.6), Vector2.ZERO)


func test_keeps_an_authored_slip_and_a_committed_landing() -> void:
	var at: Vector2 = Vector2.RIGHT * 10.0
	f.brain.feed(f, at)
	f.brain.seen.vel = Vector2.UP * 5.0
	f.body.pos = Vector2.DOWN * 0.2
	f.track.walk.idle(f, Vector2.ZERO, at)
	assert_eq(f.body.pos, Vector2.DOWN * 0.2)
	f.body.pos = Vector2.RIGHT * 0.15
	f.brain.mover.hold = true
	f.track.walk.idle(f, Vector2.ZERO, at)
	assert_eq(f.body.pos, Vector2.RIGHT * 0.15)


func test_unreachable_pick_waits_unless_rivet_is_closing() -> void:
	var a: BossAttack = f.spec.attacks[&"royal_charge"]
	f.body.radius_m = 1.0
	assert_true(a.fits(18.0))
	assert_false(BossTrackCheck.fits(f, a, 18.0))
	assert_true(BossTrackCheck.fits(f, a, 15.6))
	f.brain.seen.closing = 15.0
	assert_true(BossTrackCheck.fits(f, a, 18.0))
	f.track = null
	assert_true(BossTrackCheck.fits(f, a, 18.0))


func test_reaction_remains_pending_when_the_blow_cannot_reach() -> void:
	var trigger: BossReactions.Row = BossReactions.Row.new()
	trigger.move = &"royal_charge"
	trigger.seen = 0
	f.brain.reactions.rows = [trigger]
	f.brain.feed(f, Vector2(19.0, 0.0))
	assert_null(f.brain.reactions.take(f, f.brain.seen))
	assert_eq(trigger.seen, 0)
	f.brain.feed(f, Vector2(10.0, 0.0))
	assert_eq(f.brain.reactions.take(f, f.brain.seen), f.spec.attacks[trigger.move])
	assert_eq(trigger.seen, -1)


func test_recovery_closes_and_turns_even_while_cooling() -> void:
	var target: Vector2 = Vector2.RIGHT * 10.0
	f.body.facing = Vector2.UP
	f.brain.feed(f, target)
	f.brain.seen.vel = Vector2.DOWN * 5.0
	f.state = BossFight.State.RECOVER
	f.track.planted = true
	f.attack = f.spec.attacks[&"press_jab"]
	f.ready_at[f.attack.id] = 900
	@warning_ignore("return_value_discarded")
	f.step(1, target, 0.4)
	assert_false(f.locked)
	assert_eq(f.t, 1)
	assert_eq(f.state, BossFight.State.RECOVER)
	assert_eq(f.ready_at[f.attack.id], 900)
	assert_almost_eq(f.body.pos.length(), 2.8 / 60.0, 0.0001)
	assert_almost_eq(f.body.pos.angle(), atan2(3.0, 10.0), 0.0001)
	assert_almost_eq(rad_to_deg(f.body.facing.angle()), -85.0, 0.001)


func test_near_step_keeps_the_punish_in_reach_for_the_whole_window() -> void:
	var target: Vector2 = Vector2.RIGHT * 2.0
	f.state = BossFight.State.RECOVER
	f.attack = f.spec.attacks[&"press_jab"]
	var a: BossAttack = f.attack
	watch_signals(f)
	for tick: int in a.recovery:
		var before: Vector2 = f.body.pos
		f.brain.feed(f, target)
		@warning_ignore("return_value_discarded")
		f.step(tick + 1, target, 0.4)
		assert_ne(before, f.body.pos)
		assert_almost_eq(f.body.pos.distance_to(target), 2.0, 0.0001)
		if tick < a.punish and tick + 1 < a.recovery:
			assert_almost_eq(f.hurt(0.1), 0.1 * a.punish_k, 0.001)
	assert_signal_emit_count(f, "attack_recovered", 1)
	assert_eq(f.state, BossFight.State.IDLE)


func test_fills_a_stationary_idle_but_leaves_a_daze_or_skid_alone() -> void:
	var target: Vector2 = Vector2.RIGHT * 2.0
	f.brain.feed(f, target)
	f.dazed = 1
	f.track.walk.idle(f, Vector2.ZERO, target)
	assert_eq(f.body.pos, Vector2.ZERO)
	f.dazed = 0
	f.track.walk.idle(f, Vector2.ZERO, target)
	assert_almost_eq(f.body.pos.length(), 2.8 * 0.55 / 60.0, 0.0001)
	var coast: Vector2 = f.body.pos
	f.track.walk.recover(f, Vector2.ZERO, target)
	assert_eq(f.body.pos, coast)
	f.brain.seen.hp_frac = 0.0
	f.track.walk.idle(f, coast, target)
	assert_eq(f.body.pos, coast)


func test_car_steers_at_its_standing_rate_without_strafing() -> void:
	var car: KingMoves = KingMoves.new()
	f.moves = car
	car.arm(f, KingDuel.shipped())
	car.drive.heading = Vector2.RIGHT
	f.body.facing = Vector2.RIGHT
	var target: Vector2 = Vector2.DOWN * 12.0
	f.brain.feed(f, target)
	f.track.walk.recover(f, f.body.pos, target)
	assert_eq(f.body.pos, Vector2.ZERO)
	assert_almost_eq(car.drive.heading.angle(), car.drive.turn * car.drive.pivot_k, 0.0001)
	assert_almost_eq(rad_to_deg(f.aim.angle()), 5.0, 0.0001)


func _drive(speed: float) -> KingCarDrive:
	var car: KingMoves = KingMoves.new()
	f.moves = car
	car.arm(f, KingDuel.shipped())
	f.start()
	f.state = BossFight.State.RECOVER
	f.attack = f.spec.attacks[&"hunt_ram"]
	f.body.facing = Vector2.RIGHT
	car.drive.rammed(Vector2.RIGHT, speed)
	return car.drive


func _drive_tick(at: Vector2) -> void:
	f.brain.feed(f, at)
	@warning_ignore("return_value_discarded")
	f.step(f.now() + 1, at, 0.4)


func test_car_takes_one_driven_step_a_tick_once_the_skid_ends() -> void:
	var drive: KingCarDrive = _drive(0.0)
	var metres: float = 0.0
	for tick: int in 18:
		_drive_tick(Vector2.RIGHT * 18.0)
		var mps: float = minf(2.8, (tick + 1) * drive.accel * SimClock.TICK_DT)
		metres += mps * SimClock.TICK_DT
		assert_almost_eq(drive.speed, mps, 0.0001)
		assert_almost_eq(f.body.pos.x, metres, 0.0001)
		assert_eq(f.body.pos.y, 0.0)
	assert_eq(f.state, BossFight.State.RECOVER)


func test_car_keeps_a_fast_skid_and_stops_for_a_punish() -> void:
	var drive: KingCarDrive = _drive(12.0)
	_drive_tick(Vector2.RIGHT * 18.0)
	var skid: float = 12.0 - drive.brake * KingCarDrive.SKID_K * SimClock.TICK_DT
	var ground: float = maxf(skid, 12.0 - drive.grip * SimClock.TICK_DT)
	assert_almost_eq(f.body.pos.x, ground * SimClock.TICK_DT, 0.0001)
	assert_almost_eq(drive.speed, skid, 0.0001)
	drive.halt()
	var before: Vector2 = f.body.pos
	_drive_tick(before + Vector2.RIGHT * 2.0)
	assert_eq(f.body.pos, before)
	_drive_tick(before + Vector2.LEFT * 14.0)
	assert_eq(f.body.pos, before)
	f.brain.seen.los_blocked = true
	_drive_tick(before + Vector2.RIGHT * 14.0)
	assert_eq(f.body.pos, before)
