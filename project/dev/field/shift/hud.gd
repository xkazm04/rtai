class_name ShiftHUD01
extends Control
## Painted plates share one coordinate system with mouse picking and projected markers.
const FRAME := Vector2(1280, 800)
const NIGHT := Color("251129")
const INK := Color("0e0b1c")
const PALE := Color("fff3d4")
const AMBER := Color("f6b342")
const MINT := Color("4bfccc")
const RIVET: Texture2D = preload("res://dev/field/shift/rivet_faces.png")
const ATLAS: Texture2D = preload("res://dev/field/shift/syndicate.png")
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
	serif.font_names = PackedStringArray(["Georgia", "Cambria", "Noto Serif"])
	serif.font_weight = 700
	display.base_font = serif
	display.variation_embolden = .21
	text.base_font = ThemeDB.fallback_font
	text.variation_embolden = .83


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
	var s: float = 1. if state.mode == ShiftCase01.Mode.TALK else .766
	return Rect2(Vector2(15, 26 + i * 132 * s), Vector2(103, 120) * s)


func _draw() -> void:
	if not state or not lens:
		return
	draw_set_transform(_origin, 0., Vector2.ONE * _unit)
	for i: int in 3:
		var b: Rect2 = portrait_box(i)
		var focus: bool = i == state.leader and state.mode != ShiftCase01.Mode.TALK
		portrait(b, i, focus)
		_ribbon.member(self, i, b)
	_ribbon.receipt(self)
	match state.mode:
		ShiftCase01.Mode.TALK:
			if not state.presenting():
				_panel.draw(self)
		ShiftCase01.Mode.WORK:
			_meter.draw(self)
		ShiftCase01.Mode.WALK:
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
	var p: Rect2 = rect
	p.position.y += 4.
	plate(p.grow(6.), INK, 17.)
	fade(rect.grow(5.), Color("f4ebce"), Color("516485"), 16.)
	plate(rect.grow(2.), Color("152f46"), 14.)
	plate(rect.grow(-1.), MINT if lit else PALE, 13.)
	var path: PackedVector2Array = shape(rect.grow(-4.), 10.)
	var uv := PackedVector2Array()
	for v: Vector2 in path:
		var d: Vector2 = (v - rect.position - Vector2.ONE * 4.) / (rect.size - Vector2.ONE * 8.)
		var card: int = _expression() if who == 0 else who
		var tile := Vector2(card % 2, 1. if card >= 2 else 0.)
		@warning_ignore("return_value_discarded")
		uv.append((tile + d * .984 + Vector2.ONE * .008) * .5)
	draw_polygon(path, PackedColorArray([Color.WHITE]), uv, RIVET if who == 0 else ATLAS)
	if lit:
		plate(Rect2(rect.position.x - 8, rect.position.y + 26, 6, 40), MINT, 3.)


func _expression() -> int:
	if state.page in [ShiftCase01.Page.CLEARED, ShiftCase01.Page.BLOWBACK] or state.freed():
		return 3
	if state.warned or state.page in [ShiftCase01.Page.REFUSAL, ShiftCase01.Page.RETRY]:
		return 1
	return 2 if state.mode == ShiftCase01.Mode.WORK or state.debt else 0


func jewel(center: Vector2, tint: Color) -> void:
	draw_circle(center, 10., INK, true, -1., true)
	draw_circle(center, 7.8, tint, true, -1., true)
	draw_circle(center, 4.4, Color("128581"), true, -1., true)
	draw_circle(center - Vector2(3, 3), 2., PALE, true, -1., true)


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
