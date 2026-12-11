extends GutTest
## Kronk's magnet as a thing Rivet works on (KronkMagnet, under --boss-brain): in the ground
## after a slam it is a body at the ring, what it takes goes on to Kronk, and enough of it jams
## the magnet: the slams, the pull and the hurl are off and he comes in.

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
	_fight.brain = BossBrain.new(_fight, reg.stream(&"magnet_test"))
	_moves = _fight.moves as KronkMoves
	@warning_ignore("return_value_discarded")
	_fight.step(0, Vector2(8.0, 0.0), 0.6)  # the first tick under the brain arms the duel rows
	_tick = 0


func _slam(target: Vector2) -> void:
	_fight.begin(_fight.spec.attacks[&"magnet_slam"], target)
	_step(target, _fight.attack.windup)


func _step(target: Vector2, ticks: int) -> void:
	for i: int in ticks:
		_tick += 1
		@warning_ignore("return_value_discarded")
		_fight.step(_tick, target, 0.6)


func test_the_magnet_is_a_body_at_the_ring_while_it_is_in_the_ground() -> void:
	var at: Vector2 = Vector2(8.0, 0.0)
	_fight.begin(_fight.spec.attacks[&"magnet_slam"], at)
	_step(at, _fight.attack.windup - 1)
	assert_false(_moves.magnet.stuck, "not through the tell")
	assert_eq(_moves.bodies().size(), 0)
	_step(at, 2)
	assert_eq(_fight.state, BossFight.State.ACTIVE)
	assert_true(_moves.magnet.stuck)
	assert_almost_eq(_moves.magnet.body.pos, at, Vector2(0.01, 0.01))
	assert_eq(_moves.bodies(), [_moves.magnet.body] as Array[Fighter])
	_step(at, _fight.attack.active + _t.magnet_stuck_ticks - 2)
	assert_eq(_fight.state, BossFight.State.RECOVER)
	assert_true(_moves.magnet.stuck, "the first stuck_s of the recovery")
	_step(at, 2)
	assert_false(_moves.magnet.stuck, "then it rips free")


func test_without_the_brain_there_is_no_magnet_body() -> void:
	_fight.brain = null
	_moves.magnet.used = false  # before_each stepped once under the brain
	_slam(Vector2(8.0, 0.0))
	_step(Vector2(8.0, 0.0), 3)
	assert_false(_moves.magnet.stuck)
	assert_false(_moves.magnet.used, "and nothing of it in the hash")


func test_what_it_takes_goes_on_to_kronk_and_adds_up_to_a_jam() -> void:
	var m: KronkMagnet = _moves.magnet
	m.body.hp -= 12.0
	assert_eq(m.take(12.0, 100), 12.0 * _t.magnet_hp_k)
	assert_eq(m.body.hp, KronkMagnet.HP, "the body only measures the hit")
	assert_eq(m.jam, 12.0)
	assert_false(m.jammed(100))
	assert_eq(m.take(_t.magnet_jam_hp - 12.0, 130), (_t.magnet_jam_hp - 12.0) * _t.magnet_hp_k)
	assert_true(m.jammed(130))
	assert_eq(m.jams, 1)
	assert_eq(m.jam, 0.0, "the count starts over")
	assert_true(m.jammed(130 + _t.magnet_jam_ticks - 1))
	assert_false(m.jammed(130 + _t.magnet_jam_ticks))


func test_a_jam_turns_off_the_rows_that_need_the_magnet() -> void:
	_step(Vector2(8.0, 0.0), 1)
	@warning_ignore("return_value_discarded")
	_moves.magnet.take(_t.magnet_jam_hp, _tick)
	_step(Vector2(8.0, 0.0), 1)
	var until: int = _moves.magnet.jammed_until
	for id: StringName in [&"magnet_slam", &"magnet_slam_twin", &"magnet_pull", &"scrap_hurl"]:
		assert_true(id in _t.magnet_rows)
		assert_gte(_fight.ready_at[id], until, "%s waits for the jam to clear" % id)
	var claw: int = _fight.ready_at.get(&"claw_jab", 0)
	assert_lt(claw, until, "the claw is his own")


func test_jammed_he_lurches_in_from_any_distance_worth_a_lurch() -> void:
	_fight.spec.brain = {
		"gap_s": 999.0,
		"keep_m": 3.6,
		"move_mps": 3.8,
		"dash": {"mps": 11.0, "m": 5.0, "cd_s": 4.0, "when_m": 10.5},
	}
	var near: Vector2 = Vector2(8.0, 0.0)
	_step(near, 3)
	assert_eq(_moves.stride.lurches, 0, "8 m is inside when_m: he walks")
	@warning_ignore("return_value_discarded")
	_moves.magnet.take(_t.magnet_jam_hp, _tick)
	_step(near, 2)
	assert_eq(_moves.stride.lurches, 1)
