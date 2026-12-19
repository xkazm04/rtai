extends CanvasLayer
## Dispatch board, pause and result cards. The card remains operable with a pad.
signal select(id: String)
signal resume
signal back

const COLUMNS: int = 5
const Card = preload("res://dev/field/postcard.gd")
const Roster = preload("res://dev/field/roster.gd")
const INK: Color = Color("10192f")
const SLATE: Color = Color("20345b")
const SKY: Color = Color("1f59a4")
const PAPER: Color = Color("fff7e2")
const MINT: Color = Color("75fbd4")
const GOLD: Color = Color("ffc53b")

var _shade: ColorRect
var _panel: VBoxContainer
var _focus: Button
var _language: Button
var _board_open: bool = false
var _can_resume: bool = false
var _session := Roster.new()


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()


func close() -> void:
	if _shade:
		remove_child(_shade)
		_shade.queue_free()
		_shade = null
	_focus = null
	_can_resume = false
	hide()


func _sheet(tint: Color) -> void:
	close()
	_shade = ColorRect.new()
	add_child(_shade)
	_shade.color = tint
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	_shade.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = VBoxContainer.new()
	center.add_child(_panel)
	_panel.add_theme_constant_override(&"separation", 13)
	show()


func _label(key: StringName, px: int, color: Color) -> void:
	_panel.add_child(TestMenuStyle.label(tr(key), px, color))


func roster(previous: String) -> void:
	_sheet(INK)
	Card.backdrop(_shade)
	_board_open = true
	_label(&"FIELD__BRAND", 18, GOLD)
	_label(&"FIELD__JOBS", 43, PAPER)
	var strip := ColorRect.new()
	strip.custom_minimum_size = Vector2(0, 3)
	strip.color = MINT
	_panel.add_child(strip)
	var grid := GridContainer.new()
	_panel.add_child(grid)
	grid.columns = COLUMNS
	grid.add_theme_constant_override(&"h_separation", 12)
	grid.add_theme_constant_override(&"v_separation", 12)
	for id: String in Roster.FOLDERS:
		if not Roster.available(id):
			continue
		var copy: String = "%s     %s\n%s" % [id, Roster.title(id), Roster.genre(id)]
		var b: Button = _button(grid, copy, _pick.bind(id))
		Card.decorate(b, id)
		if _session.cleared.has(id):
			Card.stamp(b, tr(&"FIELD__CLEARED"))
		if not _focus or id == previous:
			_focus = b
	var footer := HBoxContainer.new()
	_panel.add_child(footer)
	_language = _button(footer, _wording(), _toggle_language)
	@warning_ignore("return_value_discarded")
	_button(footer, tr(&"DELIVERY__QUIT"), _exit)
	_focus_current.call_deferred()


## A caller can replace the sheet before the deferred focus request runs.
func _focus_current() -> void:
	if is_inside_tree() and is_instance_valid(_focus) and _focus.is_inside_tree():
		_focus.grab_focus()


func _pick(id: String) -> void:
	select.emit(id)


func pause(id: String, result: StringName, interactive: bool = true) -> void:
	_sheet(Color(INK, .88))
	_board_open = false
	_can_resume = result.is_empty()
	_panel.add_child(TestMenuStyle.label(Roster.title(id), 25, GOLD))
	if _can_resume:
		_label(&"DELIVERY__PAUSE", 38, PAPER)
		_focus = _button(_panel, tr(&"DELIVERY__RESUME"), _continue)
	elif interactive and result == &"win":
		var next: String = _session.complete(id)
		_label(&"FIELD__ALL" if next.is_empty() else &"FIELD__SUCCESS", 38, PAPER)
		if not next.is_empty():
			var copy: String = tr(&"FIELD__NEXT").format({"job": Roster.title(next)})
			_focus = _button(_panel, copy, _pick.bind(next))
	else:
		_label(&"FIELD__SUCCESS" if result == &"win" else _loss(id), 38, PAPER)
	var retry: Button = _button(_panel, tr(&"DELIVERY__RESTART"), _pick.bind(id))
	@warning_ignore("return_value_discarded")
	_button(_panel, tr(&"FIELD__BACK"), _board)
	if _can_resume:
		_language = _button(_panel, _wording(), _toggle_language)
	if not _focus:
		_focus = retry
	_focus_current.call_deferred()


func _loss(id: String) -> StringName:
	match id:
		"01":
			return &"FIELD__FAIL_01"
		"04":
			return &"FIELD__FAIL_04"
		"07":
			return &"FIELD__FAIL_07"
		"08":
			return &"FIELD__FAIL_08"
		"10":
			return &"FIELD__FAIL_10"
	return &"FIELD__FAIL"


func _button(container: Control, copy: String, action: Callable) -> Button:
	var button: Button = TestMenuStyle.small_button(copy)
	container.add_child(button)
	button.custom_minimum_size = Vector2(320, 52)
	var normal: StyleBoxFlat = TestMenuStyle.plate(SLATE)
	normal.set_corner_radius_all(8)
	normal.border_width_left = 4
	normal.border_color = SKY
	button.add_theme_stylebox_override(&"normal", normal)
	button.add_theme_color_override(&"font_color", PAPER)
	@warning_ignore("return_value_discarded")
	button.pressed.connect(action)
	return button


func _continue() -> void:
	resume.emit()


func _board() -> void:
	back.emit()


func _exit() -> void:
	TestModeLaunch.back_to_menu(get_tree())


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed(&"pause"):
		return
	get_viewport().set_input_as_handled()
	if _can_resume:
		_continue()
	elif not _board_open:
		_board()
	else:
		_exit()


func _wording() -> String:
	return tr(&"FIELD__RAW") if Loc.joke else tr(&"FIELD__MILD")


func _toggle_language() -> void:
	Loc.joke = not Loc.joke
	_language.text = _wording()
