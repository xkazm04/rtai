class_name Quest1TitleShell
extends RefCounted
## UX-10: the campaign title on the menu shell (setting ux_title; off = Quest1Card's own title,
## the before). TitlePage's rows map onto the card's signals, so Quest1Game and NewGamePath are
## untouched: New game = start_pressed (and `card.start_button` is the New game button, which the
## tests and films press), Continue = continue_pressed, Quit = quit_pressed. Options opens the
## generated OptionsPage; Test mode (debug and devtools builds) opens the n36 test menu.


## Shows the title page on `card`'s stack; false when the shell is off (the card draws).
static func show(card: Quest1Card, can_continue: bool) -> bool:
	if not SettingsStore.shared().b(&"ux_title") or card.stack == null:
		return false
	card.hide_all()
	var meta: Dictionary = Save.read_meta() if can_continue else {}
	if can_continue and meta.is_empty():
		meta = {"point": "?"}
	var page: TitlePage = TitlePage.new(meta, Game.is_dev_build())
	card.start_button = page.new_game_button
	@warning_ignore_start("return_value_discarded")
	page.new_game_pressed.connect(card.start_pressed.emit)
	page.continue_pressed.connect(card.continue_pressed.emit)
	page.quit_pressed.connect(card.quit_pressed.emit)
	page.options_pressed.connect(_options.bind(card.stack))
	page.test_mode_pressed.connect(_test_mode.bind(card))
	@warning_ignore_restore("return_value_discarded")
	card.stack.push(page)
	return true


static func _options(stack: MenuStack) -> void:
	stack.push(OptionsPage.new(SettingsStore.shared(), DeviceProfile.shared().is_handheld()))


## The test menu, in a debug or devtools build only (release exports drop res://dev).
static func _test_mode(card: Quest1Card) -> void:
	if OS.is_debug_build() or OS.has_feature("devtools"):
		var menu: String = "res://dev/test_menu/test_menu.tscn"
		card.get_tree().change_scene_to_file.call_deferred(menu)
