extends GutTest
## Kronk's body between blows under --boss-brain (KronkStride): a walk that speeds up and brakes,
## heads for where Rivet is going, and a lurch in three beats (crouch, push, landing). He shrugs
## off a short stun. With the brain off none of it runs and the hash is the base's.

const DT: float = SimClock.TICK_DT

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
	_fight.brain = BossBrain.new(_fight, reg.stream(&"stride_test"))
	_fight.spec.brain = {
		"gap_s": 999.0,
		"keep_m": 3.6,
		"move_mps": 3.8,
		"dash": {"mps": 11.0, "m": 5.0, "cd_s": 4.0, "when_m": 10.5},
	}
	_fight.body.facing = Vector2.RIGHT
	_moves = _fight.moves as KronkMoves
	_tick = 0


func _run(target: Vector2, ticks: int, vel: Vector2 = Vector2.ZERO) -> Vector2:
	var at: Vector2 = target
	for i: int in ticks:
		_tick += 1
		at += vel * DT
		@warning_ignore("return_value_discarded")
		_fight.step(_tick, at, 0.6)
	return at


func test_the_walk_gets_up_to_speed() -> void:
	@warning_ignore("return_value_discarded")
	_run(Vector2(9.0, 0.0), 1)
	assert_almost_eq(_moves.stride.speed, _t.accel_mps2 * DT, 0.0001)
	assert_almost_eq(_fight.body.pos.x, _t.accel_mps2 * DT * DT, 0.0001)
	@warning_ignore("return_value_discarded")
	_run(Vector2(9.0, 0.0), 25)
	assert_almost_eq(_moves.stride.speed, 3.8, 0.0001, "9 m/s2: 3.8 m/s after 26 ticks")


func test_he_brakes_inside_his_keep_distance() -> void:
	@warning_ignore("return_value_discarded")
	_run(Vector2(9.0, 0.0), 30)
	var near: Vector2 = _fight.body.pos + Vector2(3.0, 0.0)
	@warning_ignore("return_value_discarded")
	_run(near, 1)
	assert_almost_eq(_moves.stride.speed, 3.8 - _t.brake_mps2 * DT, 0.0001)
	@warning_ignore("return_value_discarded")
	_run(near, 16)
	assert_eq(_moves.stride.speed, 0.0, "14 m/s2: stopped 17 ticks after 3.8 m/s")


func test_the_walk_heads_for_where_rivet_is_going() -> void:
	var at: Vector2 = _run(Vector2(8.0, 0.0), 20, Vector2(0.0, 6.0))
	var straight: Vector2 = (at - _fight.body.pos).normalized()
	var led: Vector2 = (at + Vector2(0.0, 6.0) * _t.lead_s - _fight.body.pos).normalized()
	var before: Vector2 = _fight.body.pos
	@warning_ignore("return_value_discarded")
	_run(at, 1, Vector2(0.0, 6.0))
	var went: Vector2 = (_fight.body.pos - before).normalized()
	assert_gt(went.y, straight.y, "ahead of him, not at him")
	assert_almost_eq(went.y, led.y, 0.02)


func test_the_lurch_crouches_pushes_and_lands() -> void:
	var far: Vector2 = Vector2(30.0, 0.0)
	@warning_ignore("return_value_discarded")
	_run(far, _t.crouch_ticks)
	assert_eq(_moves.stride.lurch, KronkStride.Lurch.PUSH)
	assert_eq(_fight.body.pos, Vector2.ZERO, "the crouch does not travel from a stand")
	assert_true(_fight.brain.mover.dashing(), "no blow starts in a lurch")
	@warning_ignore("return_value_discarded")
	_run(far, 28)
	assert_almost_eq(_fight.body.pos.x, 5.0, 0.0001, "5 m at 11 m/s is 28 ticks")
	assert_almost_eq(_moves.stride.land_at.x, 5.0, 0.0001, "the spot fixed when he crouched")
	assert_eq(_moves.stride.lurch, KronkStride.Lurch.LAND)
	assert_eq(_moves.stride.landed_tick, _tick)
	assert_eq(_fight.state, BossFight.State.IDLE)
	@warning_ignore("return_value_discarded")
	_run(far, _t.land_ticks)
	assert_eq(_moves.stride.lurches, 1)
	assert_eq(_fight.state, BossFight.State.WINDUP, "the landing sets up a blow: no gap")


func test_the_lurch_waits_out_its_cooldown() -> void:
	_fight.spec.brain["dash"]["cd_s"] = 4.0
	_fight.spec.attacks = {}  # nothing to pick: only the body moves
	var far: Vector2 = Vector2(60.0, 0.0)
	@warning_ignore("return_value_discarded")
	_run(far, _t.crouch_ticks + 28 + _t.land_ticks + 200)
	assert_eq(_moves.stride.lurches, 1, "4 s after the landing is not over")
	@warning_ignore("return_value_discarded")
	_run(far, 60)
	assert_eq(_moves.stride.lurches, 2)


func test_he_shrugs_off_a_short_stun_only() -> void:
	assert_true(_moves.shrugs(6), "a pistol round's 6 ticks")
	assert_false(_moves.shrugs(_t.shrug_ticks), "Ohm's bolt dazes him")
	assert_false(BossMoves.new().shrugs(6), "the default: every stun dazes")


func test_the_stride_and_the_magnet_are_hashed_only_under_the_brain() -> void:
	var fresh: StreamPeerBuffer = StreamPeerBuffer.new()
	_moves.write_state(fresh)
	@warning_ignore("return_value_discarded")
	_run(Vector2(9.0, 0.0), 1)
	var used: StreamPeerBuffer = StreamPeerBuffer.new()
	_moves.write_state(used)
	assert_eq(
		used.get_size() - fresh.get_size(),
		32 + 12 + 24,
		"the stride's 32 bytes, the magnet's 12, the press's 24 (n38)"
	)


func test_after_a_heavy_blow_the_next_pick_waits_only_the_heavy_gap() -> void:
	_fight.spec.brain["gap_s"] = 0.35
	var near: Vector2 = Vector2(3.0, 0.0)
	_fight.begin(_fight.spec.attacks[&"stomp"], near)
	while _fight.state != BossFight.State.IDLE:
		@warning_ignore("return_value_discarded")
		_run(near, 1)
	var idle: int = 1  # the tick the recovery ended is his first idle tick
	while _fight.state == BossFight.State.IDLE and idle < 60:
		@warning_ignore("return_value_discarded")
		_run(near, 1)
		idle += 1
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_lte(idle, _t.heavy_gap_ticks + 2, "not the row's 21-tick gap on top of the recovery")


func test_after_a_quick_blow_the_gap_is_the_rows() -> void:
	_fight.spec.brain["gap_s"] = 0.35
	var near: Vector2 = Vector2(3.0, 0.0)
	_fight.spec.attacks[&"claw_jab"].follows = {}
	_fight.begin(_fight.spec.attacks[&"claw_jab"], near)
	while _fight.state != BossFight.State.IDLE:
		@warning_ignore("return_value_discarded")
		_run(near, 1)
	@warning_ignore("return_value_discarded")
	_run(near, 10)
	assert_eq(_fight.state, BossFight.State.IDLE, "10 ticks into a 21-tick gap")


func test_he_keeps_headroom_below_the_floors_far_edge() -> void:
	_moves.stride.top_y = -6.0
	@warning_ignore("return_value_discarded")
	_run(Vector2(0.0, -12.0), 240)
	assert_almost_eq(_fight.body.pos.y, -6.0 + _t.headroom_m, 0.0001, "never into the top strip")


func test_a_rivet_at_his_feet_makes_him_give_ground_once() -> void:
	_fight.spec.attacks = {}
	var at: Vector2 = Vector2(2.0, 0.0)  # 1.6 m inside keep_m (3.6)
	@warning_ignore("return_value_discarded")
	_run(at, 1)
	assert_eq(_moves.stride.backsteps, 1)
	assert_almost_eq(_fight.body.pos.x, -_t.back_mps * DT, 0.0001, "away from Rivet")
	@warning_ignore("return_value_discarded")
	_run(at, 60)
	assert_almost_eq(_fight.body.pos.x, -1.6, 0.01, "one step, to keep_m from Rivet (under back.m)")
	assert_eq(_fight.body.facing, Vector2.RIGHT, "still facing him")
	@warning_ignore("return_value_discarded")
	_run(Vector2(-1.6 + 2.0, 0.0), 100)
	assert_eq(_moves.stride.backsteps, 1, "not again inside back.cd_s")
	@warning_ignore("return_value_discarded")
	_run(Vector2(_fight.body.pos.x + 2.0, 0.0), 100)
	assert_eq(_moves.stride.backsteps, 2)


func test_a_long_lurch_leaves_the_ground_in_the_view_only() -> void:
	var far: Vector2 = Vector2(30.0, 0.0)
	@warning_ignore("return_value_discarded")
	_run(far, _t.crouch_ticks)
	assert_eq(_moves.stride.airborne(), 0.0, "the push has not moved yet")
	@warning_ignore("return_value_discarded")
	_run(far, 14)
	assert_almost_eq(_moves.stride.airborne(), 1.0, 0.02, "half way: the top of the hop")
	@warning_ignore("return_value_discarded")
	_run(far, 14)
	assert_eq(_moves.stride.airborne(), 0.0, "down")
