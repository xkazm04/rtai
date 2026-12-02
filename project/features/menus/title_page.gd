class_name TitlePage
extends MenuPage
## The campaign title on the menu shell (UX-10, setting ux_title; off = the code-drawn card). The
## Continue row names the save (quest, beat, playtime from meta.json, SAV-08); New game asks
## first when a save exists (it overwrites the autosave rotation); Options; Quit. Debug and
## devtools builds add Test mode (the n36 test menu; the host opens it behind the same guard).

signal new_game_pressed
signal continue_pressed
signal options_pressed
signal quit_pressed
signal test_mode_pressed

var new_game_button: Button
var continue_button: Button = null


## `meta`: Save.read_meta() ({} = no save); `dev`: a debug or devtools build.
func _init(meta: Dictionary = {}, dev: bool = false) -> void:
	super(&"title")
	@warning_ignore_start("return_value_discarded")
	add_title(Loc.t(&"SLICE__TITLE"))
	if not meta.is_empty():
		continue_button = add_button(continue_text(meta), continue_pressed.emit)
	new_game_button = add_button(Loc.t(&"MENU__NEW_GAME"), _new_game.bind(not meta.is_empty()))
	add_button(Loc.t(&"MENU__OPTIONS"), options_pressed.emit)
	if dev:
		add_button(Loc.t(&"MENU__TEST_MODE"), test_mode_pressed.emit)
	add_button(Loc.t(&"SLICE__QUIT"), _ask_quit)
	@warning_ignore_restore("return_value_discarded")
	column.add_child(FooterHints.new())


func first_focus() -> Control:
	return continue_button if continue_button != null else new_game_button


## The title is the bottom page: ui_cancel asks to quit instead of popping it.
func cancel() -> void:
	_ask_quit()


## "Continue: Collect Call, b3-toner-room, 12 min".
static func continue_text(meta: Dictionary) -> String:
	var secs: float = meta.get("playtime_s", 0.0)
	var args: Dictionary = {
		"quest": str(meta.get("quest", "")).replace("-", " ").capitalize(),
		"beat": str(meta.get("beat", meta.get("point", ""))),
		"minutes": roundi(secs / 60.0),
	}
	return Loc.t(&"MENU__CONTINUE_AT", args)


func _new_game(has_save: bool) -> void:
	if not has_save or stack == null:
		new_game_pressed.emit()
		return
	var ask: ConfirmPage = ConfirmPage.new(Loc.t(&"MENU__NEW_GAME_ASK"))
	@warning_ignore("return_value_discarded")
	ask.answered.connect(_new_game_if)
	stack.push(ask)


func _new_game_if(yes: bool) -> void:
	if yes:
		new_game_pressed.emit()


func _ask_quit() -> void:
	if stack == null:
		quit_pressed.emit()
		return
	var ask: ConfirmPage = ConfirmPage.new(Loc.t(&"MENU__QUIT_ASK"))
	@warning_ignore("return_value_discarded")
	ask.answered.connect(_quit_if)
	stack.push(ask)


func _quit_if(yes: bool) -> void:
	if yes:
		quit_pressed.emit()
