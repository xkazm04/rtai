extends GutTest
## PauseHost / PausePage (UX-02): open pauses the tree with the pause page focused on Resume,
## ui_cancel resumes, leave and restart unpause before their action, the focus-loss policy, and
## the test-mode wiring (TestModePause) leaves through TestModeLaunch.

var _host: PauseHost = null


func before_each() -> void:
	_host = PauseHost.new()
	add_child_autofree(_host)


func after_each() -> void:
	get_tree().paused = false


func test_open_pauses_and_focuses_resume() -> void:
	_host.open()
	assert_true(get_tree().paused)
	assert_true(_host.is_open())
	assert_eq(get_viewport().gui_get_focus_owner(), _host.page.resume_button)


func test_cancel_resumes() -> void:
	_host.open()
	var ev: InputEventAction = InputEventAction.new()
	ev.action = &"ui_cancel"
	ev.pressed = true
	_host.stack._unhandled_input(ev)
	assert_false(get_tree().paused)
	assert_false(_host.is_open())


func test_leave_unpauses_before_its_action() -> void:
	var seen: Array[bool] = []
	_host.on_leave = func() -> void: seen.append(get_tree().paused)
	_host.open()
	_host.page.leave_pressed.emit()
	assert_eq(seen, [false] as Array[bool], "the action ran unpaused")


func test_restart_unpauses_too() -> void:
	var ran: Array[int] = []
	_host.on_restart = func() -> void: ran.append(1)
	_host.open()
	_host.page.restart_pressed.emit()
	assert_eq(ran.size(), 1)
	assert_false(get_tree().paused)


func test_leave_row_only_with_a_leave_text() -> void:
	var without: PausePage = autofree(PausePage.new(""))
	var with_leave: PausePage = autofree(PausePage.new("Back"))
	assert_eq(with_leave.focusables().size(), without.focusables().size() + 1)


func test_extra_rows_show_on_the_page() -> void:
	var page: PausePage = autofree(PausePage.new("", [["Turn all", func() -> void: pass]]))
	var texts: Array[String] = []
	for c: Control in page.focusables():
		texts.append((c as Button).text)
	assert_has(texts, "Turn all")


func test_focus_loss_policy() -> void:
	_host.focus_policy = func() -> String: return "on"
	assert_true(_host.pauses_on_focus_loss())
	_host.focus_policy = func() -> String: return "off"
	assert_false(_host.pauses_on_focus_loss())
	_host.focus_policy = func() -> String: return "device"
	assert_eq(_host.pauses_on_focus_loss(), DeviceProfile.shared().is_handheld())


func test_focus_out_opens_when_the_policy_says_so() -> void:
	_host.focus_policy = func() -> String: return "on"
	_host._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_true(_host.is_open())


func test_resume_clears_every_page() -> void:
	_host.make_options = func() -> MenuPage: return ConfirmPage.new("o")
	_host.open()
	_host.page.options_pressed.emit()
	assert_eq(_host.stack.pages.size(), 2)
	_host.resume()
	assert_false(_host.stack.is_open(), "options and pause both gone")


func test_quit_unpauses_then_runs() -> void:
	var seen: Array[bool] = []
	_host.on_quit = func() -> void: seen.append(get_tree().paused)
	_host.open()
	_host.page.quit_pressed.emit()
	assert_eq(seen, [false] as Array[bool])


func test_the_pause_press_is_handled() -> void:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = &"pause" if InputMap.has_action(&"pause") else &"ui_cancel"
	ev.pressed = true
	get_viewport().push_input(ev)
	assert_true(_host.is_open())
	assert_true(get_viewport().is_input_handled(), "the press stops at the host")


func test_an_echo_does_not_toggle() -> void:
	var ev: InputEventKey = InputEventKey.new()
	ev.physical_keycode = KEY_ESCAPE
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	ev.echo = true
	_host._unhandled_input(ev)
	assert_false(_host.is_open(), "a held key's repeat is not a press")

	ev.echo = false
	_host._unhandled_input(ev)
	assert_true(_host.is_open(), "the same press without echo opens it")
