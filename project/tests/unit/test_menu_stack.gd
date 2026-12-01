extends GutTest
## MenuStack / MenuPage / ConfirmPage / UiTheme (UX-01): every page opens with focus, ui_cancel
## pops exactly one page and gives focus back to the opener, a confirm starts on No, the focus
## graph reaches every row by ui_down, and no theme font is under 16 px.

var _stack: MenuStack = null
var _opener: Button = null


func before_each() -> void:
	_opener = Button.new()
	_opener.focus_mode = Control.FOCUS_ALL
	add_child_autofree(_opener)
	_opener.grab_focus()
	_stack = MenuStack.new()
	add_child_autofree(_stack)


func _page(rows: int) -> MenuPage:
	var p: MenuPage = MenuPage.new(&"mock")
	for i: int in rows:
		@warning_ignore("return_value_discarded")
		p.add_button("row %d" % i, func() -> void: pass)
	return p


func _focus() -> Control:
	return get_viewport().gui_get_focus_owner()


func _cancel() -> void:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = &"ui_cancel"
	ev.pressed = true
	_stack._unhandled_input(ev)


func test_push_focuses_the_first_row_and_pop_gives_it_back() -> void:
	var p: MenuPage = _page(3)
	_stack.push(p)
	assert_eq(_focus(), p.first_focus())
	assert_not_null(_focus(), "a page never opens without focus")
	_stack.pop()
	assert_eq(_focus(), _opener)
	assert_false(_stack.is_open())


func test_ui_cancel_pops_exactly_one_page() -> void:
	var a: MenuPage = _page(2)
	_stack.push(a)
	var opener_b: Control = _focus()
	var b: MenuPage = _page(2)
	_stack.push(b)
	assert_false(a.visible, "only the top page shows")
	_cancel()
	assert_eq(_stack.pages.size(), 1)
	assert_true(a.visible)
	assert_eq(_focus(), opener_b)


func test_confirm_starts_on_no_and_cancel_answers_no() -> void:
	var ask: ConfirmPage = ConfirmPage.new("Quit?")
	watch_signals(ask)
	_stack.push(ask)
	assert_eq(_focus(), ask.no_button)
	_cancel()
	assert_signal_emitted_with_parameters(ask, "answered", [false])
	assert_false(_stack.is_open())


func test_focus_graph_reaches_every_row_of_a_12_row_page() -> void:
	var p: MenuPage = _page(12)
	_stack.push(p)
	await wait_physics_frames(1)
	var rows: Array[Control] = p.focusables()
	assert_eq(rows.size(), 12)
	var seen: Dictionary = {}
	var at: Control = rows[0]
	for i: int in rows.size():
		seen[at] = true
		var next: Control = at.find_valid_focus_neighbor(SIDE_BOTTOM)
		if next == null:
			break
		at = next
	assert_eq(seen.size(), 12, "ui_down walks every row")


func test_a_page_with_no_focusable_row_has_no_first_focus() -> void:
	var p: MenuPage = MenuPage.new(&"empty")
	assert_null(p.first_focus(), "the planted fault the stack test would catch")


func test_theme_fonts_are_at_least_16_px() -> void:
	for px: int in UiTheme.font_sizes(UiTheme.build()):
		assert_gte(px, UiTheme.SMALL_PX)
