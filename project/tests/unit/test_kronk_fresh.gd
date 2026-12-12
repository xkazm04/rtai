extends GutTest
## What Kronk answers (KronkPress `fresh`, n38): a swing, a reload or a sprint seen while he is
## mid-blow is let go with no miss and no cooldown, so he answers what Rivet is doing the moment
## he is free; the reactions count what they miss by trigger (BossReactions telemetry).

var _p: KronkPressTuning = KronkPressTuning.shipped()
var _fight: BossFight
var _moves: KronkMoves
var _tick: int = 0


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	_fight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, reg)
	_fight.start()
	_fight.brain = BossBrain.new(_fight, reg.stream(&"fresh_test"))
	_moves = _fight.moves as KronkMoves
	_tick = 0


func _step(at: Vector2) -> void:
	_tick += 1
	_fight.brain.feed(_fight, at)
	@warning_ignore("return_value_discarded")
	_fight.step(_tick, at, 0.6)


func _begin(id: StringName, at: Vector2) -> BossAttack:
	var a: BossAttack = _fight.spec.attacks[id]
	_fight.brain.feed(_fight, at)
	_fight.begin(a, at)
	return a


func test_a_swing_seen_mid_blow_is_let_go_so_he_answers_what_he_sees_once_free() -> void:
	var r: BossReactions = _fight.brain.reactions
	var row: BossReactions.Row = null
	for each: BossReactions.Row in r.rows:
		row = each if each.on == &"windup" else row
	assert_not_null(row, "bosses.json kronk: a swing winding up -> the jab")
	assert_true(&"windup" in _p.fresh)
	assert_not_null(_begin(&"magnet_slam", Vector2(5.0, 0.0)))
	while _fight.state != BossFight.State.RECOVER:
		_step(Vector2(5.0, 0.0))
	row.seen = _tick
	_step(Vector2(5.0, 0.0))
	assert_eq(row.seen, -1, "let go while he is busy")
	assert_eq(row.ready, 0, "no cooldown started")
	assert_eq(r.missed, 0, "not a miss")
	assert_eq(_moves.press.unseen, 1)


func test_a_missed_trigger_is_counted_by_its_name() -> void:
	assert_true(&"sprint" in _p.fresh, "a sprint seen mid-blow is let go too")
	var r: BossReactions = BossReactions.new(
		{"reactions": [{"on": "reload", "move": "crane_sweep", "react_s": 0.1}]}
	)
	var read: BossRead = BossRead.new()
	read.reloading = true
	r.step(read, 0)
	read.reloading = false
	for t: int in range(1, 10):
		r.step(read, t)
	assert_eq(r.missed, 1)
	var by: Dictionary = r.telemetry()["instant_missed_by"]
	var n: int = by.get(&"reload", 0)
	assert_eq(n, 1)
