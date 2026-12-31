extends GutTest
## UX-15 pad-only walk: real pad events pushed through the viewport (d-pad, A, B, LB/RB, Start),
## no keyboard and no mouse. Title -> Options -> every tab -> change a row -> back to the title
## with the focus on Options; a test-mode pause: Start -> Options -> back -> Back to the menu ->
## No -> Start resumes. Never a null focus, never a dead end.

var _guard: TestStateGuard = null
var _store: SettingsStore = null
var _was: SettingsStore = null  # what PlayerSettings.shared() listens to


func before_all() -> void:
	_guard = TestStateGuard.snapshot()


func after_all() -> void:
	_guard.restore()  # the shipped InputMap this walk installs (09 CH-04)


func before_each() -> void:
	_was = SettingsStore.shared()
	_store = SettingsStore.open("", "")
	SettingsStore.set_shared(_store)
	PlayerActions.shipped().install()
	@warning_ignore("return_value_discarded")
	PlayerActions.install_menu_pad()


func after_each() -> void:
	SettingsStore.set_shared(_was)
	get_tree().paused = false


func _pad(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var e: InputEventJoypadButton = InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = down
		get_viewport().push_input(e)
	await wait_process_frames(2)


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _focus_text() -> String:
	var b: Button = _focus() as Button
	return b.text if b != null else ""


## Moves the focus down until a button reads `text` (fails after `limit` presses).
func _down_to(text: String, limit: int = 12) -> bool:
	for i: int in limit:
		if _focus_text().begins_with(text):
			return true
		await _pad(JOY_BUTTON_DPAD_DOWN)
	return _focus_text().begins_with(text)


func test_title_options_tabs_and_back_by_pad() -> void:
	var stack: MenuStack = MenuStack.new()
	add_child_autofree(stack)
	var title: TitlePage = TitlePage.new({}, false)
	stack.push(title)
	await wait_process_frames(2)
	assert_not_null(_focus(), "the title opens with focus")
	var options_text: String = Loc.t(&"MENU__OPTIONS")
	assert_true(await _down_to(options_text), "d-pad reaches Options")
	var opener: Control = _focus()
	@warning_ignore("return_value_discarded")
	title.options_pressed.connect(func() -> void: stack.push(OptionsPage.new(_store)))
	await _pad(JOY_BUTTON_A)
	var options: OptionsPage = stack.top() as OptionsPage
	assert_not_null(options, "A opens Options")
	for i: int in _store.keys.tabs.size():
		assert_not_null(_focus(), "tab %d has focus" % options.tab)
		await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	assert_eq(options.tab, 0, "RB walked every tab and wrapped")
	var row: OptionRow = _focus() as OptionRow
	assert_not_null(row, "the first row of Gameplay & HUD has focus")
	var before: Variant = _store.value(row.id)
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	assert_ne(str(_store.value(row.id)), str(before), "d-pad right changed the row")
	await _pad(JOY_BUTTON_B)
	assert_eq(stack.top(), title, "B left Options")
	assert_eq(_focus(), opener, "the focus is back on Options")


func test_test_mode_pause_by_pad() -> void:
	var host: PauseHost = PauseHost.new()
	host.leave_text = Loc.t(&"MENU__BACK_TO_TEST_MENU")
	host.make_options = func() -> MenuPage: return OptionsPage.new(_store)
	add_child_autofree(host)
	await _pad(JOY_BUTTON_START)
	assert_true(get_tree().paused, "Start pauses")
	assert_eq(_focus(), host.page.resume_button)
	assert_true(await _down_to(Loc.t(&"MENU__OPTIONS")))
	await _pad(JOY_BUTTON_A)
	assert_true(host.stack.top() is OptionsPage)
	await _pad(JOY_BUTTON_B)
	assert_true(host.stack.top() is PausePage, "B back to the pause page")
	assert_true(await _down_to(Loc.t(&"MENU__BACK_TO_TEST_MENU")))
	await _pad(JOY_BUTTON_A)
	assert_true(host.stack.top() is ConfirmPage, "leaving asks")
	assert_eq(_focus_text(), Loc.t(&"MENU__NO"), "No is focused")
	await _pad(JOY_BUTTON_B)
	assert_true(host.stack.top() is PausePage, "B answers No")
	await _pad(JOY_BUTTON_START)
	assert_false(get_tree().paused, "Start resumes")
