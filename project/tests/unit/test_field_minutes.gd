extends GutTest

const Case = preload("res://dev/field/minutes/case.gd")
const Route = preload("res://dev/field/minutes/pilot.gd")
const Roster = preload("res://dev/field/roster.gd")


func test_roster_loads_only_declared_missions() -> void:
	assert_eq(Roster.FOLDERS.size(), 10)
	assert_true(Roster.available("08"))
	assert_false(Roster.available("../boss3d"))
	assert_false(Roster.available(""))
	assert_true(Roster.available("05"))
	for id: String in Roster.FOLDERS:
		assert_false(Roster.title(id).begins_with("FIELD__"))
		assert_false(Roster.genre(id).begins_with("FIELD__"))


func test_room_starts_unresolved_and_visit_order_is_free() -> void:
	var c := Case.new()
	c.click("locker")
	c.click("drawer")
	c.click("clerk")
	c.click("clock")
	assert_eq(c.room, "office")
	assert_true(c.bag.is_empty())
	c.click("gear")
	c.click("bell")
	c.click("clerk")
	c.click("1")
	c.click("locker")
	c.click("locker")
	assert_eq(c.bag, ["gear", "key", "wire"])
	assert_eq(c.hit(Case.SPOTS["gear"].get_center()), "")
	assert_eq(c.hit(Case.Clues.slot(0).get_center()), "gear")
	c.click("hint")
	assert_eq(c.say, "hint_stub")
	assert_eq(c.hints, 1)


func test_invalid_puzzle_moves_leave_a_recovery_path() -> void:
	var c := Case.new()
	c.click("case")
	c.click("apply")
	assert_eq(c.room, "case")
	c.click("close")
	c.click("stub")
	c.click("apply")
	c.click("case")
	for dial: String in ["0", "0", "1", "1", "1", "2", "2", "2"]:
		c.click(dial)
	c.click("apply")
	assert_has(c.bag, "tape")
	c.click("bell")
	c.click("clerk")
	c.click("1")
	c.click("locker")
	c.click("drawer")
	c.click("apply")
	assert_eq(c.room, "deck")
	for dial: String in ["0", "0", "1", "2"]:
		c.click(dial)
	c.click("apply")
	c.click("1")
	c.click("apply")
	assert_false(c.heard)
	assert_eq(c.wrong, 3)
	c.click("2")
	c.click("apply")
	assert_true(c.heard)
	assert_false(c.repaired)


func test_investigation_route_hits_the_visible_controls_and_wins() -> void:
	var c := Case.new()
	var player := Route.new()
	var tick: int = 0
	while c.room != "solved" and tick < 7200:
		tick += 1
		if player.update(c):
			var id: String = c.hit(player.cursor)
			assert_false(id.is_empty())
			c.click(id)
	assert_eq(c.room, "solved")
	assert_eq(c.moves, Route.PLAN.size())
	assert_eq(c.bag.size(), 6)
	assert_eq(c.wrong, 0)
	assert_true(tick >= 3600 and tick < 7200)


func test_clock_and_diagnosis_reject_inconsistent_answers() -> void:
	var c := Case.new()
	c.heard = true
	c.awake = true
	c.click("gear")
	c.click("clock")
	c.click("apply")
	assert_eq(c.room, "clock")
	c.click("2")
	c.click("1")
	c.click("apply")
	assert_true(c.repaired)
	c.click("clerk")
	c.click("0")
	c.click("apply")
	assert_eq(c.room, "audit")
	assert_false("seal" in c.bag)
	c.click("1")
	c.click("apply")
	assert_eq(c.room, "solved")
	assert_eq(c.wrong, 2)


func test_controller_can_cycle_evidence_and_closeups_both_ways() -> void:
	const Lens = preload("res://dev/field/minutes/focus.gd")
	var c := Case.new()
	c.click("gear")
	var p: Vector2 = Lens.next_point(c, Vector2.ZERO, -1)
	assert_eq(c.hit(p), "gear")
	c.click("case")
	p = Lens.next_point(c, Vector2.ZERO, 1)
	assert_eq(c.hit(p), "0")
	p = Lens.next_point(c, p, -1)
	assert_eq(c.hit(p), "close")
	p = Lens.next_point(c, p, -1)
	assert_eq(c.hit(p), "apply")
