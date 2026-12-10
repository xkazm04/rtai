extends GutTest
## Torque's rhythm (TorquePhrase, TorqueFootwork, torque.json `phrase`): phrases of chained blows,
## then a breath in which no blow starts and he prowls; what ends a phrase and what cuts a breath.

var _t: TorqueTuning = TorqueTuning.shipped()
var _fight: BossFight
var _brain: BossBrain
var _moves: TorqueMoves


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	_moves = _fight.moves as TorqueMoves
	_moves.bind(_fight, RngRegistry.new(5))
	_brain = BossBrain.new(_fight, RngRegistry.new(5).stream(&"t"))
	_fight.brain = _brain
	_fight.start()


func _phrase() -> TorquePhrase:
	return TorquePhrase.new(_t, RngRegistry.new(7).stream(&"p"))


func test_the_table_reads_the_phrase() -> void:
	assert_eq(_t.blows_of(0), Vector2i(2, 2))
	assert_eq(_t.blows_of(2), Vector2i(3, 3))
	assert_eq(_t.blows_of(9), Vector2i(3, 3), "past the last phase: the last row")
	assert_eq(_t.breath_of(0), Vector2(1.2, 1.7))
	assert_true(&"rivet_punch" in _t.enders)


func test_a_phrase_is_its_blows_then_a_breath() -> void:
	var p: TorquePhrase = _phrase()
	assert_eq(p.plan, 2, "the opening phrase")
	p.blow_done(0, false, false, false)
	assert_false(p.holds(), "one blow of two: he presses on")
	p.blow_done(0, false, false, false)
	assert_true(p.holds(), "the second ends the phrase")
	assert_between(p.left, BossAttack.ticks(1.2), BossAttack.ticks(1.7))
	assert_between(p.plan, 2, 3, "the cold phase's next phrase")
	var ticks: int = p.left
	for i: int in ticks - 1:
		p.step(true, false)
	assert_true(p.holds())
	p.step(true, false)
	assert_false(p.holds(), "the breath runs out")
	assert_eq(p.blows, 0)
	assert_eq(p.breaths_cut, 0)


func test_a_heavy_blow_ends_the_phrase_and_a_parry_buys_the_longer_breath() -> void:
	var p: TorquePhrase = _phrase()
	p.blow_done(0, false, true, false)
	assert_true(p.holds(), "a heavy blow ends it")
	p.press()
	p.blow_done(2, false, false, true)
	assert_false(p.holds(), "a parry does not stop the string")
	p.blow_done(2, false, true, false)
	assert_true(p.holds())
	assert_gte(p.left, BossAttack.ticks(_t.parry_breath_s), "a turned phrase: the longer breath")
	assert_true(p.rebuffed, "and he holds his ground through it")
	p.press()
	assert_false(p.turned)
	assert_false(p.rebuffed)


func test_overheated_he_breathes_less_and_throws_one_more() -> void:
	var p: TorquePhrase = _phrase()
	p.blow_done(0, true, true, false)
	assert_lte(p.left, BossAttack.ticks(1.7 * _t.hot_breath_k))
	assert_between(p.plan, 3, 4)


func test_an_opening_or_a_rivet_who_is_not_duelling_cuts_the_breath() -> void:
	var p: TorquePhrase = _phrase()
	p.blow_done(0, false, true, false)
	p.step(true, true)
	assert_false(p.holds(), "the bait is taken")
	assert_eq(p.breaths_cut, 1)
	p.blow_done(0, false, true, false)
	p.step(false, false)
	assert_false(p.holds(), "no breath for a kiter")


func test_the_prowl_backs_off_to_its_distance_and_circles() -> void:
	var feet: TorqueFootwork = TorqueFootwork.new(_t)
	var near: Vector2 = feet.prowl_move(
		Vector2.RIGHT, _t.breath_keep_m - 2.0, 1.0, _t.breath_keep_m
	)
	assert_lt(near.x, 0.0, "too close: he backs off")
	assert_lt(near.y, 0.0, "and circles (Vector2.orthogonal of RIGHT is UP)")
	assert_almost_eq(near.length(), 1.0, 0.0001)
	var at: Vector2 = feet.prowl_move(Vector2.RIGHT, _t.breath_keep_m, -1.0, _t.breath_keep_m)
	assert_eq(at.x, 0.0, "at his distance: only the circle")
	assert_gt(at.y, 0.0)


func test_the_step_in_covers_the_gap_and_no_more() -> void:
	var feet: TorqueFootwork = TorqueFootwork.new(_t)
	assert_eq(feet.begin_step(2.0, 1.7, 7.0), 0, "inside step_min_m of his distance: no step")
	assert_eq(feet.begin_step(9.0, 1.7, 7.0), 0, "the dash's distance")
	assert_eq(feet.begin_step(3.8, 1.7, 7.0), BossAttack.ticks(2.1 / _t.step_mps))
	assert_true(feet.stepping())


func test_no_blow_starts_in_a_breath_and_he_keeps_his_distance() -> void:
	_brain.feed(_fight, Vector2(2.0, 0.0))
	@warning_ignore("return_value_discarded")
	_fight.step(1, Vector2(2.0, 0.0), 0.6)
	_moves.phrase.blow_done(0, false, true, false)
	assert_true(_moves.holds_pick(_fight, _brain))
	var from: Vector2 = _fight.body.pos
	for i: int in 20:
		@warning_ignore("return_value_discarded")
		_fight.step(2 + i, Vector2(2.0, 0.0), 0.6)
	assert_eq(_fight.state, BossFight.State.IDLE, "twenty ticks of breath: no tell")
	assert_gt(_fight.body.pos.distance_to(Vector2(2.0, 0.0)), 2.0 + 0.5, "he backed off")
	assert_ne(_fight.body.pos.y, from.y, "circling")


func test_with_the_brain_off_there_is_no_phrase() -> void:
	_fight.brain = null
	for i: int in 30:
		@warning_ignore("return_value_discarded")
		_fight.step(1 + i, Vector2(2.0, 0.0), 0.6)
	assert_null(_moves.phrase)
	assert_false(_moves.holds_pick(_fight, _brain))


func test_a_walk_that_cover_stops_goes_round_it() -> void:
	var feet: TorqueFootwork = TorqueFootwork.new(_t)
	_brain.feed(_fight, Vector2(20.0, 0.0))
	var at: Vector2 = _fight.body.pos
	var calls: int = 0
	while feet.detours == 0 and calls < 100:
		feet.unstick(_fight, _brain, at, 1.7)
		calls += 1
	assert_eq(calls, TorqueFootwork.STUCK_TICKS + 1, "half a second against the car")
	feet.unstick(_fight, _brain, at, 1.7)
	var moved: Vector2 = _fight.body.pos - at
	assert_almost_eq(moved.length(), _t.detour_mps * SimClock.TICK_DT, 0.0001)
	assert_gt(absf(moved.y), absf(moved.x), "sideways round it, a little toward Rivet")
	_brain.feed(_fight, Vector2(_fight.body.pos.x + 2.0, _fight.body.pos.y))
	at = _fight.body.pos
	feet.unstick(_fight, _brain, at, 1.7)
	assert_eq(_fight.body.pos, at, "Rivet in reach: no detour")


func test_in_a_breath_he_takes_two_blows_then_answers() -> void:
	var p: TorquePhrase = _phrase()
	p.struck()
	assert_eq(p.taken, 0, "pressing: a hit on him is not counted")
	p.blow_done(0, false, true, false)
	p.struck()
	assert_true(p.holds(), "one blow: he takes it")
	p.struck()
	assert_false(p.holds(), "the second: he is back on Rivet")
	assert_eq(p.breaths_cut, 1)
	p.blow_done(0, false, true, true)
	for i: int in 5:
		p.struck()
	assert_true(p.holds(), "rebuffed he takes them all")


func test_from_the_second_phase_a_strings_next_beat_is_sometimes_delayed() -> void:
	assert_eq(_t.hold_p_of(0), 0.0, "the cold grammar is on the beat")
	assert_eq(_t.hold_p_of(1), 0.25)
	assert_eq(_t.hold_s, Vector2(0.3, 0.45))
	var cold: TorquePhrase = _phrase()
	cold.blow_done(0, false, false, false)
	assert_eq(cold.hold, 0)
	var held: int = 0
	for i: int in 40:  # a fever phrase is three blows: after its first, the beat may hang
		var p: TorquePhrase = TorquePhrase.new(_t, RngRegistry.new(100 + i).stream(&"p"))
		p.plan = 3
		p.blow_done(2, false, false, false)
		if p.hold > 0:
			held += 1
			assert_true(p.holds(), "no blow starts while he hangs")
			assert_false(p.breathing(), "and it is not a breath: he stays where he is")
			assert_between(p.hold, BossAttack.ticks(0.3), BossAttack.ticks(0.45))
			for t: int in p.hold:
				p.step(true, false)
			assert_false(p.holds(), "then the beat comes")
	assert_between(held, 6, 22, "about 35 %% of 40 strings (got %d)" % held)
