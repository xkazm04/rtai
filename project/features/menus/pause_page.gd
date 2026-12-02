class_name PausePage
extends MenuPage
## The pause menu (UX-02): Resume, Restart, Options, the mode's own extra rows (the range's dummy
## turns, UX-11), leave (back to the test menu or the title) and Quit game. The host wires each
## signal; leave and quit ask first. ui_cancel (Esc, pad B) resumes.

signal resume_pressed
signal restart_pressed
signal options_pressed
signal leave_pressed
signal quit_pressed

var resume_button: Button


## `leave_text` names where leave goes ("" hides the row); `extra` rows are [text, Callable];
## `restart` false hides Restart (a mode with nothing to restart from).
func _init(leave_text: String = "", extra: Array = [], restart: bool = true) -> void:
	super(&"pause")
	@warning_ignore_start("return_value_discarded")
	add_title(Loc.t(&"MENU__PAUSED"))
	resume_button = add_button(Loc.t(&"MENU__RESUME"), resume_pressed.emit)
	if restart:
		add_button(Loc.t(&"MENU__RESTART"), restart_pressed.emit)
	add_button(Loc.t(&"MENU__OPTIONS"), options_pressed.emit)
	for row: Array in extra:
		var cb: Callable = row[1]
		add_button(str(row[0]), cb)
	if leave_text != "":
		add_button(leave_text, _ask.bind(Loc.t(&"MENU__LEAVE_ASK"), leave_pressed))
	add_button(Loc.t(&"MENU__QUIT_GAME"), _ask.bind(Loc.t(&"MENU__QUIT_ASK"), quit_pressed))
	column.add_child(FooterHints.new())
	@warning_ignore_restore("return_value_discarded")


func first_focus() -> Control:
	return resume_button


func cancel() -> void:
	resume_pressed.emit()


func _ask(question: String, on_yes: Signal) -> void:
	var ask: ConfirmPage = ConfirmPage.new(question)
	@warning_ignore("return_value_discarded")
	ask.answered.connect(_on_answer.bind(on_yes))
	if stack != null:
		stack.push(ask)


func _on_answer(yes: bool, on_yes: Signal) -> void:
	if yes:
		on_yes.emit()
