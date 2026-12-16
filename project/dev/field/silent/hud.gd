class_name SilentHUD06
extends Control
## Ear gauge, contextual posts and the short-lived dispatch slip.
const FRAME := Vector2(1280, 800)
const NIGHT := Color("0d1633")
const OPAQUE := Color("11284b")
const PAPER := Color("fffbe2")
const MINT := Color("60ffe2")
const BLUE := Color("89def5")
const AMBER := Color("ffbf43")
const WARN := Color("ff6942")
var state: SilentRun06
var lens: Camera3D
var notice: String = ""
var notice_until: int = 0
var markers: Array[Vector2] = []
var face := FontVariation.new()
var _scale: float = 1.
var _corner := Vector2.ZERO
var _meter := preload("res://dev/field/silent/meter.gd").new()
var _tag := preload("res://dev/field/silent/tags.gd").new()
var _slip := preload("res://dev/field/silent/slip.gd").new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.base_font = ThemeDB.fallback_font
	face.variation_embolden = .886


func sync() -> void:
	_scale = maxf(.01, minf(size.x / FRAME.x, size.y / FRAME.y))
	_corner = (size - FRAME * _scale) * .5
	markers.clear()
	for post: SilentMark06 in state.roof.marks:
		var p: Vector2 = project(post.at, 1.176)
		markers.append(p.clamp(Vector2(51., 95.), FRAME - Vector2(51., 109.)))
	queue_redraw()


func report_problem(message: String) -> void:
	notice = message
	notice_until = state.tick + 104


func project(world: Vector2, height: float) -> Vector2:
	return (lens.unproject_position(SilentArt06.world(world, height)) - _corner) / _scale


func pick(pixel: Vector2) -> int:
	var p: Vector2 = (pixel - _corner) / _scale
	for i: int in markers.size():
		var post: SilentMark06 = state.roof.marks[i]
		if post.done or not post.online:
			continue
		var point: Vector2 = project(post.at, .0)
		var top: Vector2 = project(post.at + Vector2(0., -.765), 2.62)
		var body := Geometry2D.get_closest_point_to_segment(p, point, top)
		if p.distance_to(body) < 54. or p.distance_to(markers[i]) < 34.:
			return i
	return -1


func _draw() -> void:
	if not state or not lens:
		return
	draw_set_transform(_corner, 0., Vector2.ONE * _scale)
	_meter.draw(self)
	if state.tick >= 83 or state.survey or state.watch.visible or state.tick < notice_until:
		if state.recall.focus() < .15 or state.runner.speed > .1 or state.survey:
			_tag.draw(self)
		_slip.draw(self)


func plate(box: Rect2, colour: Color, cut: float = 11.) -> void:
	var p: Vector2 = box.position
	var q: Vector2 = box.end
	var d: float = minf(cut, minf(box.size.x, box.size.y) * .45)
	draw_colored_polygon(
		PackedVector2Array(
			[
				p + Vector2(d, 0.),
				Vector2(q.x - d, p.y),
				Vector2(q.x, p.y + d),
				q - Vector2(0., d),
				q - Vector2(d, 0.),
				Vector2(p.x + d, q.y),
				Vector2(p.x, q.y - d),
				p + Vector2(0., d)
			]
		),
		colour
	)


func badge(r: Rect2, tint: Color) -> void:
	plate(r.grow(4.), Color(NIGHT, .86), 15.)
	plate(r.grow(1.7), tint, 12.)
	plate(r, Color(NIGHT, .958), 11.)


func label(copy: String, r: Rect2, pt: int, colour: Color = PAPER) -> void:
	var w: float = face.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	if w > r.size.x:
		pt = maxi(12, floori(pt * r.size.x / w))
	var base := r.position + Vector2(.0, r.size.y * .5 + pt * .35)
	draw_string(
		face, base + Vector2(1., 2.), copy, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, pt, NIGHT
	)
	draw_string(face, base, copy, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, pt, colour)
