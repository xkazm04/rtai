extends GutTest
## --boss-brain instant layer (BossReactions): trigger -> move, once per cooldown, waiting at most
## react_s, the move's own band and cooldown still rule, and the latency is counted.

var _fight: BossFight
var _brain: BossBrain


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	_fight.start(0)
	_brain = BossBrain.new(_fight, RngRegistry.new(5).stream(&"boss_brain_test"))
	_fight.brain = _brain


func _read(dist: float) -> BossRead:
	var r: BossRead = BossRead.new()
	r.dist = dist
	r.rel = Vector2(dist, 0.0)
	return r


func test_every_brain_boss_has_reaction_rows_naming_real_attacks() -> void:
	for id: StringName in [&"king", &"kronk", &"krump", &"servo", &"torque"]:
		var spec: BossSpec = BossSpec.shipped(id)
		var rows: BossReactions = BossReactions.new(spec.brain)
		assert_gt(rows.rows.size(), 0, "%s has reaction rows" % id)
		for r: BossReactions.Row in rows.rows:
			assert_true(spec.attacks.has(r.move), "%s: %s is a real row" % [id, r.move])


func test_a_windup_in_range_picks_the_answer_with_zero_latency() -> void:
	var read: BossRead = _read(2.5)
	read.winding = true
	_brain.reactions.step(read, _fight.now())
	var a: BossAttack = _brain.reactions.take(_fight, read)
	assert_not_null(a)
	assert_eq(a.id, &"jab")
	assert_eq(_brain.reactions.latencies, [0] as Array[int])


func test_out_of_range_never_arms() -> void:
	var read: BossRead = _read(9.0)
	read.winding = true
	_brain.reactions.step(read, _fight.now())
	assert_null(_brain.reactions.take(_fight, read))


func test_a_waiting_trigger_counts_its_latency_then_expires() -> void:
	var read: BossRead = _read(2.5)
	read.winding = true
	_brain.reactions.step(read, _fight.now())
	_fight.ready_at[&"jab"] = _fight.now() + 1000  # the answer is on cooldown: it waits
	assert_null(_brain.reactions.take(_fight, read))
	_brain.reactions.step(read, _fight.now() + 1000)
	assert_eq(_brain.reactions.missed, 1)


func test_cooldown_stops_a_farmed_trigger() -> void:
	var read: BossRead = _read(2.5)
	read.winding = true
	_brain.reactions.step(read, _fight.now())
	assert_not_null(_brain.reactions.take(_fight, read))
	_brain.reactions.step(read, _fight.now() + 1)
	assert_null(_brain.reactions.take(_fight, read), "same cooldown window: no second answer")


func test_the_picker_prefers_a_reaction_and_names_it() -> void:
	var read: BossRead = _read(2.5)
	read.winding = true
	_brain.reactions.step(read, _fight.now())
	var a: BossAttack = BossPicker.pick(
		_fight, read, _brain.habits, RngRegistry.new(1).stream(&"p")
	)
	assert_eq(a.id, &"jab")
	assert_eq(_brain.why, BossPicker.REACTION)


func test_no_rows_is_inert() -> void:
	var none: BossReactions = BossReactions.new({})
	var read: BossRead = _read(2.5)
	read.winding = true
	none.step(read, 1)
	assert_null(none.take(_fight, read))
	var n: int = none.telemetry()["instant_n"]
	assert_eq(n, 0)


func test_a_held_habit_is_a_trigger() -> void:
	var read: BossRead = _read(1.2)  # inside Torque's hug answer (range_m 1.3: a skin hug, n37)
	for i: int in 600:
		_brain.habits.step(read)
	assert_eq(_brain.habits.top(), BossHabits.HUG)
	_brain.reactions.step(read, _fight.now(), _brain.habits)
	var a: BossAttack = _brain.reactions.take(_fight, read)
	assert_not_null(a)
	assert_eq(a.id, &"spin_kick")
	var cold: BossReactions = BossReactions.new(_fight.spec.brain)
	cold.step(read, _fight.now(), BossHabits.new())
	assert_null(cold.take(_fight, read), "no habit level, no answer")
