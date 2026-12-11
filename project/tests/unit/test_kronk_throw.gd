extends GutTest
## A blow of Kronk's that cost Rivet hp throws him (KronkHook._throw, kronk.json shove): away
## from Kronk (or from the slam's ring), farther for a heavy blow, and only once per blow.

var _t: KronkTuning = KronkTuning.shipped()
var _fight: BossFight
var _moves: KronkMoves
var _hook: KronkHook
var _boss: BossHook
var _rivet: Fighter


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	_fight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, reg)
	_fight.start()
	_fight.brain = BossBrain.new(_fight, reg.stream(&"throw_test"))
	_moves = _fight.moves as KronkMoves
	_boss = BossHook.new()
	_boss.fight = _fight
	_hook = KronkHook.new()
	_hook._boss = _boss
	_rivet = Fighter.make(Fighter.Kind.RIVET, 0, Vector2(4.0, 0.0), 100.0)


func _throw(ticks: int, from: int = 10) -> void:
	for i: int in ticks:
		_hook._throw(_moves, _rivet, null, from + i)


func test_a_heavy_blow_throws_him_three_metres_away_from_kronk() -> void:
	_boss.landed[&"crane_sweep"] = 1
	_throw(1)
	assert_true(_moves.hit_heavy)
	assert_eq(_moves.hit_tick, 10)
	assert_almost_eq(_rivet.pos.x, 4.0 + _t.shove_mps * SimClock.TICK_DT, 0.0001)
	_throw(30, 11)
	assert_almost_eq(_rivet.pos, Vector2(4.0 + _t.shove_heavy_m, 0.0), Vector2(0.001, 0.001))
	assert_eq(_moves.shove_left, 0.0)
	assert_eq(_moves.hit_tick, 10, "one blow, one throw")


func test_the_claw_only_shoves_him() -> void:
	_boss.landed[&"claw_jab"] = 1
	_throw(30)
	assert_false(_moves.hit_heavy)
	assert_almost_eq(_rivet.pos.x, 4.0 + _t.shove_quick_m, 0.001)


func test_a_slam_throws_him_out_of_its_ring() -> void:
	var slam: BossAttack = _fight.spec.attacks[&"magnet_slam"]
	_fight.attack = slam
	_fight.origin = Vector2(4.0, 2.0)
	_boss.landed[&"magnet_slam"] = 1
	_throw(30)
	assert_almost_eq(_rivet.pos, Vector2(4.0, -_t.shove_heavy_m), Vector2(0.001, 0.001))


func test_nothing_landed_nothing_moves() -> void:
	_throw(10)
	assert_eq(_rivet.pos, Vector2(4.0, 0.0))
	assert_eq(_moves.hit_tick, -1)
