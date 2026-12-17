class_name SilentHUD06
extends Control
## A printed dispatch page surrounds the deck. Input shares the projected picks.
const FRAME := Vector2(1280, 800)
const NIGHT := Color("0a0a11")
const OPAQUE := Color("292832")
const PAPER := Color("fff7e6")
const MINT := Color("5bfde2")
const BLUE := Color("c8e8ec")
const AMBER := Color("fde9c8")
const WARN := Color("ff413e")
var state: SilentRun06
var lens: Camera3D
var notice: String = ""
var notice_until: int = 0
var markers: Array[Vector2] = []
var face := FontVariation.new()
var slot: int = -1
var target: int = -1
var cursor := Vector2.INF
var aiming: bool
var quick: bool
var moving: bool = true
var _scale: float = 1.
var _corner := Vector2.ZERO
var _hero := TextureRect.new()
var _pen := preload("res://dev/field/silent/lettering.gd").new()
var _burst := preload("res://dev/field/silent/burst.gd").new()
var _plan := preload("res://dev/field/silent/plan.gd").new()
var _forecast := preload("res://dev/field/silent/future.gd").new()
var _meter := preload("res://dev/field/silent/meter.gd").new()
var _tag := preload("res://dev/field/silent/tags.gd").new()
var _slip := preload("res://dev/field/silent/slip.gd").new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.base_font = ThemeDB.fallback_font
	face.variation_embolden = .951
	face.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-.096, 1.), Vector2.ZERO)
	_hero.texture = preload("res://features/hud/art/portraits/rivet.png")
	_hero.material = ShaderMaterial.new()
	(_hero.material as ShaderMaterial).shader = preload("res://dev/field/silent/cameo.gdshader")
	_hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hero)


func sync() -> void:
	_scale = maxf(.01, minf(size.x / FRAME.x, size.y / FRAME.y))
	_corner = (size - FRAME * _scale) * .5
	_hero.position = _corner + Vector2(18., 664.) * _scale
	_hero.size = Vector2(98., 114.) * _scale
	_hero.visible = not cut()
	markers.clear()
	for post: SilentMark06 in state.roof.marks:
		var p: Vector2 = project(post.at, 1.176)
		markers.append(p.clamp(Vector2(54., 115.), FRAME - Vector2(54., 195.)))
	queue_redraw()


func report_problem(message: String) -> void:
	notice = message
	notice_until = state.tick + 104


func project(world: Vector2, height: float) -> Vector2:
	return (lens.unproject_position(SilentArt06.world(world, height)) - _corner) / _scale


func floor_point(p: Vector2) -> Vector2:
	var eye: Vector3 = lens.project_ray_origin(p)
	var dir: Vector3 = lens.project_ray_normal(p)
	if dir.y > -.017:
		return Vector2.INF
	var dest: Vector3 = eye - dir * (eye.y / dir.y)
	return Vector2(dest.x, dest.z)


func action_box(i: int) -> Rect2:
	return Rect2(329. + i * 187., 694., 177., 83.)


func action_at(pixel: Vector2) -> int:
	var p: Vector2 = (pixel - _corner) / _scale
	for i: int in 5:
		if action_box(i).grow(4.).has_point(p):
			return i
	return -1


func guard_at(pixel: Vector2) -> int:
	var p: Vector2 = (pixel - _corner) / _scale
	var selected: int = -1
	var d2: float = 39. * 39.
	for i: int in state.watch.guards.size():
		var g: SilentWarden06 = state.watch.guards[i]
		if g.scrapped:
			continue
		var point := project(g.at, .35)
		var top := project(g.at, 2.933)
		var closest := Geometry2D.get_closest_point_to_segment(p, point, top)
		var gap: float = p.distance_squared_to(closest)
		if gap <= d2:
			selected = i
			d2 = gap
	return selected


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


func cut() -> bool:
	var c: SilentRecall06 = state.recall
	return (
		state.orders.shot.active()
		or (moving and c.focus() > .15 and state.runner.speed < .1 and not state.survey)
	)


func _draw() -> void:
	if not state or not lens:
		return
	draw_set_transform(_corner, 0., Vector2.ONE * _scale)
	if cut():
		_burst.draw(self)
		return
	_forecast.draw(self)
	_tag.draw(self)
	_plan.draw(self)
	_meter.draw(self)
	_slip.draw(self)


func plate(box: Rect2, colour: Color, cut_px: float = 11.) -> void:
	var p: Vector2 = box.position
	var q: Vector2 = box.end
	var d: float = minf(cut_px, minf(box.size.x, box.size.y) * .43)
	draw_colored_polygon(
		PackedVector2Array(
			[
				p + Vector2(d, 1.1),
				Vector2(q.x, p.y - .71),
				q - Vector2(d, .0),
				Vector2(p.x, q.y + .68)
			]
		),
		colour
	)


func badge(r: Rect2, tint: Color) -> void:
	plate(r.grow(5.), NIGHT, 13.)
	plate(r.grow(2.4), tint, 11.)
	plate(r, NIGHT, 10.)


func title(copy: String, box: Rect2, height: int, ink: Color = PAPER) -> void:
	_pen.draw(self, copy, box, height, ink)


func label(copy: String, r: Rect2, pt: int, colour: Color = PAPER) -> void:
	var w: float = face.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	if w > r.size.x:
		pt = maxi(12, floori(pt * r.size.x / w))
	var base := r.position + Vector2(.0, r.size.y * .5 + pt * .35)
	draw_string(face, base, copy, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, pt, colour)


func note(p: Vector2, extent: Vector2, gap: float) -> Rect2:
	var choice := Rect2()
	var best: float = INF
	var x: float = gap + extent.x * .5
	var y: float = gap + extent.y * .5
	for offset: Vector2 in [Vector2(x, .0), Vector2(-x, .0), Vector2(.0, -y), Vector2(.0, y)]:
		var start: Vector2 = p + offset - extent * .5
		var r := Rect2(start.clamp(Vector2(24., 138.), Vector2(1256., 606.) - extent), extent)
		var cost: float = start.distance_to(r.position)
		cost += 689. if r.grow(33.).has_point(p) else .0
		cost += 433. if r.grow(46.).has_point(project(state.runner.at, 1.16)) else .0
		for g: SilentWarden06 in state.watch.guards:
			if not g.scrapped and r.grow(43.).has_point(project(g.at, 1.43)):
				cost += 347.
		if cost < best:
			best = cost
			choice = r
	return choice
