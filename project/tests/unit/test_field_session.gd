extends GutTest

const Roster = preload("res://dev/field/roster.gd")

var _reports: Array[Dictionary] = []


class Attempt:
	extends Node
	var outcome: StringName
	var ticks: int = 0
	var on_rails: bool = false
	var facts: Array[String] = []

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
		if ticks == 2:
			outcome = &"win" if pilot else &"loss"

	func report() -> Dictionary:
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
