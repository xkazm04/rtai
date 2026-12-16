extends GutTest

const Evidence = preload("res://dev/field/evidence.gd")
const Case = preload("res://dev/field/minutes/case.gd")
const Pilot = preload("res://dev/field/shift/pilot.gd")


func test_only_independent_facts_count_toward_a_quorum() -> void:
	var book := Evidence.new()
	var sources: Array[StringName] = [&"porter", &"ticket"]
	book.record(&"")
	book.record(&"irrelevant")
	book.record(&"ticket")
	book.record(&"ticket")
	assert_true(book.supports(sources, 1))
	assert_false(book.supports(sources))
	assert_false(book.supports(sources, 0))
	book.record(&"porter")
	var copy: Array[StringName] = book.facts()
	copy.clear()
	assert_true(book.supports(sources))
	assert_eq(book.facts(), [&"irrelevant", &"ticket", &"porter"])


func test_hand_can_be_the_last_of_three_clues_and_preserves_a_quiet_exit() -> void:
	for choice: int in [1, 2]:
		var c := Case.new()
		c.repaired = true
		for action: String in ["bell", "stub", "apply", "board", "apply", "clerk", "2", "apply"]:
			c.click(action)
		assert_eq(c.room, "audit")
		assert_false(c.exposed())
		c.click("close")
		assert_eq(c.hit(Case.SPOTS["hand"].get_center()), "hand")
		for action: String in ["hand", "apply", "clerk", str(choice), "apply"]:
			c.click(action)
		assert_true(c.exposed())
		assert_eq(c.room, "solved")
		assert_eq(c.dossier.has(&"identified"), choice == 2)
		assert_eq(c.wrong, 1)


func test_the_same_three_logs_need_a_willing_witness() -> void:
	var c := ShiftCase01.new()
	for id: StringName in ShiftCase01.RECORDS:
		c.dossier.record(id)
	assert_false(c.leverage())
	c.signer = 2
	assert_false(c.leverage())
	c.trust[2] = true
	assert_true(c.leverage())
	c.trust[2] = false
	assert_false(c.leverage())


func test_broadcast_is_a_choice_and_never_automatic() -> void:
	for response: int in [0, 1, 2]:
		var c := ShiftCase01.new()
		var pilot := Pilot.new()
		while c.page != ShiftCase01.Page.CROSS and c.tick < 6000:
			c.advance(pilot.read(c))
		assert_eq(c.page, ShiftCase01.Page.CROSS)
		assert_eq(c.aired, -1)
		var cmd := ShiftCommand01.new()
		for i: int in 10:
			c.advance(cmd)
		cmd.row = response
		cmd.press = true
		c.advance(cmd)
		assert_eq(c.aired == 0, response == 0)
		assert_eq(c.dossier.has(&"broadcast"), response == 0)
		if response == 1:
			assert_eq(c.page, ShiftCase01.Page.CLEARED)
		if response == 2:
			assert_eq(c.page, ShiftCase01.Page.TESTIFY)


func test_crew_can_still_clear_using_only_two_logs() -> void:
	var c := ShiftCase01.new()
	var pilot := Pilot.new()
	while c.count < 2 and c.tick < 5000:
		c.advance(pilot.read(c))
	c.talk(ShiftCase01.Page.CHALLENGE)
	for i: int in 3:
		var cmd := ShiftCommand01.new()
		for tick: int in 10:
			c.advance(cmd)
		cmd.press = true
		c.advance(cmd)
	assert_true(c.quay.open)
	assert_false(c.debt)
	assert_false(c.leverage())
	assert_eq(c.aired, -1)
