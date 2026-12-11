extends GutTest
## What Torque learns about Rivet (TorqueRead, TorqueDuel.opens, torque.json `read`): each answer
## is a level that fades; a phrase opens with the row that answers the strongest read, else with
## the row that has been getting through; the delayed hook is a quick blow told longer than the jab.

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


func _blows(r: TorqueRead, answer: StringName, n: int) -> void:
	for i: int in n:
		r.blow(&"jab", answer, false)


func test_a_habit_is_half_the_window_once_four_blows_are_in_it() -> void:
	var r: TorqueRead = TorqueRead.new(_t)
	_blows(r, TorqueRead.PARRY, 3)
	assert_eq(r.share(TorqueRead.PARRY), 0.0, "three blows: too few to read")
	assert_eq(r.top(), &"")
	_blows(r, TorqueRead.PARRY, 1)
	assert_eq(r.share(TorqueRead.PARRY), 1.0)
	assert_eq(r.top(), TorqueRead.PARRY)
	_blows(r, TorqueRead.BLOCK, 3)
	_blows(r, &"", 2)
	assert_eq(r.recent.size(), 8, "the window holds the last eight")
	assert_eq(r.share(TorqueRead.PARRY), 0.375, "three parries left in it")
	assert_eq(r.top(), &"", "a Rivet who mixes his answers shows no habit")


func test_the_opener_answers_the_habit_then_rests_a_phrase() -> void:
	var r: TorqueRead = TorqueRead.new(_t)
	var all: Array[StringName] = [&"jab", &"cross", &"hook", &"feint", &"rivet_punch", &"spin_kick"]
	assert_eq(r.opener(all), &"", "nothing read: the picker picks")
	_blows(r, TorqueRead.PARRY, 4)
	assert_eq(r.opener(all), &"feint", "a parrier meets air")
	assert_eq(r.why, TorqueRead.PARRY)
	assert_eq(r.opener(all), &"", "the next phrase is the picker's")
	assert_eq(
		r.opener([&"jab", &"cross", &"hook"]), &"hook", "the feint not ready: the delayed beat"
	)
	assert_eq(r.opener(all), &"")
	assert_eq(r.opener([&"jab", &"cross"]), &"cross", "else the blow no parry turns")
	assert_eq(r.opener(all), &"")
	_blows(r, TorqueRead.BLOCK, 8)
	assert_eq(r.opener(all), &"rivet_punch", "a blocker meets the guard breaker")
	assert_eq(r.opener(all), &"")
	_blows(r, TorqueRead.ROLL, 8)
	assert_eq(r.opener(all), &"spin_kick", "a roller meets the whirl")
	assert_eq(r.opened, {TorqueRead.PARRY: 3, TorqueRead.BLOCK: 1, TorqueRead.ROLL: 1})


func test_with_no_habit_the_row_that_gets_through_comes_back() -> void:
	var r: TorqueRead = TorqueRead.new(_t)
	for i: int in 3:
		r.blow(&"cross", &"", true)
		r.blow(&"jab", &"", false)
	assert_eq(r.record(&"cross"), 0.8, "(3 + 1) / (3 + 2)")
	assert_eq(r.record(&"jab"), 0.2)
	assert_eq(r.record(&"lunge"), 0.5, "untried")
	assert_eq(r.opener([&"jab", &"cross", &"lunge"]), &"cross")
	assert_eq(r.why, TorqueRead.PROVEN)
	assert_eq(r.opener([&"jab", &"lunge"]), &"", "the row he keeps beating never opens")


func test_he_opens_the_phrase_himself_once_and_the_picker_stands_down() -> void:
	_fight.start(1)  # running hot: the feint and the hook are in the kit
	for i: int in 4:
		_moves.mind.blow(&"jab", TorqueRead.PARRY, false)
	_brain.feed(_fight, Vector2(2.0, 0.0))
	_fight._tick = 200
	_fight.t = 100
	_moves.brain_step(_fight, _brain)
	assert_eq(_fight.state, BossFight.State.WINDUP)
	assert_eq(_fight.attack.id, &"feint")
	assert_true(_moves.holds_pick(_fight, _brain), "no second pick on this tick")
	assert_eq(_brain.why, TorqueDuel.READ)
	assert_eq(_moves.opened_at, _moves.phrase.phrases)
	_fight.state = BossFight.State.IDLE
	_fight._tick = 400
	assert_false(TorqueDuel.opens(_moves, _fight, _brain), "one opener a phrase")


func test_the_hook_is_a_quick_blow_told_longer_than_the_jab() -> void:
	var spec: BossSpec = _fight.spec
	var hook: BossAttack = spec.attacks[&"hook"]
	var jab: BossAttack = spec.attacks[&"jab"]
	assert_eq(hook.windup, BossAttack.ticks(0.6))
	assert_gt(hook.windup, jab.windup, "the delayed beat")
	assert_true(hook.parryable and hook.blockable)
	assert_false(jab.follows.has(&"hook"), "it opens a phrase, it is never a string's second beat")
	assert_false(&"hook" in spec.phases[0].attacks, "not in the cold grammar")
	assert_true(&"hook" in spec.phases[1].attacks and &"hook" in spec.phases[2].attacks)
