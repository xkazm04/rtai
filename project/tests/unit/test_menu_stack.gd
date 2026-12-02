extends GutTest
## MenuStack / MenuPage / ConfirmPage / UiTheme (UX-01): every page opens with focus, ui_cancel
## pops exactly one page and gives focus back to the opener, a confirm starts on No, the focus
## graph reaches every row by ui_down, and no theme font is under 16 px.

var _stack: MenuStack = null
var _opener: Button = null
var _guard: TestStateGuard = null


func before_all() -> void:
	_guard = TestStateGuard.snapshot()


func after_all() -> void:
	_guard.restore()  # the shipped InputMap the tab test installs (09 CH-04)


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


func test_the_wash_shows_only_while_a_page_is_up() -> void:
	assert_false(_stack._wash.visible)
	assert_true(_stack._wash.is_inside_tree(), "the wash is in the layer")
	_stack.push(_page(1))
	assert_true(_stack._wash.visible)
	_stack.pop()
	assert_false(_stack._wash.visible)


func test_pop_frees_the_page_and_says_so() -> void:
	var p: MenuPage = _page(1)
	watch_signals(_stack)
	_stack.push(p)
	_stack.pop()
	assert_signal_emitted_with_parameters(_stack, "page_closed", [&"mock"])
	assert_false(p.is_inside_tree(), "the page left the tree")


func test_clear_pops_every_page() -> void:
	_stack.push(_page(1))
	_stack.push(_page(1))
	_stack.clear()
	assert_false(_stack.is_open())


func test_fit_sizes_the_root_to_the_viewport_over_the_scale() -> void:
	_stack.fit()
	var k: float = UiScale.factor(get_window())
	var want: Vector2 = get_viewport().get_visible_rect().size / k
	assert_almost_eq(_stack.root.size.x, want.x, 0.5)
	assert_almost_eq(_stack.scale.x, k, 0.001)


class Tabbed:
	extends MenuPage
	var steps: Array[int] = []

	func tab_step(dir: int) -> void:
		steps.append(dir)


func test_tab_actions_reach_a_tabbed_page() -> void:
	PlayerActions.shipped().install()
	var p: Tabbed = Tabbed.new(&"tabs")
	@warning_ignore("return_value_discarded")
	p.add_button("x", func() -> void: pass)
	_stack.push(p)
	for action: StringName in [&"menu_tab_next", &"menu_tab_prev"]:
		var ev: InputEventAction = InputEventAction.new()
		ev.action = action
		ev.pressed = true
		_stack._unhandled_input(ev)
	assert_eq(p.steps, [1, -1] as Array[int])


func test_a_popped_page_whose_opener_left_focuses_the_next_page() -> void:
	var a: MenuPage = _page(2)
	_stack.push(a)
	var b: MenuPage = _page(1)
	_stack.push(b)
	_stack._openers[-1] = null
	_stack.pop()
	assert_eq(_focus(), a.first_focus())


func test_an_echoed_cancel_does_not_pop() -> void:
	_stack.push(_page(1))
	var ev: InputEventKey = InputEventKey.new()
	ev.physical_keycode = KEY_ESCAPE
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	ev.echo = true
	_stack._unhandled_input(ev)
	assert_true(_stack.is_open())
