class_name UiTheme
extends RefCounted
## The one menu theme (UX-01), built in code from the palette tokens: an ink plate with paper
## text at rest; focus or hover turns it into a paper plate with ink text and a 3 px ink border
## on every device (n36 testmenu M1: vermilion stays danger-only, never a menu colour). Sizes:
## title 40, heading 28, row 20, small 16; nothing under 16 px (the Deck floor, UX-15).

const INK: Color = Color("#17131B")
const PAPER: Color = Color("#F2E8D5")
const INK_2: Color = Color(0.17, 0.15, 0.19, 0.96)
const WASH: Color = Color(0.090, 0.075, 0.106, 0.72)
const DANGER: Color = Color("#E8502A")
const TITLE_PX: int = 40
const HEADING_PX: int = 28
const ROW_PX: int = 20
const SMALL_PX: int = 16
const BORDER_PX: int = 3
const PAD_PX: int = 14

static var _shared: Theme = null


static func shared() -> Theme:
	if _shared == null:
		_shared = build()
	return _shared


static func build() -> Theme:
	var t: Theme = Theme.new()
	t.default_font_size = ROW_PX
	for kind: StringName in [&"Button", &"CheckButton", &"OptionButton"]:
		_button(t, kind)
	t.set_stylebox(&"panel", &"PanelContainer", plate(INK_2))
	t.set_stylebox(&"panel", &"Panel", plate(INK_2))
	t.set_color(&"font_color", &"Label", PAPER)
	t.set_font_size(&"font_size", &"Label", ROW_PX)
	t.set_stylebox(&"slider", &"HSlider", plate(Color(PAPER, 0.25), 2))
	t.set_stylebox(&"grabber_area", &"HSlider", plate(PAPER, 2))
	t.set_stylebox(&"grabber_area_highlight", &"HSlider", plate(PAPER, 2))
	t.set_stylebox(&"tab_selected", &"TabBar", plate(PAPER))
	t.set_stylebox(&"tab_unselected", &"TabBar", plate(INK_2))
	t.set_stylebox(&"tab_focus", &"TabBar", _focus_ring())
	t.set_color(&"font_selected_color", &"TabBar", INK)
	t.set_color(&"font_unselected_color", &"TabBar", PAPER)
	t.set_font_size(&"font_size", &"TabBar", ROW_PX)
	t.set_stylebox(&"panel", &"ScrollContainer", StyleBoxEmpty.new())
	return t


## A flat plate of `fill` with the standard padding.
static func plate(fill: Color, pad: int = PAD_PX) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_content_margin_all(pad)
	sb.set_corner_radius_all(2)
	return sb


static func _button(t: Theme, kind: StringName) -> void:
	var idle: StyleBoxFlat = plate(Color(INK, 0.9))
	idle.border_color = Color(PAPER, 0.35)
	idle.set_border_width_all(1)
	var lit: StyleBoxFlat = plate(PAPER)
	lit.border_color = INK
	lit.set_border_width_all(BORDER_PX)
	for state: StringName in [&"normal", &"disabled"]:
		t.set_stylebox(state, kind, idle)
	for state: StringName in [&"hover", &"focus", &"pressed", &"hover_pressed"]:
		t.set_stylebox(state, kind, lit)
	t.set_color(&"font_color", kind, PAPER)
	t.set_color(&"font_disabled_color", kind, Color(PAPER, 0.4))
	for state: StringName in [
		&"font_hover_color", &"font_focus_color", &"font_pressed_color", &"font_hover_pressed_color"
	]:
		t.set_color(state, kind, INK)
	t.set_font_size(&"font_size", kind, ROW_PX)


static func _focus_ring() -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = INK
	sb.set_border_width_all(BORDER_PX)
	return sb


## Every font size the theme sets (tests hold them to the 16 px floor).
static func font_sizes(t: Theme) -> Array[int]:
	var out: Array[int] = [t.default_font_size]
	for kind: StringName in t.get_font_size_type_list():
		for name: StringName in t.get_font_size_list(kind):
			out.append(t.get_font_size(name, kind))
	return out


## A warning banner (02's boss intel): an ink plate with a danger edge on the left (vermilion is
## danger-only, and a boss wave is the danger), paper text.
static func banner_box() -> StyleBoxFlat:
	var sb: StyleBoxFlat = plate(Color(INK, 0.94), PAD_PX)
	sb.border_color = DANGER
	sb.border_width_left = 6
	sb.content_margin_left = PAD_PX + 6
	return sb


## A label in the theme's paper at `size_px`.
static func label(text: String, size_px: int = ROW_PX, color: Color = PAPER) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override(&"font_size", maxi(size_px, SMALL_PX))
	l.add_theme_color_override(&"font_color", color)
	return l
