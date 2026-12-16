class_name DeliveryWake
extends RefCounted
## Transient ribbons on the outer edge of the disc and the falling crates.
var _geometry: ImmediateMesh = ImmediateMesh.new()
var _brush: StandardMaterial3D = StandardMaterial3D.new()
var _drawing: bool = false


func mount(parent: DuelRig3D) -> void:
	var trail: MeshInstance3D = MeshInstance3D.new()
	trail.mesh = _geometry
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail.top_level = true
	parent.add_child(trail)
	_brush.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_brush.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_brush.cull_mode = BaseMaterial3D.CULL_DISABLED
	_brush.vertex_color_use_as_albedo = true


func draw_trails(d: DuelState3D, parcels: Array[MeshInstance3D]) -> void:
	if _drawing:
		_geometry.clear_surfaces()
		_drawing = false
	if d.ended() or d.broken:
		return
	if d.move.id == &"sweep" and d.left < -1 and d.left > -34:
		_blade(d, 1.1, .089, .91)
		_blade(d, .86, .038, .61)
		_blade(d, .46, .029, .33)
	if d.move.id == &"sort":
		for i: int in 3:
			var until: int = d.left + i * DuelPattern3D.INTERVAL
			if until >= 0 and until < 15:
				_streams(parcels[i].global_position, until, d.facing)
	if _drawing:
		_geometry.surface_end()


func _blade(d: DuelState3D, radius: float, width: float, alpha: float) -> void:
	var last: Vector3
	var prior: Vector3
	var begin: int = maxi(0, -d.left - 10)
	var end: int = mini(DuelPattern3D.SWING, -d.left)
	var opacity: float = alpha * (1. - smoothstep(28, 34, -d.left))
	for j: int in range(begin, end + 1):
		var center: Vector2 = d.pattern.sweep_at(j)
		var edge: Vector3 = DuelKit3D.at(d.boss.direction_to(center))
		var p: Vector3 = DuelKit3D.at(center, .55 + .15 * radius) + edge * radius
		var u: float = float(j - begin) / (end - begin)
		var w: Vector3 = (Vector3.UP + edge * .26) * width * u
		if j > begin:
			_strip(last, p, prior, w, Color(2.2, .22 + u * .57, .08, u * opacity))
		last = p
		prior = w


func _streams(p: Vector3, until: int, forward: Vector2) -> void:
	var across: Vector3 = DuelKit3D.at(Vector2(forward.y, -forward.x))
	var gain: float = (15 - until) / 15.
	for i: int in 3:
		var point: Vector3 = p + across * (i - 1) * .34
		var length: float = (.81 + .74 * (i % 2)) * gain
		var top: Vector3 = point + Vector3.UP * (.28 + length)
		_strip(top, point, Vector3.ZERO, across * .054, Color(2., 1.1, .35, gain * .78))


func _strip(a: Vector3, b: Vector3, left: Vector3, right: Vector3, ink: Color) -> void:
	if not _drawing:
		_drawing = true
		_geometry.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _brush)
	_geometry.surface_set_color(ink)
	_geometry.surface_add_vertex(a - left)
	_geometry.surface_add_vertex(b + right)
	_geometry.surface_add_vertex(a + left)
	_geometry.surface_add_vertex(a - left)
	_geometry.surface_add_vertex(b - right)
	_geometry.surface_add_vertex(b + right)
