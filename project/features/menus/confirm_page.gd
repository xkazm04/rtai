class_name ConfirmPage
extends MenuPage
## A yes / no question (UX-01). The focus starts on No, and ui_cancel answers No, so a stray
## press never quits or overwrites anything.

signal answered(yes: bool)

var yes_button: Button
var no_button: Button


func _init(question: String, yes_text: String = "", no_text: String = "") -> void:
	super(&"confirm")
	var q: Label = UiTheme.label(question, UiTheme.HEADING_PX)
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(q)
	no_button = add_button(no_text if no_text != "" else Loc.t(&"MENU__NO"), _answer.bind(false))
	yes_button = add_button(yes_text if yes_text != "" else Loc.t(&"MENU__YES"), _answer.bind(true))


func first_focus() -> Control:
	return no_button


func cancel() -> void:
	_answer(false)


func _answer(yes: bool) -> void:
	if stack != null:
		stack.pop()
	answered.emit(yes)
