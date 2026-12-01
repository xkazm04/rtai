extends GutTest
## UX-02: quest 1's pause on the shell (ux_pause_menu on): the card's show_pause pushes a
## PausePage on its stack focused on Resume; Resume, Restart and Quit map to the card's signals
## (Quest1Game wires them as before); hide_all clears the page; pad B resumes once.


func before_each() -> void:
	SettingsStore.shared().override(&"ux_pause_menu", true)


func _card() -> Quest1Card:
	var card: Quest1Card = Quest1Card.new()
	add_child_autofree(card)
	return card


func test_show_pause_pushes_the_page() -> void:
	var card: Quest1Card = _card()
	card.show_pause()
	assert_true(card.pause_up)
	var page: PausePage = card.stack.top() as PausePage
	assert_not_null(page)
	assert_eq(get_viewport().gui_get_focus_owner(), page.resume_button)
	assert_false(card._panel.visible, "the old card stays hidden")


func test_rows_map_to_the_card_signals() -> void:
	var card: Quest1Card = _card()
	watch_signals(card)
	card.show_pause()
	var page: PausePage = card.stack.top() as PausePage
	page.restart_pressed.emit()
	assert_signal_emitted(card, "continue_pressed", "Restart = the last checkpoint")
	page.quit_pressed.emit()
	assert_signal_emitted(card, "quit_pressed")
	page.cancel()
	assert_signal_emit_count(card, "resume_pressed", 1)


func test_hide_all_clears_the_page() -> void:
	var card: Quest1Card = _card()
	card.show_pause()
	card.hide_all()
	assert_false(card.stack.is_open())
	assert_false(card.pause_up)


func test_options_wraps_the_settings_panel() -> void:
	var card: Quest1Card = _card()
	var panel: Label = Label.new()
	card.show_pause(panel)
	(card.stack.top() as PausePage).options_pressed.emit()
	assert_eq(card.stack.pages.size(), 2)
	assert_true(panel.is_inside_tree())
