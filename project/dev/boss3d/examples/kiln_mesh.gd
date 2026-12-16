extends RefCounted
## Batch an entire rigid assembly into one vertex-painted, flat-shaded surface.
## Rings are wound from +Z towards +X. Local Y is the extrusion axis.

const FACE := Basis(Vector3.RIGHT, PI / 2.)
const AXLE := Basis(Vector3.FORWARD, PI / 2.)
const DARK := Color("201b28")
const INK := Color("363346")
const IRON := Color("67616b")
const STEEL := Color("b49f8c")
const CLAY := Color("913822")
const RUST := Color("c6401c")
const FIRE := Color("fa571b")
const GOLD := Color("ffaf24")
const GLOW := Color("ffff76")

var _surface := SurfaceTool.new()


func _init() -> void:
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)


func finish() -> ArrayMesh:
	_surface.index()
	return _surface.commit()


func box(
	p: Vector3, size: Vector3, tone: Color, cut: float = .04, axes: Basis = Basis.IDENTITY
) -> void:
	var x: float = size.x * .5
	var z: float = size.z * .5
	var b: float = minf(cut, minf(x, z) * .81)
	var path := PackedVector2Array(
		[
			Vector2(x - b, z),
			Vector2(x, z - b),
			Vector2(x, -z + b),
			Vector2(x - b, -z),
			Vector2(-x + b, -z),
			Vector2(-x, -z + b),
			Vector2(-x, z - b),
			Vector2(-x + b, z)
		]
	)
	var bevel: float = minf(b * .52, size.y * .24)
	var unit := Vector2(1. - bevel / x, 1. - bevel / z)
	_extrude(Transform3D(axes, p), path, size.y, Vector3(unit.x, bevel, unit.y), tone)


func drum(p: Vector3, r: float, h: float, tone: Color, axes: Basis = Basis.IDENTITY) -> void:
	var sides: int = 8 if r < .14 else (16 if r < .49 else 24)
	var path := PackedVector2Array()
	for i: int in sides:
		var theta: float = TAU * (i + .5) / sides
		@warning_ignore("return_value_discarded")
		path.append(Vector2(sin(theta), cos(theta)) * r)
	var bevel: float = minf(.061, minf(r * .116, h * .22))
	var scale: float = 1. - bevel / r
	_extrude(Transform3D(axes, p), path, h, Vector3(scale, bevel, scale), tone)


func tube(a: Vector3, b: Vector3, radius: float, tone: Color) -> void:
	drum(
		(a + b) * .5,
		radius,
		a.distance_to(b),
		tone,
		Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	)


func _extrude(
	at: Transform3D, path: PackedVector2Array, h: float, trim: Vector3, tone: Color
) -> void:
	_surface.set_color(tone.srgb_to_linear())
	var rise: Vector3 = at.basis.y * h * .5
	var up: Vector3 = at.origin + rise
	var down: Vector3 = at.origin - rise
	for i: int in path.size():
		var a: PackedVector3Array = _section(at, path[i - 1], h * .5, trim)
		var b: PackedVector3Array = _section(at, path[i], h * .5, trim)
		_triangle(up, a[3], b[3])
		_triangle(down, b[0], a[0])
		for j: int in 3:
			_triangle(a[j], b[j], b[j + 1])
			_triangle(a[j], b[j + 1], a[j + 1])


func _section(at: Transform3D, pos: Vector2, h: float, trim: Vector3) -> PackedVector3Array:
	var x: float = pos.x
	var z: float = pos.y
	return PackedVector3Array(
		[
			at * Vector3(x * trim.x, -h, z * trim.z),
			at * Vector3(x, -h + trim.y, z),
			at * Vector3(x, h - trim.y, z),
			at * Vector3(x * trim.x, h, z * trim.z)
		]
	)


func _triangle(a: Vector3, b: Vector3, c: Vector3) -> void:
	_surface.set_normal((b - a).cross(c - a).normalized())
	_surface.add_vertex(a)
	_surface.add_vertex(c)
	_surface.add_vertex(b)
