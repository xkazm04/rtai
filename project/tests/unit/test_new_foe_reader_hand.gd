extends GutTest
## n39 foes round 4: the late reader asks the shared BotHand (bot_hands.json) when he notices a
## tell, how late he answers it and whether his press comes out.


func _reader(profile: StringName, answer: String = "reader") -> FoeReaderPilot:
	var reader: FoeReaderPilot = FoeReaderPilot.over(GauntletPilot.new(), answer)
	reader.configure(profile, &"greedy", 3)
	return reader


func test_his_hand_is_the_row_of_his_bot_profile() -> void:
	assert_eq(_reader(&"expert").hand.id, &"expert")
	assert_eq(_reader(&"average").hand.id, &"average")
	assert_eq(_reader(&"no_such_profile").hand.id, &"average", "an unknown profile: the average")


func test_a_perfect_hand_answers_on_the_tick_it_sees_and_once() -> void:
	var reader: FoeReaderPilot = _reader(&"perfect")
	assert_true(reader._reacts("7:0:1", 100))
	assert_false(reader._reacts("7:0:1", 101), "a cue is answered once")
	assert_eq(reader.stats["seen"], 1)
	assert_eq(reader.stats["answered"], 1)
	assert_eq(reader.stats["missed"], 0)


func test_an_average_hand_answers_late_or_not_at_all() -> void:
	var reader: FoeReaderPilot = _reader(&"average")
	var row: BotHand = reader.hand
	var answered: int = 0
	for i: int in 200:
		var key: String = "%d:0:1" % i
		var at: int = -1
		for t: int in 60:
			if reader._reacts(key, 1000 + t):
				at = t
		if at >= 0:
			answered += 1
			assert_between(at, row.reaction_ticks, row.reaction_ticks + row.reaction_spread_ticks)
	assert_between(answered, 110, 170, "about read_chance (0.7) of 200 noticed")
	assert_eq(reader.stats["seen"], 200)
	assert_eq(reader.stats["missed"], 200 - answered, "missed = seen and never answered")


func test_a_decided_press_can_fumble() -> void:
	var reader: FoeReaderPilot = _reader(&"novice")
	var fumbles: int = 0
	for i: int in 200:
		fumbles += int(not reader._press())
	assert_eq(reader.stats["fumbled"], fumbles)
	assert_between(fumbles, 20, 65, "about miss_chance (0.2) of 200")
	var sure: FoeReaderPilot = _reader(&"perfect")
	for i: int in 50:
		assert_true(sure._press())


func test_backoff_reader_raises_no_guard_for_a_close_blow() -> void:
	assert_true(_reader(&"average").close_guard)
	assert_false(_reader(&"average", "reader-backoff").close_guard)
