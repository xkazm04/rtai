class_name ShiftHUD01
extends Control
## Painted plates share one coordinate system with mouse picking and projected markers.
const FRAME := Vector2(1280, 800)
const NIGHT := Color("251129")
const INK := Color("0e0b1c")
const PALE := Color("fff3d4")
const AMBER := Color("f6b342")
const MINT := Color("4bfccc")
var book := preload("res://dev/field/shift/casebook.gd").new()
var fittings := preload("res://dev/field/shift/regalia.gd").new()
var state: ShiftCase01
var lens: Camera3D
var scriptbook := preload("res://dev/field/shift/lines.gd").new()
var display := FontVariation.new()
var text := FontVariation.new()
var marks: Array[Vector2] = []
var hovered: int = -1
var pointing: bool = false
var _panel := preload("res://dev/field/shift/dialog.gd").new()
var _ribbon := preload("res://dev/field/shift/ribbon.gd").new()
var _marker := preload("res://dev/field/shift/signs.gd").new()
var _meter := preload("res://dev/field/shift/meter.gd").new()
var _unit: float = 1.
var _origin := Vector2.ZERO


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Palatino Linotype", "Georgia", "Noto Serif"])
	serif.font_weight = 500
	display.base_font = serif
	display.variation_embolden = .3
	var sans := SystemFont.new()
	sans.font_names = PackedStringArray(["Segoe UI", "Noto Sans", "DejaVu Sans"])
	sans.font_weight = 600
	text.base_font = sans
	text.variation_embolden = .14


func sync() -> void:
	_unit = minf(size.x / FRAME.x, size.y / FRAME.y)
	_origin = (size - FRAME * _unit) * .5
	if state.mode == ShiftCase01.Mode.WALK and _unit > .0:
		_marker.place(self)
	queue_redraw()


func local(p: Vector2) -> Vector2:
	return (p - _origin) / maxf(_unit, .001)


func member_at(p: Vector2) -> int:
	for i: int in 3:
		if portrait_box(i).has_point(p):
			return i
	return -1


func site_at(p: Vector2) -> int:
	for i: int in marks.size():
		if (
			state.quay.enabled(i)
			and Rect2(marks[i] - Vector2(70, 23), Vector2(140, 46)).has_point(p)
		):
			return i
	for i: int in marks.size():
		if not state.quay.enabled(i):
			continue
		var world: Vector3 = state.quay.position3(i)
		world += Vector3(2.91, 1.774, -2.) if i == 0 else Vector3(0., 1.16, -1.69)
		if not lens.is_position_behind(world):
			var projected: Vector2 = local(lens.unproject_position(world))
			if p.distance_to(projected) < 61.:
				return i
	return -1


func option(p: Vector2) -> int:
	for i: int in state.choices():
		if row_box(i).has_point(p):
			return i
	return -1


func row_box(i: int) -> Rect2:
	return Rect2(769, 661 + (i - (state.choices() - 1) * .5) * 47., 457, 43)


func portrait_box(i: int) -> Rect2:
	var s: float = 79. if state.mode == ShiftCase01.Mode.TALK else 72.
	return Rect2(Vector2(19, 22 + i * (s + 17.)), Vector2(s, s + 3.))


func _draw() -> void:
	if not state or not lens:
		return
	draw_set_transform(_origin, 0., Vector2.ONE * _unit)
	if state.presenting():
		return
	for i: int in 3:
		var b: Rect2 = portrait_box(i)
		var focus: bool = i == state.leader and state.mode != ShiftCase01.Mode.TALK
		portrait(b, i, focus)
		_ribbon.member(self, i, b)
	_ribbon.receipt(self)
	match state.mode:
		ShiftCase01.Mode.TALK:
			_panel.draw(self)
		ShiftCase01.Mode.WORK:
			_meter.draw(self)
		ShiftCase01.Mode.WALK:
			if book.active:
				book.sheet.draw(self)
			else:
				_marker.draw(self)


func shape(r: Rect2, cut: float) -> PackedVector2Array:
	var p: Vector2 = r.position
	var e: Vector2 = r.end
	var t: float = minf(cut, minf(r.size.x, r.size.y) * .41)
	return PackedVector2Array(
		[
			p + Vector2(t, 0),
			Vector2(e.x - t, p.y),
			Vector2(e.x, p.y + t),
			e - Vector2(0, t),
			e - Vector2(t, 0),
			Vector2(p.x + t, e.y),
			Vector2(p.x, e.y - t),
			p + Vector2(0, t)
		]
	)


func plate(rect: Rect2, c: Color, r: float = 11.) -> void:
	draw_colored_polygon(shape(rect, r), c)


func fade(rect: Rect2, top: Color, bottom: Color, r: float) -> void:
	var path: PackedVector2Array = shape(rect, r)
	var colors := PackedColorArray()
	for p: Vector2 in path:
		@warning_ignore("return_value_discarded")
		colors.append(top.lerp(bottom, (p.y - rect.position.y) / rect.size.y))
	draw_polygon(path, colors)


func portrait(rect: Rect2, who: int, lit: bool) -> void:
	fittings.portrait(self, rect, who, lit)


func jewel(center: Vector2, tint: Color) -> void:
	fittings.lozenge(self, center, 11., tint)


func label(words: String, r: Rect2, pt: int, tone: Color = PALE, fancy: bool = false) -> void:
	var font: Font = display if fancy else text
	var w: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	if w > r.size.x:
		pt = maxi(12, floori(pt * r.size.x / w))
	var base: Vector2 = r.position + Vector2(0, r.size.y * .5 + pt * .34)
	if tone != INK:
		draw_string(
			font, base + Vector2(1, 2), words, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, pt, INK
		)
	draw_string(font, base, words, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, pt, tone)
