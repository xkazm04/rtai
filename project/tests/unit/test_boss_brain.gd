extends GutTest
## --boss-brain (features/bosses/brain): Rivet's habits rise and decay, the picker weighs rows by
## them, chains and openings skip the gap, a led tell locks ahead of him, and with the flag off
## there is no brain at all.

var _fight: BossFight
var _brain: BossBrain
var _table: BossBrainTable = BossBrainTable.shipped()


func before_each() -> void:
	_enter(&"king", 2)


func _enter(boss: StringName, phase: int) -> void:
	var spec: BossSpec = BossSpec.shipped(boss)
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	_fight.start(phase)
	_brain = BossBrain.new(_fight, RngRegistry.new(5).stream(&"boss_brain_test"))
	_fight.brain = _brain


func _far() -> BossRead:
	var r: BossRead = BossRead.new()
	r.dist = _table.when["kite_min_m"] + 1.0
	r.rel = Vector2(r.dist, 0.0)
	return r


func _teach(read: BossRead, ticks: int) -> void:
	for i: int in ticks:
		_brain.habits.step(read)


func _only(attacks: Array[StringName]) -> void:
	_fight.spec.phases[_fight.phase].attacks = attacks


func test_flag_off_means_no_brain() -> void:
	assert_false(LaunchArgs.on(BossBrain.FLAG), "an experiment, default off")
	assert_null(BossBrain.enrol(_fight, RngRegistry.new(1).stream(&"x")))


func test_flag_off_the_first_tell_comes_at_the_phase_gap() -> void:
	_fight.brain = null
	var gap: int = _fight.spec.phases[_fight.phase].gap
	for i: int in gap - 1:
		@warning_ignore("return_value_discarded")
		_fight.step(i, Vector2(3, 0), 0.5)
	assert_eq(_fight.state, BossFight.State.IDLE)
	@warning_ignore("return_value_discarded")
	_fight.step(gap, Vector2(3, 0), 0.5)
	assert_eq(_fight.state, BossFight.State.WINDUP)


func test_a_habit_rises_then_halves_every_half_life() -> void:
	var h: BossHabits = _brain.habits
	assert_eq(h.top(), &"", "nothing learnt yet")
	_teach(_far(), roundi(1.0 / _table.rise[BossHabits.KITE]) + 1)
	assert_almost_eq(h.level(BossHabits.KITE), 1.0, 0.001)
	assert_eq(h.top(), BossHabits.KITE)
	var near: BossRead = BossRead.new()
	near.dist = _table.when["kite_min_m"] - 1.0
	var half: int = roundi(log(0.5) / log(_table.keep[BossHabits.KITE]))
	_teach(near, half)
	assert_almost_eq(h.level(BossHabits.KITE), 0.5, 0.02)
	_teach(near, half * 6)
	assert_eq(h.top(), &"", "below the floor it no longer counts")


func test_each_habit_reads_its_own_condition() -> void:
	var h: BossHabits = _brain.habits
	var r: BossRead = BossRead.new()
	r.dist = _table.when["orbit_min_m"] + 1.0
	r.orbit_dps = -_table.when["orbit_min_dps"] - 1.0
	assert_true(h.holds(BossHabits.ORBIT, r), "circling either way")
	r.guarding = true
	r.los_blocked = true
	assert_true(h.holds(BossHabits.TURTLE, r) and h.holds(BossHabits.HIDE, r))
	r.dist = _table.when["hug_max_m"]
	assert_true(h.holds(BossHabits.HUG, r))
	h.body_r = 2.0  # measured to the boss's skin, not his centre
	r.dist = _table.when["hug_max_m"] + 1.9
	assert_true(h.holds(BossHabits.HUG, r), "inside the skin range of a big body")
	r.dist = _table.when["hug_max_m"] + 2.1
	assert_false(h.holds(BossHabits.HUG, r), "outside it")
	h.body_r = 0.0
	r.dist = _table.when["hug_max_m"]
	r.closing = _table.when["rush_min_mps"]
	assert_true(h.holds(BossHabits.RUSH, r))
	r.rolled = true
	h.step(r)
	assert_almost_eq(h.level(BossHabits.ROLL_SPAM), _table.when["roll_bump"], 0.001)


func test_the_picker_weighs_a_row_by_the_habits_it_answers() -> void:
	var charge: BossAttack = _fight.spec.attacks[&"charge"]
	var k: float = charge.answers[BossHabits.KITE]
	assert_gt(k, 0.0, "King's charge answers a kiter")
	assert_almost_eq(BossPicker.weight(charge, _brain.habits), charge.weight, 0.001)
	assert_eq(BossPicker.credit(charge, _brain.habits), BossPicker.NONE)
	_teach(_far(), roundi(1.0 / _table.rise[BossHabits.KITE]) + 1)
	assert_almost_eq(BossPicker.weight(charge, _brain.habits), charge.weight * (1.0 + k), 0.01)
	assert_eq(BossPicker.credit(charge, _brain.habits), BossHabits.KITE)


func test_the_gap_is_the_boss_rows_own() -> void:
	var gap: int = BossAttack.ticks(BossAttack.opt(_fight.spec.brain, "gap_s", -1.0))
	assert_eq(BossPicker.gap(_fight), gap)
	_only([&"coin_fan"])
	for i: int in gap - 1:
		@warning_ignore("return_value_discarded")
		_fight.step(i, Vector2(3, 0), 0.5)
	assert_eq(_fight.state, BossFight.State.IDLE)
	@warning_ignore("return_value_discarded")
	_fight.step(gap, Vector2(3, 0), 0.5)
	assert_eq(_fight.state, BossFight.State.WINDUP)
	var none: int = _brain.picks.get(BossPicker.NONE, 0)
	assert_eq(none, 1)


func test_a_chain_fires_inside_its_window_and_skips_the_gap() -> void:
	var slam: BossAttack = _fight.spec.attacks[&"press_slam"]
	var within: int = slam.follows[&"charge"]
	assert_lt(within, BossPicker.gap(_fight), "the chain is faster than the gap")
	_fight.attack_recovered.emit(&"press_slam")
	assert_eq(_brain.chain_from, &"press_slam")
	var at: Vector2 = Vector2(_fight.spec.attacks[&"charge"].min_m + 2.0, 0.0)
	@warning_ignore("return_value_discarded")
	_fight.step(1, at, 0.5)
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_eq(_fight.attack.id, &"charge")
	assert_eq(_brain.chains, 1)
	assert_eq(_brain.chain_from, &"", "spent")


func test_a_chain_is_over_after_its_window() -> void:
	_brain.chain_from = &"press_slam"
	_fight.t = _fight.spec.attacks[&"press_slam"].follows[&"charge"] + 1
	_brain.seen.dist = _fight.spec.attacks[&"charge"].min_m + 2.0
	var rng: RandomNumberGenerator = RngRegistry.new(2).stream(&"x")
	assert_null(BossPicker.pick(_fight, _brain.seen, _brain.habits, rng))


func test_an_opening_waives_the_gap_for_a_row_that_punishes_it() -> void:
	var slam: BossAttack = _fight.spec.attacks[&"press_slam"]
	assert_has(slam.punishes, &"whiff")
	var rng: RandomNumberGenerator = RngRegistry.new(2).stream(&"x")
	_brain.seen.dist = 2.0
	_fight.t = 1
	assert_null(BossPicker.pick(_fight, _brain.seen, _brain.habits, rng), "the gap holds")
	_brain.open(&"whiff")
	assert_eq(BossPicker.pick(_fight, _brain.seen, _brain.habits, rng), slam)
	assert_eq(_brain.why, BossPicker.OPENING)
	for i: int in _table.opening + 1:
		_brain.settle()
	assert_eq(_brain.seen.opening, &"", "an opening runs out")


func test_a_led_tell_locks_ahead_of_rivet_and_stays_there() -> void:
	_only([&"charge"])
	var charge: BossAttack = _fight.spec.attacks[&"charge"]
	assert_gt(charge.lead, 0)
	var at: Vector2 = Vector2(charge.min_m + 4.0, 0.0)
	var step: Vector2 = Vector2(0.0, 6.0 * SimClock.TICK_DT)
	var tick: int = 0
	while _fight.state == BossFight.State.IDLE and tick < 600:
		at += step
		tick += 1
		@warning_ignore("return_value_discarded")
		_fight.step(tick, at, 0.5)
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_true(_fight.locked, "locked from the first tick of the tell")
	var ahead: Vector2 = at + step * float(charge.lead)
	var aim: Vector2 = _fight.aim
	assert_almost_eq(aim.angle_to(ahead - _fight.body.pos), 0.0, 0.01)
	for i: int in charge.windup - 1:
		at += step
		@warning_ignore("return_value_discarded")
		_fight.step(tick + 1 + i, at, 0.5)
	assert_eq(_fight.aim, aim, "the lane does not follow him: a step out dodges it")
