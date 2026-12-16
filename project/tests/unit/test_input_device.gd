extends GutTest
## InputDevice (UX-07, STM-09): the last-used device with a 0.5 s hold after a switch, stick drift
## under the deadzone ignored, trackpad motion ignored on handheld rows; and the tap never
## consumes an event.


func _key(pressed: bool = true) -> InputEventKey:
	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = KEY_E
	e.pressed = pressed
	return e


func _button(pressed: bool = true) -> InputEventJoypadButton:
	var e: InputEventJoypadButton = InputEventJoypadButton.new()
	e.button_index = JOY_BUTTON_A
	e.pressed = pressed
	e.device = -1
	return e


func _stick(value: float) -> InputEventJoypadMotion:
	var e: InputEventJoypadMotion = InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_LEFT_X
	e.axis_value = value
	e.device = -1
	return e


func _motion(px: float) -> InputEventMouseMotion:
	var e: InputEventMouseMotion = InputEventMouseMotion.new()
	e.relative = Vector2(px, 0.0)
	return e


func test_key_then_pad_then_key_inside_the_hold_does_not_flicker() -> void:
	var d: InputDevice = InputDevice.new()
	assert_false(d.observe(_key(), 1000), "already the keys")
	assert_true(d.observe(_button(), 1100))
	assert_true(d.pad)
	assert_false(d.observe(_key(), 1300), "0.2 s after the switch: held")
	assert_true(d.pad)
	assert_eq(d.switches, 1)


func test_switch_back_once_the_hold_has_passed() -> void:
	var d: InputDevice = InputDevice.new()
	assert_true(d.observe(_button(), 1000))
	assert_false(d.observe(_key(), 1000 + InputDevice.HOLD_MS - 1))
	assert_true(d.observe(_key(), 1000 + InputDevice.HOLD_MS))
	assert_false(d.pad)


func test_stick_drift_under_the_deadzone_never_switches() -> void:
	var d: InputDevice = InputDevice.new()
	for i: int in 50:
		assert_false(d.observe(_stick(0.19 * (1.0 if i % 2 == 0 else -1.0)), 1000 + i * 700))
	assert_false(d.pad)
	assert_true(d.observe(_stick(0.6), 100000))


func test_releases_say_nothing() -> void:
	var d: InputDevice = InputDevice.new()
	assert_false(d.observe(_button(false), 1000))
	assert_false(d.pad)


func test_trackpad_motion_does_not_flip_on_handheld_rows_but_a_click_does() -> void:
	var d: InputDevice = InputDevice.new()
	d.pad = true
	d.click_flips = true
	assert_false(d.observe(_motion(40.0), 5000))
	assert_true(d.pad)
	var click: InputEventMouseButton = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	assert_true(d.observe(click, 6000))
	assert_false(d.pad)


func test_desktop_mouse_motion_flips_but_a_nudge_does_not() -> void:
	var d: InputDevice = InputDevice.new()
	d.pad = true
	assert_false(d.observe(_motion(1.0), 5000), "a nudge")
	assert_true(d.observe(_motion(20.0), 5000))


func test_changed_signal_on_a_switch_only() -> void:
	var d: InputDevice = InputDevice.new()
	watch_signals(d)
	assert_false(d.observe(_key(), 1000))
	assert_signal_not_emitted(d, "changed")
	assert_true(d.observe(_button(), 2000))
	assert_signal_emitted_with_parameters(d, "changed", [true])


func test_the_tap_never_consumes_an_event() -> void:
	var tap: InputTap = InputTap.new()
	add_child_autofree(tap)
	var vp: Viewport = tap.get_viewport()
	for e: InputEvent in [_key(), _button(), _stick(0.9), _motion(30.0)]:
		tap._input(e)
		assert_false(vp.is_input_handled(), "%s passes through" % e.get_class())


func test_tap_waits_for_scene_setup_and_stays_above_new_scenes() -> void:
	var holder: Node = Node.new()
	add_child_autofree(holder)
	InputTap._install(holder)
	InputTap._install(holder)
	assert_eq(holder.get_child_count(), 1)
	assert_true(holder.get_child(0) is InputTap)
	holder.add_child(Node.new())
	await get_tree().process_frame
	await get_tree().process_frame
	assert_true(holder.get_child(-1) is InputTap)


func test_startup_has_one_live_tap_after_duplicate_mounts() -> void:
	var tree: SceneTree = get_tree()
	InputTap.mount(tree)
	InputTap.mount(tree)
	await tree.process_frame
	await tree.process_frame
	var count: int = 0
	for child: Node in tree.root.get_children():
		if child is InputTap:
			count += 1
	assert_eq(count, 1)
	assert_true(tree.root.get_child(-1) is InputTap)
