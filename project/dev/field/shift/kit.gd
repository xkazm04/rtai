class_name ShiftKit01
extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Shared materials for the crew and their outpost. Local front is +Z.
const IVORY := Color("ffeaca")
const SHADE := Color("cda880")
const NAVY := Color("252641")
const COAL := Color("171625")
const ASH := Color("515067")
const BOLT := Color("b19577")
const WHITE := Color("fff5df")
const BRASS := Color("ffbe37")
const YELLOW := Color("ffcf55")
const HONEY := Color("ee911b")
const CITRUS := Color("ff671a")
const MINT := Color("48fbd2")
const GLINT := Color("fffd98")
const JADE := Color("4cb99c")
const PINE := Color("126459")
const FROST := Color("b7ecd2")
const PAPER := Color("ffefd9")
const CONCRETE := Color("aba5ae")
const SLAB := Color("d2c8c0")
const ZINC := Color("85869b")
const SKY := Color("4289c4")
const OCEAN := Color("234775")


static func mount(
	parent: Node3D, mesh: Mesh, material: Material, at: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	parent.add_child(part)
	part.position = at
	return part


# Lathed turnings have independent cap and curved normals. The rings at the
# lip catch the light without the hard facets of a flat polygon fan.
func drum(p: Vector3, r: float, h: float, tone: Color, axes: Basis = Basis.IDENTITY) -> void:
	var count: int = 8 if r < .054 else (16 if r < .177 else 32)
	var bevel := minf(.035, minf(r * .122, h * .216))
	var end := h * .5
	var skin := r - bevel
	_surface.set_color(tone.srgb_to_linear())
	var prev: Vector3 = axes.z
	for i: int in range(1, count + 1):
		var theta := TAU * i / count
		var dir := axes.x * sin(theta) + axes.z * cos(theta)
		for side: int in [-1, 1]:
			var up: Vector3 = axes.y * side
			var cap := p + up * end
			var lip := cap - up * bevel
			var a := cap + prev * skin
			var b := cap + dir * skin
			var c := lip + prev * r
			var d := lip + dir * r
			var n0 := (up + prev).normalized()
			var n1 := (up + dir).normalized()
			if side > 0:
				_triangle(cap, a, b)
				quad(c, d, b, a, [n0, n1, n1, n0])
			else:
				_triangle(cap, b, a)
				quad(a, b, d, c, [n0, n1, n1, n0])
		_wall(p - axes.y * (end - bevel), axes.y * (h - bevel * 2.), prev, dir, r)
		prev = dir


func _wall(p: Vector3, span: Vector3, a: Vector3, b: Vector3, r: float) -> void:
	var start := p + a * r
	var next := p + b * r
	quad(start, next, next + span, start + span, [a, b, b, a])


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, normals: Array[Vector3]) -> void:
	point(a, normals[0])
	point(c, normals[2])
	point(b, normals[1])
	point(a, normals[0])
	point(d, normals[3])
	point(c, normals[2])


func point(p: Vector3, n: Vector3) -> void:
	_surface.set_normal(n)
	_surface.add_vertex(p)


func tube(a: Vector3, b: Vector3, radius: float, tone: Color) -> void:
	if a.is_equal_approx(b):
		return
	var count: int = 6 if radius < .065 else 12
	var axes := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	var prev: Vector3 = axes.z
	_surface.set_color(tone.srgb_to_linear())
	for i: int in range(1, count + 1):
		var theta := TAU * i / count
		var dir := axes.x * sin(theta) + axes.z * cos(theta)
		if radius >= .023:
			_triangle(a, a + dir * radius, a + prev * radius)
			_triangle(b, b + prev * radius, b + dir * radius)
		_wall(a, b - a, prev, dir, radius)
		prev = dir


func cog(pos: Vector3, r: float, c: Color, center: Color) -> void:
	drum(pos, r * .82, .033, c, FACE)
	for i: int in 8:
		var b := Basis(Vector3.BACK, i * PI * .25)
		box(pos + b * Vector3(0., r * .84, 0.), Vector3(r * .33, r * .39, .032), c, .008, b)
	drum(pos + Vector3.BACK * .024, r * .366, .018, center, FACE)


func bar(a: Vector3, b: Vector3, wh: Vector2, c: Color) -> void:
	var basis := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	box((a + b) * .5, Vector3(wh.x, a.distance_to(b), wh.y), c, .026, basis)


func studs(p: Vector3, dx: float, dy: float, tone: Color = BOLT, r: float = .022) -> void:
	for x: int in [-1, 1]:
		for y: int in [-1, 1]:
			drum(p + Vector3(x * dx, y * dy, 0), r, .022, tone, FACE)


func arc(a: Vector3, m: Vector3, b: Vector3, r: float, c: Color) -> void:
	var p: Vector3 = a
	for i: int in range(1, 10):
		var u: float = i / 9.
		var q: Vector3 = a.lerp(m, u).lerp(m.lerp(b, u), u)
		tube(p, q, r, c)
		p = q


func warning(p: Vector3, dim: Vector2, count: int) -> void:
	var pitch: float = dim.x / count
	var end: float = dim.x * .5 - pitch * .5
	var ink := Color("323147")
	box(p, Vector3(dim.x + .18, dim.y, .04), ink, .008)
	for i: int in count:
		var pt: Vector3 = p + Vector3(-end + i * pitch, 0, .022)
		box(pt, Vector3(pitch * .51, dim.y, .015), BRASS, .004, Basis(Vector3.BACK, -.39))
