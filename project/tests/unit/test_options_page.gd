extends GutTest
## OptionsPage (UX-06): rows generated from the settings.json ui blocks: every ui key has exactly
## one row on its tab (desktop and handheld rows together), LB / RB step the tabs and wrap, a
## handheld row hides the desktop-only keys, Reset puts a tab back, the Controls tab lists actions.

var _guard: TestStateGuard = null


func before_all() -> void:
	_guard = TestStateGuard.snapshot()


func after_all() -> void:
	_guard.restore()  # the shipped InputMap these tests install (09 CH-04)


func _page(handheld: bool = false) -> OptionsPage:
	var stack: MenuStack = MenuStack.new()
	add_child_autofree(stack)
	var page: OptionsPage = OptionsPage.new(SettingsStore.open("", ""), handheld)
	stack.push(page)
	return page


func _row_ids(page: OptionsPage) -> Array[StringName]:
	var out: Array[StringName] = []
	for c: Node in page.rows_box.get_children():
		if c is OptionRow:
			out.append((c as OptionRow).id)
	return out


func test_every_ui_key_has_exactly_one_row() -> void:
	var union: Dictionary = {}
	for handheld: bool in [false, true]:
		var count: Dictionary[StringName, int] = {}
		var page: OptionsPage = _page(handheld)
		for t: int in page.store.keys.tabs.size():
			page.show_tab(t)
			for id: StringName in _row_ids(page):
				count[id] = (count[id] if count.has(id) else 0) + 1
				union[id] = true
		for id: StringName in count:
			assert_eq(count[id], 1, "%s once per device row" % id)
	var keys: SettingsKeys = SettingsKeys.shipped()
	for id: StringName in keys.ids:
		assert_eq(union.has(id), keys.rows[id].has("ui"), "%s row iff ui block" % id)


func test_handheld_hides_desktop_rows() -> void:
	var desk: OptionsPage = _page(false)
	var hand: OptionsPage = _page(true)
	var display: int = desk.store.keys.tabs.find("display")
	desk.show_tab(display)
	hand.show_tab(display)
	assert_has(_row_ids(desk), &"display_window")
	assert_does_not_have(_row_ids(hand), &"display_window")
	assert_has(_row_ids(hand), &"frame_cap")


func test_tab_step_wraps() -> void:
	var page: OptionsPage = _page()
	page.tab_step(-1)
	assert_eq(page.tab, page.store.keys.tabs.size() - 1)
	page.tab_step(1)
	assert_eq(page.tab, 0)


func test_rows_follow_table_order() -> void:
	var page: OptionsPage = _page()
	page.show_tab(page.store.keys.tabs.find("audio"))
	assert_eq(
		_row_ids(page), [&"audio_master", &"audio_music", &"audio_sfx", &"audio_voice", &"audio_ui"]
	)


func test_reset_tab_restores_defaults() -> void:
	var page: OptionsPage = _page()
	page.show_tab(page.store.keys.tabs.find("audio"))
	page.store.set_value(&"audio_sfx", 0.2)
	page.reset_tab()
	assert_almost_eq(page.store.f(&"audio_sfx"), 1.0, 0.0001)


func test_controls_tab_holds_the_bindings() -> void:
	PlayerActions.shipped().install()
	var page: OptionsPage = _page()
	page.show_tab(page.store.keys.tabs.find("controls"))
	var tabs: Array[Node] = page.rows_box.find_children("*", "ControlsTab", false, false)
	assert_eq(tabs.size(), 1)
	assert_false(OptionsRows.actions().has(&"pause"), "pause is never listed")
