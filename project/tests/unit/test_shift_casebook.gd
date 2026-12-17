extends GutTest

var hud: ShiftHUD01


func before_each() -> void:
	hud = ShiftHUD01.new()
	autofree(hud)
	hud.state = ShiftCase01.new()
	hud.state.leave()


func tap(point: Vector2) -> ShiftCommand01:
	var cmd := ShiftCommand01.new()
	var captured := hud.book.inspect(hud, cmd, point, true, true)
	assert_true(captured)
	hud.state.advance(cmd)
	return cmd


func test_journal_never_spoils_the_tape_or_invents_a_witness() -> void:
	var c := hud.state
	for i: int in 3:
		assert_eq(hud.book.clue(hud, i), tr(hud.book.HINT[i]))
		c.evidence[i + 1] = true
		c.count += 1
		c.dossier.record(c.RECORDS[i])
		assert_eq(hud.book.clue(hud, i), Loc.t(hud.scriptbook.NOTES[i]))
	assert_eq(hud.book.clue(hud, 4), tr(&"SHIFT__CASE_CLOCK"))
	c.trust[2] = true
	assert_eq(hud.book.face(c, 3), 2)
	c.signer = 2
	assert_eq(hud.book.clue(hud, 3), tr(&"SHIFT__CASE_TOW"))
	assert_eq(hud.book.clue(hud, 4), tr(&"SHIFT__CASE_AIR"))


func test_browsing_stops_feet_without_dropping_the_existing_route() -> void:
	var q := hud.state.quay
	q.go_to(2)
	var now := q.at
	var next := q.steps.duplicate()
	assert_true(tap(hud.book.TAB.get_center()).study)
	assert_true(tap(Vector2(359, 113)).study)
	assert_true(tap(Vector2(60, 300)).study)
	assert_false(hud.book.active)
	assert_eq(q.at, now)
	assert_eq(q.steps, next)
	assert_eq(q.target, 2)
	hud.state.advance(ShiftCommand01.new())
	assert_ne(q.at, now)


func test_all_five_painted_rows_route_and_do_not_click_through() -> void:
	for i: int in 5:
		hud.state.quay.at = Vector2(0, 0)
		assert_true(tap(hud.book.TAB.get_center()).study)
		var choice := tap(hud.book.slot(i).get_center())
		assert_eq(choice.site, hud.book.STOPS[i])
		assert_false(choice.study)
		assert_false(choice.press)
		assert_false(hud.book.active)
		assert_false(choice.destination.is_finite())


func test_menu_navigation_wraps_and_steering_waits_for_release() -> void:
	assert_true(tap(hud.book.TAB.get_center()).study)
	var cmd := ShiftCommand01.new()
	cmd.motion = Vector2.UP
	cmd.step = -1
	cmd.press = true
	assert_true(hud.book.inspect(hud, cmd, Vector2.INF, false, false))
	assert_eq(cmd.site, 0)
	assert_eq(cmd.motion, Vector2.ZERO)
	for move: Vector2 in [Vector2.UP, Vector2.ZERO, Vector2.RIGHT]:
		cmd = ShiftCommand01.new()
		cmd.motion = move
		assert_false(hud.book.inspect(hud, cmd, Vector2.INF, false, false))
		assert_eq(cmd.motion, Vector2.RIGHT if move == Vector2.RIGHT else Vector2.ZERO)


func test_open_gate_retires_casebook() -> void:
	hud.state.quay.unlock(true)
	var cmd := ShiftCommand01.new()
	assert_false(hud.book.inspect(hud, cmd, hud.book.TAB.get_center(), true, true))
	assert_false(hud.book.active)
