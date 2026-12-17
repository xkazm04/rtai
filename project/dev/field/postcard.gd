extends RefCounted
## A small, in-engine still for each dispatch. Button copy is accessible outside the art.
const Roster = preload("res://dev/field/roster.gd")
const INK: Color = Color("10192f")
const SKY: Color = Color("2775d9")
const GOLD: Color = Color("ffc53b")


static func decorate(b: Button, id: String) -> void:
	b.custom_minimum_size = Vector2(232, 183)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override(&"font_size", 15)
	for state: StringName in [&"normal", &"focus", &"hover", &"pressed", &"hover_pressed"]:
		var light: bool = state != &"normal"
		var plate: StyleBoxFlat = TestMenuStyle.plate(GOLD if light else Color("203861"))
		plate.border_color = GOLD if light else SKY
		plate.set_border_width_all(2)
		plate.set_corner_radius_all(8)
		plate.content_margin_top = 124
		plate.content_margin_bottom = 6
		plate.content_margin_left = 15
		b.add_theme_stylebox_override(state, plate)
		if light:
			b.add_theme_color_override("font_" + state + "_color", INK)
	var path: String = "res://dev/field/cards/%s.jpg" % Roster.FOLDERS[id]
	if id == "08":
		path = "res://dev/field/dock/quay.png"
	if ResourceLoader.exists(path):
		var pic := TextureRect.new()
		pic.texture = load(path) as Texture2D
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(pic)
		pic.set_anchors_preset(Control.PRESET_TOP_WIDE)
		pic.offset_left = 6.
		pic.offset_top = 6.
		pic.offset_right = -6.
		pic.offset_bottom = 120.


static func stamp(b: Button, caption: String) -> void:
	var tag := PanelContainer.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tag)
	var plate: StyleBoxFlat = TestMenuStyle.plate(Color("106557"))
	plate.set_corner_radius_all(4)
	plate.content_margin_top = 4
	plate.content_margin_bottom = 4
	plate.content_margin_left = 10
	plate.content_margin_right = 10
	tag.add_theme_stylebox_override(&"panel", plate)
	var label: Label = TestMenuStyle.label(caption, 16, Color.WHITE)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(label)
	tag.position = Vector2(12., 12.)


static func backdrop(parent: Control) -> void:
	var path: String = "res://dev/field/minutes/office.png"
	if not ResourceLoader.exists(path):
		return
	var pic := TextureRect.new()
	pic.texture = load(path) as Texture2D
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.modulate = Color(.4, .55, .72, .28)
	parent.add_child(pic)
	parent.move_child(pic, 0)
	pic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
