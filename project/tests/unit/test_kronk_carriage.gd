extends GutTest
## How Kronk carries his trunk (KronkCarriage): every blow is told on the body, a hit rocks him,
## a broken stance drops him on his knees, beaten he sags.

var _fight: BossFight
var _tick: int = 0


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	_fight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, reg)
	_fight.start()
	_fight.body.facing = Vector2.RIGHT
	_tick = 0


func _step(target: Vector2, ticks: int) -> void:
	for i: int in ticks:
		_tick += 1
		@warning_ignore("return_value_discarded")
		_fight.step(_tick, target, 0.6)


func _pose() -> Vector3:
	return KronkCarriage.of(_fight, Vector2.RIGHT)


func test_standing_he_is_upright() -> void:
	_step(Vector2(8.0, 0.0), 1)
	assert_eq(_pose(), Vector3.ZERO)


func test_he_rears_back_through_a_slams_tell_and_throws_his_weight_after_it() -> void:
	var at: Vector2 = Vector2(8.0, 0.0)
	_fight.begin(_fight.spec.attacks[&"magnet_slam"], at)
	_step(at, _fight.attack.windup - 1)
	assert_lt(_pose().x, -KronkCarriage.REAR_PX * 0.9, "back, away from the ring")
	_step(at, 2)
	assert_eq(_fight.state, BossFight.State.ACTIVE)
	assert_almost_eq(_pose().x, KronkCarriage.THROW_PX, 0.01)
	_step(at, _fight.attack.active + _fight.attack.recovery / 2)
	assert_almost_eq(_pose().x, 0.0, 0.01, "upright again well inside the recovery")


func test_he_rises_for_the_stomp_and_drops() -> void:
	var at: Vector2 = Vector2(2.0, 0.0)
	_fight.begin(_fight.spec.attacks[&"stomp"], at)
	_step(at, _fight.attack.windup - 1)
	assert_lt(_pose().z, -KronkCarriage.RISE_PX * 0.9, "taller")
	_step(at, 2)
	assert_almost_eq(_pose().z, KronkCarriage.DROP_PX, 0.01)


func test_he_twists_into_the_sweep() -> void:
	var at: Vector2 = Vector2(5.0, 0.0)
	_fight.begin(_fight.spec.attacks[&"crane_sweep"], at)
	_step(at, _fight.attack.windup + 1)
	assert_almost_eq(absf(_pose().y), KronkCarriage.TWIST_PX, 0.01, "across his aim")
	assert_almost_eq(_pose().x, 0.0, 0.01)


func test_a_hit_rocks_him_away_from_rivet() -> void:
	_step(Vector2(8.0, 0.0), 5)
	@warning_ignore("return_value_discarded")
	_fight.hurt(5.0)
	assert_almost_eq(_pose().x, KronkCarriage.HURT_PX, 0.01)
	_step(Vector2(8.0, 0.0), KronkCarriage.HURT_TICKS)
	assert_eq(_pose(), Vector3.ZERO)


func test_a_broken_stance_drops_him_on_his_knees_and_he_rises_before_it_ends() -> void:
	assert_eq(KronkCarriage.kneel(0, 180), 0.0)
	assert_eq(KronkCarriage.kneel(KronkCarriage.KNEEL_TICKS, 180), 1.0)
	assert_eq(KronkCarriage.kneel(100, 180), 1.0)
	assert_eq(KronkCarriage.kneel(180, 180), 0.0, "up as the break ends")
	_step(Vector2(8.0, 0.0), 1)
	assert_true(_fight.knock_down(180, 1.6))
	_step(Vector2(8.0, 0.0), 60)
	assert_almost_eq(_pose().z, KronkCarriage.KNEEL_PX, 0.01)
	assert_almost_eq(_pose().x, KronkCarriage.KNEEL_LEAN_PX, 0.01, "forward, over his knees")


func test_beaten_he_sags() -> void:
	_step(Vector2(8.0, 0.0), 1)
	_fight.state = BossFight.State.DEFEATED
	_fight.t = KronkCarriage.SAG_TICKS
	assert_almost_eq(_pose().z, KronkCarriage.SAG_PX, 0.01)


func test_the_storm_rises_he_draws_himself_up() -> void:
	_fight.state = BossFight.State.TRANSITION
	_fight.t = int(KronkCarriage.ROAR_TICKS / 2.0)
	assert_almost_eq(_pose().z, -KronkCarriage.RISE_PX * 1.3, 0.01, "taller than for a stomp")
	assert_gt(KronkPoses.magnet(_fight).z, KronkPoses.REST_H_M + 2.0, "the magnet over him")
	_fight.t = int(KronkCarriage.ROAR_TICKS)
	assert_almost_eq(_pose().z, 0.0, 0.01, "and comes back down before the storm begins")


func test_a_hit_lights_him_cream_not_orange() -> void:
	var f: Color = KronkCarriage.FLASH
	assert_gt(f.v, 1.0, "brighter")
	assert_lt(f.r - f.b, 0.1, "no warm cast: amber is fire in the colour law")
