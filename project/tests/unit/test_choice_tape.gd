extends GutTest
## ChoiceTape: decisions as recorded inputs.

var _taken: Array[String] = []


func before_each() -> void:
	_taken.clear()


func _note(value: int) -> bool:
	_taken.append("route %d" % value)
	return value < 3


func _tape() -> ChoiceTape:
	var tape: ChoiceTape = ChoiceTape.new()
	tape.register(&"route", _note)
	return tape


func test_a_decision_is_stamped_with_its_tick_and_side() -> void:
	var tape: ChoiceTape = _tape()
	assert_true(tape.take(&"route", 1), "before the first tick")
	tape.begin_step(0)
	assert_true(tape.take(&"route", 2), "inside tick 0")
	tape.end_step()
	assert_true(tape.take(&"route", 0), "between tick 0 and tick 1")
	assert_eq(
		tape.entries(), [[0, 0, "route", 1], [0, 1, "route", 2], [1, 0, "route", 0]] as Array[Array]
	)


func test_a_refused_or_unknown_decision_is_not_recorded() -> void:
	var tape: ChoiceTape = _tape()
	assert_false(tape.take(&"route", 5))
	assert_false(tape.take(&"nothing", 0))
	assert_true(tape.entries().is_empty())


func test_playback_lands_each_decision_where_it_was_taken() -> void:
	var tape: ChoiceTape = _tape()
	tape.play([[1.0, 0.0, "route", 2.0], [1.0, 1.0, "route", 1.0]])
	tape.begin_step(0)
	assert_true(_taken.is_empty())
	tape.end_step()
	assert_false(tape.take(&"route", 0), "a live caller is refused while a tape plays")
	tape.begin_step(1)
	assert_eq(_taken, ["route 2"] as Array[String])
	tape.settle(&"route", func() -> bool: return false)
	assert_eq(_taken, ["route 2", "route 1"] as Array[String])
	assert_eq(tape.refused, "")


func test_loose_playback_answers_offers_in_order_then_with_the_first() -> void:
	var tape: ChoiceTape = _tape()
	tape.loose = true
	tape.play([[900, 1, "route", 2], [950, 1, "route", 7]])
	tape.begin_step(3)
	tape.settle(&"route", func() -> bool: return _taken.size() < 3)
	assert_eq(_taken, ["route 2", "route 7", "route 0"] as Array[String])


func test_a_refused_playback_names_the_first_decision() -> void:
	var tape: ChoiceTape = _tape()
	tape.play([[0, 0, "route", 9]])
	tape.begin_step(0)
	assert_eq(tape.refused, "tick 0: route 9 refused (recorded at tick 0)")
