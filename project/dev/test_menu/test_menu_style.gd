class_name TestMenuStyle
extends RefCounted
## n36 test menu (dev only): the menu's plates, buttons and the settings card. Ink plates with
## cream type; the focused or hovered choice inverts to cream with ink type (no danger colour
## on a menu: vermilion stays danger and the collar).

const PAD: int = 18


static func plate(fill: Color = Color(Ink.INK, 0.92)) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_content_margin_all(PAD)
	sb.set_corner_radius_all(2)
	return sb


static func label(text: String, size_px: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override(&"font_size", size_px)
	l.add_theme_color_override(&"font_color", color)
	return l


## A big mode choice: its name, then a one-line hint under it.
static func mode_button(title: String, hint: String) -> Button:
	var b: Button = Button.new()
	b.text = "%s\n%s" % [title, hint]
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(394, 74)
	b.add_theme_font_size_override(&"font_size", 22)
	_skin(b, 1.0)
	return b


static func small_button(text: String) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 40)
	b.add_theme_font_size_override(&"font_size", 18)
	_skin(b, 0.6)
	return b


static func _skin(b: Button, weight: float) -> void:
	var idle: StyleBoxFlat = plate(Color(Ink.CREAM, 0.06 * weight))
	idle.border_color = Color(Ink.CREAM, 0.35)
	idle.set_border_width_all(1)
	var lit: StyleBoxFlat = plate(Ink.CREAM)
	for box: StyleBoxFlat in [idle, lit]:
		box.content_margin_top = 6.
		box.content_margin_bottom = 6.
	for state: StringName in [&"normal", &"disabled"]:
		b.add_theme_stylebox_override(state, idle)
	for state: StringName in [&"hover", &"focus", &"pressed", &"hover_pressed"]:
		b.add_theme_stylebox_override(state, lit)
	b.add_theme_color_override(&"font_color", Ink.CREAM)
	for state: StringName in [
		&"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color"
	]:
		b.add_theme_color_override(state, Ink.INK)
	b.focus_mode = Control.FOCUS_ALL


## The settings card: the quest's settings panel over the shared settings, and Back.
static func settings_card(on_back: Callable) -> PanelContainer:
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override(&"panel", plate(Ink.CREAM))
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override(&"separation", 14)
	card.add_child(column)
	column.add_child(label(TranslationServer.translate(&"MENU__SETTINGS"), 30, Ink.INK))
	column.add_child(Quest1SettingsPanel.new(PlayerSettings.shared(), PlayerSettings.PATH))
	var back: Button = Button.new()
	back.text = TranslationServer.translate(&"MENU__BACK")
	back.add_theme_font_size_override(&"font_size", 20)
	@warning_ignore("return_value_discarded")
	back.pressed.connect(on_back)
	column.add_child(back)
	card.hide()
	return card


## The digit a number-row or keypad key names (-1: none), read from its key name.
static func digit_of(key: InputEventKey) -> int:
	var name: String = OS.get_keycode_string(key.physical_keycode).trim_prefix("Kp ")
	return name.to_int() if name.length() == 1 and name.is_valid_int() else -1
