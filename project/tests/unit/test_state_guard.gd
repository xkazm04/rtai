extends GutTest
## 09 CH-04: TestStateGuard names the shared state a script leaves behind, and restores it.
## (mutate.mjs refuses files under tests/: these planted leaks are the guard's proof it can fail.)

const PLANTED: StringName = &"state_guard_planted"

var _base: TestStateGuard


func before_each() -> void:
	_base = TestStateGuard.snapshot(get_tree())


func after_each() -> void:
	_base.restore(get_tree())


func test_no_change_is_no_leak() -> void:
	assert_eq(_base.diff(TestStateGuard.snapshot(get_tree())), PackedStringArray())


func test_a_planted_input_action_is_exactly_one_leak_and_restore_removes_it() -> void:
	InputMap.add_action(PLANTED)
	var leaks: PackedStringArray = _base.diff(TestStateGuard.snapshot(get_tree()))
	assert_eq(leaks, PackedStringArray(["LEAK InputMap action %s added" % PLANTED]))
	_base.restore(get_tree())
	assert_false(InputMap.has_action(PLANTED), "the next script sees the baseline")
	assert_eq(_base.diff(TestStateGuard.snapshot(get_tree())), PackedStringArray())


func test_an_erased_or_rebound_action_is_named_and_restored() -> void:
	var some: StringName = InputMap.get_actions()[0]
	var count: int = InputMap.action_get_events(some).size()
	InputMap.erase_action(some)
	assert_eq(
		_base.diff(TestStateGuard.snapshot(get_tree())),
		PackedStringArray(["LEAK InputMap action %s erased" % some])
	)
	_base.restore(get_tree())
	assert_true(InputMap.has_action(some))
	assert_eq(InputMap.action_get_events(some).size(), count)


func test_view_launch_args_and_engine_leaks_are_named() -> void:
	var other: String = "top" if ViewMode.shared().id != &"top" else "tilt"
	ViewMode.select(other)
	LaunchArgs.parse(PackedStringArray(["--state-guard-planted"]))
	Engine.time_scale = 0.5
	var leaks: PackedStringArray = _base.diff(TestStateGuard.snapshot(get_tree()))
	assert_eq(leaks.size(), 3, str(leaks))
	assert_true(leaks[0].begins_with("LEAK ViewMode "), leaks[0])
	assert_true(leaks[1].begins_with("LEAK LaunchArgs "), leaks[1])
	assert_true(leaks[2].begins_with("LEAK Engine.time_scale "), leaks[2])
	_base.restore(get_tree())
	assert_eq(_base.diff(TestStateGuard.snapshot(get_tree())), PackedStringArray())
