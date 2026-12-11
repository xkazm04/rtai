extends GutTest
## He bounds in and strikes (KronkLanding, kronk.json weight.land_rows): the pick made on a lurch's
## landing is a land row when one fits Rivet; out of their reach the landing holds nothing back.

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


func test_he_bounds_in_and_stamps() -> void:
	@warning_ignore("return_value_discarded")
	_run(Vector2(12.0, 0.0), 1)
	assert_eq(_moves.stride.lurch, KronkStride.Lurch.CROUCH)
	var spot: Vector2 = _moves.stride.land_at
	@warning_ignore("return_value_discarded")
	_run(spot + Vector2(3.6, 0.0), 60)
	assert_eq(_moves.land_follows, 1, "he landed beside Rivet")
	assert_not_null(_fight.attack)
	assert_has(_t.land_rows, _fight.attack.id, "the blow after the landing is a land row")


func test_out_of_their_reach_the_landing_holds_nothing_back() -> void:
	@warning_ignore("return_value_discarded")
	_run(Vector2(30.0, 0.0), 60)
	assert_eq(_moves.land_follows, 0, "Rivet is past the stomp's and the jab's reach")
