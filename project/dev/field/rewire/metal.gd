class_name RewireMetal09
extends RefCounted
## A small vertex-painted mesh per articulated piece. Local +Z faces the table.
const DARK: Color = Color("181528")
const INK: Color = Color("34293d")
const STEEL: Color = Color("726578")
const CREAM: Color = Color("ffe5b8")
const ALLOY: Color = Color("c7bac0")
const PALE: Color = Color("f9ce87")
const RED: Color = Color("db4217")
const HEAT: Color = Color("f98117")
const GOLD: Color = Color("ffb51e")
const LAMP: Color = Color("fff784")
const SPARK: Color = Color("53ffdb")

var _mesh := SurfaceTool.new()
var _pose: Transform3D
var _n: Vector3
var _paint: Color


func _init() -> void:
	_mesh.begin(Mesh.PRIMITIVE_TRIANGLES)


func bake() -> ArrayMesh:
	_mesh.index()
	return _mesh.commit()


func mount(owner: Node3D, paint: Material, point: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = bake()
	part.material_override = paint
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	owner.add_child(part)
	part.position = point
	return part


func box(
	p: Vector3, size: Vector3, paint: Color, r: float = .009, rot: Basis = Basis.IDENTITY
) -> void:
	_pose = Transform3D(rot, p)
	_paint = paint.srgb_to_linear()
	var h: Vector3 = size * .5
	var b: float = minf(r, minf(h.x, minf(h.y, h.z)) * .718)
	for axis: int in 3:
		var v: Vector3 = Vector3.ZERO
		var u: Vector3 = Vector3.ZERO
		var w: Vector3 = Vector3.ZERO
		v[axis] = 1.
		u[(axis + 1) % 3] = 1.
		w[(axis + 2) % 3] = 1.
		for sign_side: float in [-1., 1.]:
			var center: Vector3 = v * h * sign_side
			var right: Vector3 = u * (h - Vector3.ONE * b)
			var front: Vector3 = w * (h - Vector3.ONE * b)
			_n = v * sign_side
			_quad(
				center - right - front,
				center + right - front,
				center + right + front,
				center - right + front
			)
			if b > 0.:
				for side: float in [-1., 1.]:
					_n = (v * sign_side + u * side).normalized()
					var a: Vector3 = center + right * side
					var c: Vector3 = a + b * (u * side - v * sign_side)
					_quad(a - front, a + front, c + front, c - front)
	if b > 0.:
		_bevel(h, b)


func _bevel(h: Vector3, b: float) -> void:
	for x: float in [-1., 1.]:
		for y: float in [-1., 1.]:
			for z: float in [-1., 1.]:
				var unit := Vector3(x, y, z)
				_n = unit.normalized()
				var c: Vector3 = unit * (h - Vector3.ONE * b)
				_triangle(
					c + Vector3.RIGHT * x * b, c + Vector3.UP * y * b, c + Vector3.BACK * z * b
				)


func axle(p: Vector3, axis: Vector3, r: float, paint: Color, n: int = 14) -> void:
	_pose = Transform3D(Basis(Quaternion(Vector3.UP, axis.normalized())), p)
	_paint = paint.srgb_to_linear()
	var half: Vector3 = Vector3.UP * axis.length() * .5
	for i: int in n:
		var a := Vector3(cos(TAU * i / n), 0, sin(TAU * i / n)) * r
		var b := Vector3(cos(TAU * (i + 1) / n), 0, sin(TAU * (i + 1) / n)) * r
		_n = (a + b).normalized()
		_quad(a + half, b + half, b - half, a - half)
		_n = Vector3.UP
		_triangle(half, a + half, b + half)
		_n = Vector3.DOWN
		_triangle(-half, a - half, b - half)


func wire(a: Vector3, b: Vector3, r: float, paint: Color) -> void:
	axle((a + b) * .5, b - a, r, paint, 8)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_triangle(a, b, c)
	_triangle(c, d, a)


func coat_trim(coat: MeshInstance3D, paint: ShaderMaterial) -> void:
	box(Vector3(0, -.015, .207), Vector3(.32, .276, .061), CREAM, .019)
	for j: int in 3:
		box(Vector3(0, .075 - .063 * j, .24), Vector3(.219, .033, .021), DARK, .004)
	box(Vector3(0, -.144, .242), Vector3(.209, .077, .034), DARK)
	box(Vector3(0, -.144, .265), Vector3(.162, .037, .019), SPARK)
	for s: float in [-1., 1.]:
		box(Vector3(.251 * s, -.033, .187), Vector3(.043, .302, .048), INK)
		box(Vector3(.169 * s, -.353, .22), Vector3(.138, .146, .086), STEEL)
		box(Vector3(.169 * s, -.331, .278), Vector3(.051, .084, .027), GOLD)
		axle(Vector3(.249 * s, .06, .221), Vector3.BACK * .024, .018, ALLOY, 7)
	@warning_ignore("return_value_discarded")
	mount(coat, paint)


func _triangle(a: Vector3, b: Vector3, c: Vector3) -> void:
	var reverse: bool = (b - a).cross(c - a).dot(_n) > 0.
	_mesh.set_color(_paint)
	_mesh.set_normal(_pose.basis * _n)
	_mesh.add_vertex(_pose * a)
	_mesh.add_vertex(_pose * (c if reverse else b))
	_mesh.add_vertex(_pose * (b if reverse else c))
