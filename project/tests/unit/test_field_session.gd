extends GutTest

const Roster = preload("res://dev/field/roster.gd")

var _reports: Array[Dictionary] = []


class BoardHost:
	extends "res://dev/field/host.gd"

	# Exercise the real board and host without installing global player bindings.
	func _ready() -> void:
		_previous_joke = Loc.joke
		add_child(_ui)
		_menu()


class Attempt:
	extends Node
	signal scoring
	signal reporting
	var outcome: StringName
	var ticks: int = 0
	var reports: int = 0
	var finish: int
	var on_rails: bool = false
	var facts: Array[String] = []

	func _init(final_tick: int = 2) -> void:
		finish = final_tick

	func configure(context: Dictionary) -> bool:
		if not context.has("site"):
			return false
		var sites: Array = context["site"]
		var first: String = sites[0]
		facts.append(first)
		sites.clear()
		return true

	func set_pilot(active: bool) -> void:
		on_rails = active

	func advance(pilot: bool) -> void:
		ticks += 1
		if ticks == finish:
			scoring.emit()
			outcome = &"win" if pilot else &"loss"

	func report() -> Dictionary:
		reports += 1
		reporting.emit()
		return {"facts": facts}


class Broken:
	extends Node
	var outcome: StringName

	func advance(_step: int) -> void:
		outcome = &"win"

	func report() -> Dictionary:
		return {}


func _observe(receipt: Dictionary) -> void:
	_reports.append(receipt)


func test_all_checked_in_missions_implement_the_same_boundary() -> void:
	for id: String in Roster.FOLDERS:
		var root: Script = load(Roster.path(id).get_basename() + ".gd")
		assert_true(FieldSession.accepts_script(root), "bad adapter " + id)


func test_context_and_result_have_no_shared_mutable_containers() -> void:
	_reports.clear()
	var run := FieldSession.new()
	var attempt := Attempt.new()
	add_child_autofree(attempt)
	@warning_ignore("return_value_discarded")
	run.settled.connect(_observe)
	var request: Dictionary = {"site": ["yard"]}
	assert_true(run.begin("07", attempt, true, request))
	assert_true(attempt.on_rails)
	var sites: Array = request["site"]
	assert_eq(sites, ["yard"])
	assert_eq(run.advance(true), &"")
	assert_true(run.receipt().is_empty())
	assert_eq(run.advance(true), &"win")
	var copy: Array = _reports[0]["mission"]["facts"]
	copy.clear()
	attempt.facts.clear()
	var saved: Array = run.receipt()["mission"]["facts"]
	assert_eq(saved, ["yard"])
	assert_eq(run.advance(false), &"win")
	run.cancel()
	assert_eq(_reports.size(), 1)
	assert_eq(attempt.ticks, 2)
	assert_false(run.begin("07", attempt, true))


func test_cancellation_and_loss_are_distinct() -> void:
	for abort: bool in [true, false]:
		var run := FieldSession.new()
		var attempt := Attempt.new()
		add_child_autofree(attempt)
		assert_true(run.begin("09", attempt, false))
		assert_eq(run.advance(false), &"")
		if abort:
			run.cancel()
		var expected: StringName = &"cancelled" if abort else &"loss"
		assert_eq(run.advance(false), expected)
		var elapsed: int = run.receipt()["ticks"]
		assert_eq(elapsed, 1 if abort else 2)


func test_failed_initialization_cannot_advance_a_mission() -> void:
	var run := FieldSession.new()
	var attempt := Attempt.new()
	var broken := Broken.new()
	add_child_autofree(attempt)
	add_child_autofree(broken)
	assert_false(run.begin("07", broken, false))
	assert_false(run.begin("07", attempt, false, {"unknown": "unhandled"}))
	assert_eq(run.advance(true), &"")
	assert_eq(attempt.ticks, 0)
	assert_true(run.receipt().is_empty())


func test_cancel_during_final_tick_or_report_prevents_a_second_result() -> void:
	for during_step: bool in [true, false]:
		_reports.clear()
		var run := FieldSession.new()
		var attempt := Attempt.new(1)
		add_child_autofree(attempt)
		assert_true(run.begin("07", attempt, true))
		assert_eq(run.settled.connect(_observe), OK)
		var interrupt: Signal = attempt.scoring if during_step else attempt.reporting
		assert_eq(interrupt.connect(run.cancel), OK)
		assert_eq(run.advance(true), &"cancelled")
		assert_eq(attempt.reports, 0 if during_step else 1)
		assert_eq(_reports.size(), 1)
		assert_eq(_reports[0], run.receipt())
		var mission: Dictionary = run.receipt()["mission"]
		assert_true(mission.is_empty())
		assert_eq(run.advance(true), &"cancelled")


func test_scoring_callback_cannot_advance_twice_in_one_tick() -> void:
	var run := FieldSession.new()
	var attempt := Attempt.new(1)
	add_child_autofree(attempt)
	assert_true(run.begin("07", attempt, true))
	assert_eq(attempt.scoring.connect(run.advance.bind(true)), OK)
	assert_eq(run.advance(true), &"win")
	assert_eq(run.ticks, 1)
	assert_eq(attempt.ticks, 1)
	assert_eq(attempt.reports, 1)


func test_retiring_a_scene_during_the_tick_cancels_the_attempt() -> void:
	var run := FieldSession.new()
	var attempt := Attempt.new(1)
	add_child(attempt)
	assert_true(run.begin("07", attempt, true))
	assert_eq(attempt.scoring.connect(attempt.queue_free), OK)
	assert_eq(run.advance(true), &"cancelled")
	assert_eq(attempt.reports, 0)
	assert_eq(run.ticks, 1)


func test_return_to_board_during_completion_cannot_reopen_the_result() -> void:
	for retire: bool in [true, false]:
		var host := BoardHost.new()
		add_child_autofree(host)
		var attempt := Attempt.new(1)
		host.add_child(attempt)
		var run := FieldSession.new()
		assert_true(run.begin("07", attempt, true))
		host._run = run
		host._game = attempt
		host._id = "07"
		if retire:
			assert_eq(attempt.scoring.connect(attempt.queue_free), OK)
		else:
			assert_eq(run.settled.connect(host._menu.unbind(1)), OK)
		host.advance(true)
		assert_eq(run.outcome, &"cancelled" if retire else &"win")
		assert_true(host._ui._board_open)
		assert_null(host._run)
		assert_false(host._ending)
		assert_false(get_tree().paused)
		await get_tree().process_frame
		assert_true(host._ui._focus.has_focus())
		host.queue_free()
		await get_tree().process_frame
