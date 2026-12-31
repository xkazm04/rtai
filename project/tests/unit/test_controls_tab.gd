extends GutTest
## ControlsTab (UX-08): a keys and a pad button per rebindable action on the desktop; read-only
## labels on handheld rows (C5 a); a capture through feed() rebinds and redraws; a conflict asks.

var _guard: TestStateGuard = null

var _store: SettingsStore = null
var _was: SettingsStore = null  # what PlayerSettings.shared() listens to


func before_all() -> void:
	_guard = TestStateGuard.snapshot()


func after_all() -> void:
	_guard.restore()  # the shipped InputMap these tests install (09 CH-04)


func before_each() -> void:
	_was = SettingsStore.shared()
	_store = SettingsStore.open("", "")
	SettingsStore.set_shared(_store)
	PlayerActions.shipped().install()


func after_each() -> void:
	SettingsStore.set_shared(_was)
	PlayerActions.shipped().install()


func _tab(handheld: bool) -> ControlsTab:
	var stack: MenuStack = MenuStack.new()
	add_child_autofree(stack)
	var tab: ControlsTab = ControlsTab.build(_store, handheld, stack)
	add_child_autofree(tab)
	return tab


func _buttons(tab: ControlsTab) -> int:
	return tab.find_children("*", "Button", true, false).size()


func test_desktop_has_buttons_handheld_is_read_only() -> void:
	assert_gt(_buttons(_tab(false)), 20)
	assert_eq(_buttons(_tab(true)), 0)


func test_capture_rebinds_and_redraws() -> void:
	var tab: ControlsTab = _tab(false)
	tab.begin(&"dash", false, null)
	assert_true(tab.waiting())
	var k: InputEventKey = InputEventKey.new()
	k.physical_keycode = KEY_Z
	k.pressed = true
	watch_signals(tab)
	tab.feed(k, Time.get_ticks_msec())
	assert_signal_emitted_with_parameters(tab, "rebound", [&"dash"])
	assert_eq(ActionLabels.key_name(&"dash"), "Z")


func test_conflict_asks_to_swap() -> void:
	var tab: ControlsTab = _tab(false)
	tab.begin(&"dash", false, null)
	var k: InputEventKey = InputEventKey.new()
	k.physical_keycode = KEY_E
	k.pressed = true
	tab.feed(k, Time.get_ticks_msec())
	assert_true(tab.stack.top() is ConfirmPage)
	(tab.stack.top() as ConfirmPage).yes_button.pressed.emit()
	assert_eq(ActionLabels.key_name(&"dash"), "E")
	assert_eq(ActionLabels.key_name(&"interact"), "Shift")
