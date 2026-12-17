extends GutTest

const Roster = preload("res://dev/field/roster.gd")
const Screens = preload("res://dev/field/screens.gd")


func _installed() -> Array[String]:
	var result: Array[String] = []
	for id: String in Roster.FOLDERS:
		if Roster.available(id):
			result.append(id)
	return result


func test_next_job_wraps_and_skips_cleared_or_absent_missions() -> void:
	var jobs: Array[String] = _installed()
	assert_gte(jobs.size(), 3)
	assert_true(Roster.available("08"))
	assert_true(jobs.has("08"))
	assert_false(Roster.available("11"))
	var session := Roster.new()
	assert_eq(session.complete("11"), "")
	assert_true(session.cleared.is_empty())
	assert_eq(session.complete(jobs[-1]), jobs[0])
	assert_eq(session.complete(jobs[0]), jobs[1])
	assert_eq(session.complete(jobs[-1]), jobs[1])
	assert_eq(session.cleared.size(), 2)
	for id: String in jobs:
		assert_ne(session.complete(id), id)
	assert_eq(session.complete(jobs[0]), "")
	assert_eq(session.cleared.size(), jobs.size())
	assert_true(Roster.new().cleared.is_empty())


func test_manual_clear_offers_the_next_job_and_marks_the_completed_card() -> void:
	var ui := Screens.new()
	add_child_autofree(ui)
	var jobs: Array[String] = _installed()
	ui.pause(jobs[0], &"win")
	await get_tree().process_frame
	assert_true(ui._focus.text.contains(Roster.title(jobs[1])))
	assert_true(ui._focus.has_focus())
	watch_signals(ui)
	ui._focus.pressed.emit()
	assert_signal_emitted_with_parameters(ui, "select", [jobs[1]])
	ui.roster(jobs[0])
	await get_tree().process_frame
	assert_true(ui._focus.text.begins_with(jobs[0]))
	assert_true(ui._focus.has_focus())
	assert_eq(ui._focus.find_children("*", "PanelContainer", true, false).size(), 1)


func test_pausing_losing_and_movie_takes_do_not_mark_a_job_as_cleared() -> void:
	var ui := Screens.new()
	add_child_autofree(ui)
	for status: StringName in [&"", &"loss", &"win"]:
		ui.pause("05", status, status != &"win")
		await get_tree().process_frame
		assert_true(ui._session.cleared.is_empty())
		var key: StringName = &"DELIVERY__RESUME" if status.is_empty() else &"DELIVERY__RESTART"
		assert_eq(ui._focus.text, tr(key))
