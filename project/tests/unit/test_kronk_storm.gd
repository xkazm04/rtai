extends GutTest
## The storm (Kronk's phase 2 under --boss-brain): his lurch lands as a quake told on the
## landing spot from the crouch's first tick, it comes more often, and the halo turns faster.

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
	_fight.brain = BossBrain.new(_fight, reg.stream(&"storm_test"))
	_fight.spec.brain = {
		"gap_s": 999.0,
		"keep_m": 3.6,
		"move_mps": 3.8,
		"dash": {"mps": 11.0, "m": 5.0, "cd_s": 4.0, "when_m": 10.5},
	}
	_fight.spec.attacks = {}  # only the body moves
	_fight.body.facing = Vector2.RIGHT
	_moves = _fight.moves as KronkMoves
	_tick = 0


func _run(target: Vector2, ticks: int) -> float:
	var dealt: float = 0.0
	for i: int in ticks:
		_tick += 1
		dealt += _fight.step(_tick, target, 0.6)
	return dealt


func test_the_yard_lurch_is_no_quake() -> void:
	var rivet: Vector2 = Vector2(8.0, 0.0)
	@warning_ignore("return_value_discarded")
	_moves.magnet.take(_t.magnet_jam_hp, 0)  # jammed: he lurches from 8 m
	assert_eq(_run(rivet, _t.crouch_ticks + 40), 0.0)
	assert_eq(_moves.stride.lurches, 1)
	assert_eq(_moves.threat_away(rivet, 0.6), Vector2.ZERO)


func test_the_storm_turns_it_on_only_under_the_brain() -> void:
	_moves.phase_entered(_fight, _t.storm_phase)
	assert_eq(_moves.stride.quake_r, _t.quake_radius_m)
	assert_eq(_moves.stride.cd_k, _t.storm_lurch_cd_k)
	assert_eq(_moves.halo.spin_k, _t.storm_spin_k)
	var plain: KronkMoves = KronkMoves.new()
	_fight.brain = null
	plain.phase_entered(_fight, _t.storm_phase)
	assert_eq(plain.stride.quake_r, 0.0, "without --boss-brain the fight is the base's")


func test_the_landing_spot_is_told_from_the_crouch_and_the_quake_lands_there() -> void:
	_moves.phase_entered(_fight, _t.storm_phase)
	var rivet: Vector2 = Vector2(12.0, 0.0)
	assert_eq(_run(rivet, 1), 0.0)
	assert_eq(_moves.stride.lurch, KronkStride.Lurch.CROUCH)
	assert_almost_eq(_moves.stride.land_at, Vector2(5.0, 0.0), Vector2(0.001, 0.001))
	assert_eq(_moves.threat_away(rivet, 0.6), Vector2.ZERO, "12 m is outside the 4.6 m ring")
	var near: Vector2 = Vector2(8.0, 0.0)
	assert_eq(_moves.threat_away(near, 0.6), Vector2.RIGHT, "3 m from the spot: get out, away")
	var dealt: float = _run(near, _moves.stride.crouch_for(_t) + 27)  # n38: the storm crouches longer
	assert_eq(_moves.stride.lurch, KronkStride.Lurch.LAND)
	assert_almost_eq(_fight.body.pos, Vector2(5.0, 0.0), Vector2(0.001, 0.001))
	assert_eq(dealt, 0.0, "not before he is down")
	assert_eq(_run(near, 1), _t.quake_damage, "the tick after he lands")
	assert_eq(_run(near, 5), 0.0, "once")


func test_a_rivet_outside_the_ring_is_not_shaken() -> void:
	_moves.phase_entered(_fight, _t.storm_phase)
	var rivet: Vector2 = Vector2(12.0, 0.0)
	assert_eq(_run(rivet, _t.crouch_ticks + 60), 0.0, "7 m from the landing")


func test_the_storm_lurch_comes_back_sooner() -> void:
	_moves.phase_entered(_fight, _t.storm_phase)
	var far: Vector2 = Vector2(60.0, 0.0)
	@warning_ignore("return_value_discarded")
	_run(far, _t.crouch_ticks + 28 + _t.land_ticks + 150)
	assert_eq(_moves.stride.lurches, 2, "4 s x 0.6 = 2.4 s after the landing")
