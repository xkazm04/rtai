extends GutTest
## UX-08: binding rows round-trip for each event kind, saved rows replace the defaults per
## device, captures (key, pad button, trigger), Esc / Start / timeout cancel, a conflict inside
## a context is refused or swapped, across contexts it is allowed, reset, and the TickInput bits
## never move (tapes replay: bits are per action, a rebound ghost deploy keeps its wire bit).

var _guard: TestStateGuard = null

var _store: SettingsStore = null
var _was: SettingsStore = null  # what PlayerSettings.shared() listens to
var _model: RebindModel = null


func before_all() -> void:
	_guard = TestStateGuard.snapshot()


func after_all() -> void:
	_guard.restore()  # the shipped InputMap these tests install (09 CH-04)


func before_each() -> void:
	_was = SettingsStore.shared()
	_store = SettingsStore.open("", "")
	SettingsStore.set_shared(_store)
	PlayerActions.shipped().install()
	_model = RebindModel.new(_store, PlayerActions.shipped().rows)


func after_each() -> void:
	SettingsStore.set_shared(_was)
	PlayerActions.shipped().install()


func _key(code: Key) -> InputEventKey:
	var e: InputEventKey = InputEventKey.new()
	e.physical_keycode = code
	e.pressed = true
	return e


func _button(b: JoyButton) -> InputEventJoypadButton:
	var e: InputEventJoypadButton = InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = true
	return e


func test_rows_round_trip_each_kind() -> void:
	var m: InputEventMouseButton = InputEventMouseButton.new()
	m.button_index = MOUSE_BUTTON_MIDDLE
	var t: InputEventJoypadMotion = InputEventJoypadMotion.new()
	t.axis = JOY_AXIS_TRIGGER_LEFT
	t.axis_value = 1.0
	for e: InputEvent in [_key(KEY_Q), m, _button(JOY_BUTTON_Y), t]:
		var row: Dictionary = BindingRows.row_of(&"dash", e)
		assert_eq(BindingRows.row_of(&"dash", BindingRows.event_of(row)), row, e.get_class())


func test_key_capture_saves_a_row_and_rebinds() -> void:
	assert_true(_model.begin(&"dash", false, 0))
	assert_eq(_model.capture(_key(KEY_Z), 100), RebindModel.State.DONE)
	assert_eq(ActionLabels.key_name(&"dash"), "Z")
	assert_eq(_store.bindings().size(), 1)
	assert_eq(str(_store.bindings()[0]["kind"]), "key")


func test_pad_capture_ignores_keys_and_takes_a_button() -> void:
	assert_true(_model.begin(&"dash", true, 0))
	assert_eq(_model.capture(_key(KEY_Z), 10), RebindModel.State.WAITING)
	assert_eq(_model.capture(_button(JOY_BUTTON_LEFT_STICK), 20), RebindModel.State.CONFLICT)
	_model.cancel()
	assert_true(_model.begin(&"dash", true, 30))
	assert_eq(
		_model.capture(_button(JOY_BUTTON_DPAD_LEFT), 40), RebindModel.State.CONFLICT, "move_left"
	)


func test_escape_start_and_timeout_cancel() -> void:
	assert_true(_model.begin(&"dash", false, 0))
	assert_eq(_model.capture(_key(KEY_ESCAPE), 10), RebindModel.State.CANCELLED)
	assert_true(_model.begin(&"dash", true, 0))
	assert_eq(_model.capture(_button(JOY_BUTTON_START), 10), RebindModel.State.CANCELLED)
	assert_true(_model.begin(&"dash", false, 0))
	assert_eq(_model.capture(_key(KEY_Z), RebindModel.TIMEOUT_MS), RebindModel.State.CANCELLED)
	assert_eq(_store.bindings().size(), 0)


func test_conflict_in_context_swaps() -> void:
	assert_true(_model.begin(&"dash", false, 0))
	assert_eq(_model.capture(_key(KEY_E), 10), RebindModel.State.CONFLICT)
	assert_eq(_model.conflict_with, &"interact")
	_model.swap()
	assert_eq(ActionLabels.key_name(&"dash"), "E")
	assert_eq(ActionLabels.key_name(&"interact"), "Shift", "interact took dash's old key")


func test_across_contexts_is_allowed() -> void:
	assert_true(_model.begin(&"dash", false, 0))
	assert_eq(_model.capture(_key(KEY_R), 10), RebindModel.State.CONFLICT, "reload is on foot")
	_model.cancel()
	assert_true(_model.begin(&"handbrake", false, 0))
	assert_eq(_model.capture(_key(KEY_SHIFT), 10), RebindModel.State.DONE, "dash is not a car key")


func test_menu_rows_never_capture() -> void:
	assert_false(_model.begin(&"pause", false, 0))
	assert_false(_model.begin(&"menu_tab_next", true, 0))
	assert_false(_model.begin(&"aim_up", true, 0))


func test_reset_one_and_all() -> void:
	assert_true(_model.begin(&"dash", false, 0))
	assert_ne(_model.capture(_key(KEY_Z), 10), RebindModel.State.WAITING)
	assert_true(_model.begin(&"melee", false, 0))
	assert_ne(_model.capture(_key(KEY_X), 10), RebindModel.State.WAITING)
	_model.reset(&"dash")
	assert_eq(ActionLabels.key_name(&"dash"), "Shift")
	assert_eq(ActionLabels.key_name(&"melee"), "X")
	_model.reset()
	assert_eq(ActionLabels.key_name(&"melee"), "F")


func test_saved_rows_survive_a_session_reinstall() -> void:
	_store.set_bindings([{"action": "reload", "kind": "pad_button", "button_index": 13}])
	PlayerActions.shipped().install()
	var pads: Array[int] = []
	for ev: InputEvent in InputMap.action_get_events(&"reload"):
		if ev is InputEventJoypadButton:
			pads.append((ev as InputEventJoypadButton).button_index)
	assert_eq(pads, [13] as Array[int], "the saved pad row replaced R3")
	assert_eq(ActionLabels.key_name(&"reload"), "R", "the keyboard default stays")


func test_tick_bits_never_move() -> void:
	var before: Dictionary = PlayerActions.shipped().bits.duplicate()
	_store.set_bindings([{"action": "ghost_deploy_1", "kind": "key", "physical_keycode": KEY_9}])
	PlayerActions.shipped().install()
	assert_eq(PlayerActions.shipped().bits, before)
	var was: int = before[&"ghost_deploy_1"]
	assert_eq(PlayerActions.shipped().bit(&"ghost_deploy_1"), was)


func test_a_second_rebind_keeps_the_first() -> void:
	assert_true(_model.begin(&"dash", false, 0))
	assert_eq(_model.capture(_key(KEY_Z), 10), RebindModel.State.DONE)
	assert_true(_model.begin(&"melee", false, 20))
	assert_eq(_model.capture(_key(KEY_X), 30), RebindModel.State.DONE)
	assert_eq(_store.bindings().size(), 2, "dash's row survives melee's")
	assert_true(_model.begin(&"dash", true, 40))
	assert_eq(_model.capture(_button(JOY_BUTTON_DPAD_DOWN), 50), RebindModel.State.CONFLICT)
	_model.cancel()
	assert_true(_model.begin(&"reload", true, 60))
	assert_eq(_model.capture(_button(JOY_BUTTON_PADDLE1), 70), RebindModel.State.DONE)
	assert_eq(_store.bindings().size(), 3, "a pad row leaves the key rows alone")


func test_a_released_key_neither_binds_nor_cancels() -> void:
	assert_true(_model.begin(&"dash", false, 0))
	var up: InputEventKey = InputEventKey.new()
	up.physical_keycode = KEY_ESCAPE
	up.pressed = false
	assert_eq(_model.capture(up, 10), RebindModel.State.WAITING)
