extends MeshInstance3D
## A single transparent ground pass. The patrol sectors trace the same freight
## footprints as sight. The mint beads follow the actual order round corners.
const TEAL := Color(.0, 1., .857, .98)
const SHADE := Color(.008, .015, .047, .294)
const BRASS := Color(.971, .008, .016, 1.)
const VERMILION := Color(.655, .0, .005, 1.)
var _wax := ImmediateMesh.new()
var _path := PackedVector2Array()
var _last := Vector2.INF
var _post: Vector2 = Vector2.INF


func _ready() -> void:
	mesh = _wax
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://dev/field/silent/wax.gdshader")
	material_override = ink
	custom_aabb = AABB(Vector3(-12., -.117, -16.), Vector3(28., 1.4, 28.))


func sync(s: SilentRun06, preview: bool = false) -> void:
	_wax.clear_surfaces()
	if s.orders.shot.active() or (s.recall.focus() > .15 and s.runner.speed < .1 and not s.survey):
		return
	_wax.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for unit: SilentWarden06 in s.watch.guards:
		if unit.scrapped:
			continue
		_cone(s, unit)
		_circle(unit.at, .491, SHADE, 12)
		_ring(unit.at, .496, .044, Color(BRASS, .834))
	if s.watch.dispatch.shared_for > 0:
		_relay(s.watch.dispatch)
	_circle(s.runner.at, .646, SHADE, 18)
	if s.operating >= 0:
		_ring(s.runner.at, .911, .051, TEAL)
	elif not preview:
		_trail(s)
	if s.watch.echo_age > 0:
		var t: float = s.watch.echo_age / 102.
		_ring(s.watch.echo, .63 + 2.037 * (1. - t), .043, Color(TEAL, t))
		_ring(s.watch.echo, .355 + .376 * sin(t * 4.), .049, Color(TEAL, t))
	if s.runner.loud or s.watch.danger > 0:
		var n: float = (s.tick % 44) / 44.
		var tone: Color = VERMILION if s.watch.danger > 0 else BRASS
		_ring(s.runner.at, .761 + 1.201 * n, .041, Color(tone, 1. - n))
	_wax.surface_end()


func _cone(s: SilentRun06, unit: SilentWarden06) -> void:
	var reach: float = unit.length_now(s.watch.disabled > 0)
	var base: Color = BRASS if s.watch.disabled == 0 else Color(.269, .667, .974)
	var border: Color = base.lerp(VERMILION, smoothstep(.094, .683, unit.certainty))
	var paint := Color(border, .231 + .197 * unit.certainty)
	var before: Vector2
	var p: Vector2 = unit.at
	for i: int in 35:
		var dir := Vector2.from_angle(unit.bearing + unit.ARC * (i / 17. - 1.))
		var limit: float = s.roof.distance(p, dir, reach, .012)
		limit = minf(limit, _edge(p.x, dir.x, -10.07, 13.933))
		limit = minf(limit, _edge(p.y, dir.y, -14.26, 10.104))
		var next := p + dir * limit
		if i > 0:
			_tri(p, before, next, paint)
			_line(before, next, .079, Color(border, .986))
		if i == 0 or i == 34:
			_line(p, next, .091, border)
		before = next


func _edge(p: float, v: float, a: float, b: float) -> float:
	if absf(v) < .00001:
		return 30.
	return ((b if v > 0. else a) - p) / v


func _trail(s: SilentRun06) -> void:
	var m: SilentMotion06 = s.runner
	var guide: PackedVector2Array = m.route
	if guide.is_empty():
		var final: Vector2 = s.roof.marks[s.objective()].at
		if m.at.distance_to(_last) > 1.21 or final != _post:
			_post = final
			_last = m.at
			_path = s.roof.path(m.at, _post)
			if s.sector == 0 and m.travelled < .45:
				_path = PackedVector2Array(
					[
						Vector2(7.23, 6.392),
						Vector2(7.93, 5.63),
						Vector2(8.164, .862),
						Vector2(8.53, -3.962),
						Vector2(7.864, -5.474),
						Vector2(8.217, -6.43),
						Vector2(9.615, -7.677),
						_post
					]
				)
		guide = _path
	if guide.is_empty():
		return
	var current: Vector2 = m.at
	var gap: float = maxf(.0, .516 - fposmod(m.travelled, .393))
	for next: Vector2 in guide:
		var dir: Vector2 = current.direction_to(next)
		var total: float = current.distance_to(next)
		while gap < total:
			var p := current + dir * gap
			if p.distance_to(m.at) > .69 and p.distance_to(guide[-1]) > .415:
				_circle(p, .087, TEAL, 9)
			gap += .393
		gap -= total
		current = next
	_arrow(guide[-1], guide[-2] if guide.size() > 1 else m.at)


func _arrow(p: Vector2, previous: Vector2) -> void:
	var fwd: Vector2 = previous.direction_to(p)
	var left: Vector2 = fwd.orthogonal() * .292
	var base: Vector2 = p - fwd * .238
	_tri(p + fwd * .281, base + left, base - left, TEAL)


func _circle(p: Vector2, r: float, tone: Color, n: int) -> void:
	var a := p + Vector2.RIGHT * r
	for i: int in range(1, n + 1):
		var b := p + Vector2.from_angle(i * TAU / n) * r * Vector2(1., 1.386 if n == 9 else 1.)
		_tri(p, a, b, tone)
		a = b


func _ring(p: Vector2, r: float, w: float, tone: Color) -> void:
	var a := p + Vector2.RIGHT * r
	for i: int in range(1, 37):
		var b := p + Vector2.from_angle(i * TAU / 36.) * r
		_line(a, b, w, tone)
		a = b


func _line(a: Vector2, b: Vector2, width: float, tone: Color) -> void:
	var d: Vector2 = a.direction_to(b).orthogonal() * width * .5
	_tri(a - d, b - d, b + d, tone)
	_tri(a - d, b + d, a + d, tone)


func _tri(a: Vector2, b: Vector2, c: Vector2, tone: Color) -> void:
	_wax.surface_set_color(tone)
	_wax.surface_add_vertex(Vector3(a.x, .034, a.y))
	_wax.surface_add_vertex(Vector3(b.x, .034, b.y))
	_wax.surface_add_vertex(Vector3(c.x, .034, c.y))


func _relay(dispatch: SilentDispatch06) -> void:
	var age: float = (163. - dispatch.shared_for) / 163.
	var tone := Color(VERMILION, 1. - age)
	_ring(dispatch.shared, .56 + .37 * fposmod(age * 5., 1.), .053, tone)
	_ring(dispatch.shared, .41, .063, tone)
