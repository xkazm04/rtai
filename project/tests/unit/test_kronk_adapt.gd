extends GutTest
## Kronk learns the Rivet in front of him (KronkAdapt): a blow that reached Rivet makes its row
## likelier, one he got out of makes it rarer, inside fixed bounds; and the delayed slam is told.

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
	_fight.brain = BossBrain.new(_fight, reg.stream(&"adapt_test"))
	_fight.spec.brain = {"gap_s": 999.0}
	_moves = _fight.moves as KronkMoves
	_tick = 0


## Plays `id` to the end of its recovery on a Rivet who stays at `stand`.
func _play(id: StringName, aim: Vector2, stand: Vector2) -> void:
	_fight.body.pos = Vector2.ZERO  # n38: he walks on through a tell; each play starts here
	_fight.begin(_fight.spec.attacks[id], aim)
	while _fight.state != BossFight.State.IDLE:
		_tick += 1
		@warning_ignore("return_value_discarded")
		_fight.step(_tick, stand, 0.6)


func test_a_blow_that_reached_him_comes_back_more_often() -> void:
	var jab: BossAttack = _fight.spec.attacks[&"claw_jab"]
	var base: float = jab.weight
	_play(&"claw_jab", Vector2(4.0, 0.0), Vector2(4.0, 0.0))
	assert_almost_eq(_moves.adapt.k[&"claw_jab"], 1.0 + _t.adapt_gain, 0.0001)
	assert_almost_eq(jab.weight, base * (1.0 + _t.adapt_gain), 0.0001)
	for i: int in 6:
		_play(&"claw_jab", Vector2(4.0, 0.0), Vector2(4.0, 0.0))
	assert_almost_eq(jab.weight, base * _t.adapt_most, 0.0001, "never past `most`")


func test_with_the_hook_a_parried_blow_does_not_count() -> void:
	var hurts: Dictionary[StringName, int] = {}
	_moves.adapt.hurts = hurts
	var jab: BossAttack = _fight.spec.attacks[&"claw_jab"]
	var base: float = jab.weight
	_play(&"claw_jab", Vector2(4.0, 0.0), Vector2(4.0, 0.0))
	assert_almost_eq(
		jab.weight, base * (1.0 - _t.adapt_loss), 0.0001, "it reached him, cost nothing"
	)
	hurts[&"claw_jab"] = 1
	_play(&"claw_jab", Vector2(4.0, 0.0), Vector2(4.0, 0.0))
	assert_almost_eq(jab.weight, base * (1.0 - _t.adapt_loss + _t.adapt_gain), 0.0001)


func test_a_blow_he_got_out_of_is_dropped_but_never_gone() -> void:
	var jab: BossAttack = _fight.spec.attacks[&"claw_jab"]
	var base: float = jab.weight
	var out: Vector2 = Vector2(0.0, 7.6)  # past the lane's end, near enough not to be let go (n38)
	_play(&"claw_jab", Vector2(4.0, 0.0), out)
	assert_almost_eq(jab.weight, base * (1.0 - _t.adapt_loss), 0.0001)
	for i: int in 6:
		_play(&"claw_jab", Vector2(4.0, 0.0), out)
	assert_almost_eq(jab.weight, base * _t.adapt_least, 0.0001, "never under `least`")


func test_without_the_brain_nothing_is_learned() -> void:
	_fight.brain = null
	var jab: BossAttack = _fight.spec.attacks[&"claw_jab"]
	var base: float = jab.weight
	_play(&"claw_jab", Vector2(4.0, 0.0), Vector2(4.0, 0.0))
	assert_eq(jab.weight, base)
	assert_false(_moves.adapt.used)


func test_the_delayed_slam_is_the_slams_ring_told_half_a_second_longer() -> void:
	_tick += 1
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, Vector2(8.0, 0.0), 0.6)  # the first tick under the brain arms the duel rows
	var slam: BossAttack = _fight.spec.attacks[&"magnet_slam"]
	var slow: BossAttack = _fight.spec.attacks[&"magnet_slam_slow"]
	assert_eq(slam.windup, 69, "1.15 s in the duel")
	assert_eq(slow.windup - slam.windup, 33, "1.7 s against 1.15 s")
	assert_eq(slam.damage, 22.0)
	assert_eq(slam.recovery, 54)
	assert_eq(slow.radius_m, slam.radius_m)
	assert_true(&"magnet_slam_slow" in _t.reach_attacks, "the boom drops it")
	assert_true(&"magnet_slam_slow" in _t.magnet_rows, "a jam turns it off")
	_fight.begin(slow, Vector2(8.0, 0.0))
	_tick += 1
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, Vector2(8.0, 0.0), 0.6)
	assert_true(_fight.locked, "the ring is on the floor from the first tick")
	assert_almost_eq(_fight.origin, Vector2(8.0, 0.0), Vector2(0.01, 0.01))
	for phase: BossSpec.Phase in _fight.spec.phases:
		var at: int = phase.attacks.find(&"magnet_slam_slow")
		assert_eq(at, phase.attacks.find(&"magnet_slam") + 1, "listed right after the slam")


func test_without_the_brain_his_rows_are_the_bases() -> void:
	_fight.brain = null
	for i: int in 5:
		_tick += 1
		@warning_ignore("return_value_discarded")
		_fight.step(_tick, Vector2(30.0, 0.0), 0.6)
	var slam: BossAttack = _fight.spec.attacks[&"magnet_slam"]
	assert_eq(slam.windup, 60)
	assert_eq(slam.recovery, 66)
	assert_eq(slam.damage, 26.0)
	assert_eq(_fight.spec.attacks[&"crane_sweep"].damage, 20.0)
	for phase: BossSpec.Phase in _fight.spec.phases:
		assert_false(&"magnet_slam_slow" in phase.attacks, "no phase of the base fight lists it")
