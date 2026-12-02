extends GutTest
## TitlePage (UX-10): the Continue text from a canned meta.json, New game asks first when a save
## exists (straight on without one), Test mode only in dev builds, and on the card the shell keeps
## the `start_button` contract (pressing it starts the game).


func _stacked(page: MenuPage) -> MenuStack:
	var stack: MenuStack = MenuStack.new()
	add_child_autofree(stack)
	stack.push(page)
	return stack


func test_continue_text_names_the_save() -> void:
	var meta: Dictionary = {"quest": "collect-call", "beat": "b3-toner-room", "playtime_s": 720.0}
	assert_eq(TitlePage.continue_text(meta), "Continue: Collect Call, b3-toner-room, 12 min")


func test_new_game_with_a_save_asks_first() -> void:
	var page: TitlePage = TitlePage.new({"quest": "collect-call"})
	var stack: MenuStack = _stacked(page)
	watch_signals(page)
	page.new_game_button.pressed.emit()
	assert_signal_not_emitted(page, "new_game_pressed")
	assert_true(stack.top() is ConfirmPage)
	(stack.top() as ConfirmPage).yes_button.pressed.emit()
	assert_signal_emitted(page, "new_game_pressed")


func test_new_game_without_a_save_starts_at_once() -> void:
	var page: TitlePage = TitlePage.new({})
	assert_not_null(_stacked(page))
	watch_signals(page)
	page.new_game_button.pressed.emit()
	assert_signal_emitted(page, "new_game_pressed")
	assert_eq(page.first_focus(), page.new_game_button)


func test_test_mode_row_only_in_dev_builds() -> void:
	var dev: TitlePage = autofree(TitlePage.new({}, true))
	var ship: TitlePage = autofree(TitlePage.new({}, false))
	assert_eq(dev.focusables().size(), ship.focusables().size() + 1)


func test_card_start_button_contract_on_the_shell() -> void:
	SettingsStore.shared().override(&"ux_title", true)
	var card: Quest1Card = Quest1Card.new()
	add_child_autofree(card)
	watch_signals(card)
	card.show_title(false)
	card.start_button.pressed.emit()
	assert_signal_emitted(card, "start_pressed")
	SettingsStore.shared().override(&"ux_title", false)
