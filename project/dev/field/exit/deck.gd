class_name ExitDeck04
extends Node3D
## Bake the two raised roads and their paint once. Short sections cull separately.

var pavement := ShaderMaterial.new()
var _trim := ShaderMaterial.new()
var _road: ExitRoad04
var _asphalt: SurfaceTool
var _rail: SurfaceTool


func build(path: ExitRoad04) -> void:
	_road = path
	pavement.shader = preload("res://dev/field/exit/tarmac.gdshader")
	pavement.set_shader_parameter(&"stone", preload("res://dev/field/exit/wet_street.png"))
	pavement.set_shader_parameter(&"glass", preload("res://dev/field/exit/interiors.png"))
	_trim.shader = preload("res://dev/field/exit/rail.gdshader")
	_trim.set_shader_parameter(&"steel", preload("res://dev/field/exit/patina.png"))
	_run(-28, 1120, 0)
	_run(1120, 1540, -1)
	_run(1120, 1540, 1)
	_run(1540, 3060, 0)


func _run(begin: int, end: int, route: int) -> void:
	for start: int in range(begin, end, 100):
		_asphalt = SurfaceTool.new()
		_asphalt.begin(Mesh.PRIMITIVE_TRIANGLES)
		_rail = SurfaceTool.new()
		_rail.begin(Mesh.PRIMITIVE_TRIANGLES)
		for s: int in range(start, mini(end, start + 100), 2):
			_slice(s, route)
		_mesh(_asphalt, pavement)
		_mesh(_rail, _trim)


func _mesh(surf: SurfaceTool, coat: ShaderMaterial) -> void:
	var shape := MeshInstance3D.new()
	shape.mesh = surf.commit()
	shape.material_override = coat
	shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	add_child(shape)


func _slice(s: float, route: int) -> void:
	var left: Vector3 = _road.point(s, route, -8.)
	var right: Vector3 = _road.point(s, route, 8.)
	var ln: Vector3 = _road.point(s + 2., route, -8.)
	var rn: Vector3 = _road.point(s + 2., route, 8.)
	_asphalt.set_normal((right - left).cross(ln - left).normalized())
	var lane: Vector3 = (right - left).normalized() * .5 + Vector3.ONE * .5
	_asphalt.set_color(Color(lane.x, lane.y, lane.z))
	for id: int in [0, 2, 1, 1, 2, 3]:
		_asphalt.set_uv(Vector2(-8. if id % 2 == 0 else 8., s if id < 2 else s + 2.))
		var corner_point: Vector3 = (
			(left if id == 0 else right) if id < 2 else (ln if id == 2 else rn)
		)
		_asphalt.add_vertex(corner_point)
	var outward: Vector3 = (right - left).normalized()
	var corner: float = ExitRoad04.bend(s, route)
	if route != 1 or (s > 1128. and s < 1532.):
		_edge(left, ln, -outward, s, corner)
	if route != -1 or (s > 1128. and s < 1532.):
		_edge(right, rn, outward, s, corner)


func _edge(a: Vector3, b: Vector3, outward: Vector3, s: float, corner: float) -> void:
	var is_wall: bool = absf(corner) > .85 and corner * outward.x < 0.
	var h: float = 1.14 if is_wall else .89
	var k: float = 1. if corner > 0 else 0.
	_rail.set_normal(-outward)
	_strip(a, b, s, Vector2(-1.3, -.05), Color(.3, k, 0.))
	_strip(a, b, s, Vector2(-.05, .51), Color(.2, k, 0.))
	if is_wall:
		_strip(a, b, s, Vector2(.51, h), Color(0., k, 0.))
	elif fmod(s, 4.) == 0.:
		_strip(a, a.lerp(b, .084), s, Vector2(.51, h), Color(.4, k, 0.))
	_strip(a, b, s, Vector2(h, h + .115), Color(.1, k, 0.))
	_rail.set_normal(Vector3.UP)
	_lip(a, b, s, outward * .183, h + .115)
	if not is_wall:
		_lip(a, b, s, outward * .19, .51)
	var walk: float = 7.226
	if ExitRoad04.split(s):
		var distance: float = minf(s - ExitRoad04.FORK, ExitRoad04.JOIN - s)
		walk = .381 + 2.146 * smoothstep(42., 79., distance)
		var rear: Vector3 = outward * walk
		_rail.set_normal(outward)
		_strip(a + rear, b + rear, s, Vector2(-1.28, -.015), Color(.3, k, 0.))
		_strip(a + rear, b + rear, s, Vector2(-.229, -.067), Color(.1, k, 0.))
		_rail.set_normal(Vector3.UP)
	_lip(a, b, s, outward * walk, -.014)


func _strip(a: Vector3, b: Vector3, s: float, h: Vector2, ink: Color) -> void:
	_rail.set_color(ink)
	for id: int in [0, 2, 1, 1, 2, 3]:
		var y: float = h.x if id < 2 else h.y
		var point: Vector3 = a if id % 2 == 0 else b
		_rail.set_uv(Vector2(s if id % 2 == 0 else s + 2., y))
		_rail.add_vertex(point + Vector3.UP * y)


func _lip(a: Vector3, b: Vector3, s: float, offset: Vector3, h: float) -> void:
	_rail.set_color(Color(.1 if h > .4 else .4, 0., 0.))
	for id: int in [0, 2, 1, 1, 2, 3]:
		var point: Vector3 = a if id % 2 == 0 else b
		_rail.set_uv(Vector2(s if id % 2 == 0 else s + 2., h))
		_rail.add_vertex(point + Vector3.UP * h + (offset if id >= 2 else Vector3.ZERO))
