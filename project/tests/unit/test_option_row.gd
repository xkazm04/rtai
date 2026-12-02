extends GutTest
## OptionRow (UX-01) and UiScale: a row per settings key; left / right step it (bool flips, enum
## cycles, float steps 10 %), A steps forward; the menu scale follows the window height only
## when the mode draws unstretched.


func _row(key: StringName) -> OptionRow:
	var store: SettingsStore = SettingsStore.open("", "")
	return autofree(OptionRow.for_key(store, key))


func test_bool_row_flips_and_reads_on_off() -> void:
	var row: OptionRow = _row(&"reduced_motion")
	assert_true(row.text.ends_with(Loc.t(&"SETTINGS__OFF")), row.text)
	row.step(1)
	assert_true(row.store.b(&"reduced_motion"))
	assert_true(row.text.ends_with(Loc.t(&"SETTINGS__ON")), row.text)


func test_enum_row_cycles_both_ways() -> void:
	var row: OptionRow = _row(&"display_window")
	row.step(1)
	assert_eq(row.store.s(&"display_window"), "borderless")
	row.step(-1)
	row.step(-1)
	assert_eq(row.store.s(&"display_window"), "fullscreen", "wraps")


func test_numeric_enum_row_cycles() -> void:
	var row: OptionRow = _row(&"frame_cap")
	row.step(1)
	assert_eq(row.store.i(&"frame_cap"), 30)


func test_float_row_steps_ten_percent_and_clamps() -> void:
	var row: OptionRow = _row(&"audio_master")
	row.step(1)
	assert_almost_eq(row.store.f(&"audio_master"), 0.9, 0.0001)
	row.step(1)
	row.step(1)
	assert_almost_eq(row.store.f(&"audio_master"), 1.0, 0.0001)
	assert_true(row.text.ends_with("100%"), row.text)


func test_press_steps_forward() -> void:
	var row: OptionRow = _row(&"hud_vitals")
	row.pressed.emit()
	assert_true(row.store.b(&"hud_vitals"))


func test_ui_scale_only_when_unstretched() -> void:
	var win: Window = get_window()
	var was: Window.ContentScaleMode = win.content_scale_mode
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	assert_eq(UiScale.factor(win), 1.0)
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	assert_almost_eq(UiScale.factor(win), maxf(win.size.y / UiScale.BASE_H, UiScale.MIN_K), 0.001)
	win.content_scale_mode = was


func test_footer_names_pad_or_keys() -> void:
	assert_gte(PlayerActions.install_menu_pad(), 0)
	assert_string_starts_with(FooterHints.line(true), "[A]")
	assert_false(FooterHints.line(false).begins_with("[A]"))
