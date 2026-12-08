extends GutTest
## BossFeel (docs/bosses/feel.md): the pick sequence's variety, the dead-time histogram.

var _fight: BossFight
var _feel: BossFeel = BossFeel.new()


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	_fight.start(0)
	_feel = BossFeel.new()


func _pick(id: StringName, tick: int) -> void:
	_fight.attack = _fight.spec.attacks[id]
	_fight.state = BossFight.State.WINDUP
	_feel.pick(_fight, tick)
	_fight.state = BossFight.State.RECOVER
	_feel.pick(_fight, tick + 1)


func test_repeat_share_and_entropy_follow_the_pick_sequence() -> void:
	var ids: Array[StringName] = []
	for id: StringName in _fight.spec.attacks:
		ids.append(id)
	_pick(ids[0], 10)
	_pick(ids[0], 20)
	_pick(ids[0], 30)
	_pick(ids[1], 40)
	var t: Dictionary = _feel.telemetry()
	var share: float = t["repeat_share"]
	var bits: float = t["entropy_bits"]
	var n: int = t["n_picks"]
	assert_eq(n, 4)
	assert_almost_eq(share, 2.0 / 3.0, 0.001)
	assert_almost_eq(bits, 0.811, 0.001)  # p = 3/4, 1/4


func test_one_attack_alone_has_no_entropy() -> void:
	var id: StringName = _fight.spec.attacks.keys()[0]
	_pick(id, 10)
	_pick(id, 20)
	assert_eq(_feel.entropy(), 0.0)


func test_stretches_fall_in_the_dead_time_buckets() -> void:
	for n: int in [10, 30, 59, 60, 119, 120, 500]:
		_feel.stretch(n)
	_feel.stretch(0)
	var a: Array = _feel.telemetry()["dead_hist"]
	var b: Array = _feel.telemetry(200)["dead_hist"]
	assert_eq(a, [1, 2, 2, 2])
	assert_eq(b, [1, 2, 2, 3])


func test_reaction_latency_counts_from_rivets_latest_action_to_the_next_pick() -> void:
	var id: StringName = _fight.spec.attacks.keys()[0]
	_feel.acted(95)
	_pick(id, 100)
	_pick(id, 140)  # no action since the last pick: no sample
	_feel.acted(150)
	_pick(id, 170)
	_feel.acted(180)
	_pick(id, 180 + BossFeel.REACT_WINDOW + 1)  # too late to be an answer
	var t: Dictionary = _feel.telemetry()
	var n: int = t["react_n"]
	var mean: float = t["react_mean_ticks"]
	var p50: int = t["react_p50_ticks"]
	assert_eq(n, 2)
	assert_eq(mean, 12.5)
	assert_eq(p50, 20)
