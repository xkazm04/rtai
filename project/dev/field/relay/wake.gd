class_name RelayWake02
extends RefCounted
## One transient surface of depth-tested bands, tapers, sparks and shock fronts.
## Radius and offsets are fractions of axial depth. A distant contact therefore
## keeps its visual weight while the planet and train still occlude it normally.

const DARK := Color(.005, .023, .139, .95)
const WHITE := Color(.831, 1., 1.)
const ICE := Color(.011, .857, 1.)
const AMBER := Color(1., .303, .016)
const SKY := Color(.009, .17, 1.)
const GOLD := Color(1., .808, .031)

var mesh := ImmediateMesh.new()
var eye: Vector3
var right: Vector3
var up: Vector3
var forward: Vector3
var _empty: bool


func begin(camera: Camera3D) -> void:
	mesh.clear_surfaces()
	eye = camera.global_position
	right = camera.global_basis.x
	up = camera.global_basis.y
	forward = -camera.global_basis.z
	_empty = true


func finish() -> bool:
	if not _empty:
		mesh.surface_end()
	return not _empty


func depth(at: Vector3) -> float:
	return (at - eye).dot(forward)


func radial(angle: float) -> Vector3:
	return right * cos(angle) + up * sin(angle)


func path(a: Vector3, b: Vector3, t: float) -> Vector3:
	# A linear world-space step would cross almost the entire screen at once.
	# Invert the pinhole projection along this segment for a readable transit.
	var source := maxf(.031, depth(a))
	var dest := maxf(.031, depth(b))
	return a.lerp(b, source * t / lerpf(dest, source, t))


func streak(a: Vector3, b: Vector3, width: Vector2, tone: Color) -> void:
	var axis := (b - a).cross(eye - a).normalized()
	var near_r := axis * width.x * depth(a)
	var far_r := axis * width.y * depth(b)
	_quad(a - near_r, a + near_r, b + far_r, b - far_r, tone)


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tone: Color) -> void:
	if _empty:
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		_empty = false
	mesh.surface_set_color(tone)
	mesh.surface_set_uv(Vector2(-1., .0))
	mesh.surface_add_vertex(a)
	mesh.surface_set_uv(Vector2(1., .0))
	mesh.surface_add_vertex(b)
	mesh.surface_set_uv(Vector2(1., .0))
	mesh.surface_add_vertex(c)
	mesh.surface_set_uv(Vector2(-1., .0))
	mesh.surface_add_vertex(a)
	mesh.surface_set_uv(Vector2(1., .0))
	mesh.surface_add_vertex(c)
	mesh.surface_set_uv(Vector2(-1., .0))
	mesh.surface_add_vertex(d)


func ring(p: Vector3, r: float, gauge: float, tone: Color, turn: float = 0.) -> void:
	var inner := maxf(.0, r - gauge) * depth(p)
	var outer := r * depth(p)
	var last := radial(turn)
	for i: int in 32:
		var next := radial(turn + (i + 1) * TAU / 32.)
		if turn == 0. or i % 8 < 6:
			_quad(p + last * inner, p + last * outer, p + next * outer, p + next * inner, tone)
		last = next


func bead(p: Vector3, size: float, tone: Color) -> void:
	ring(p, size * 1.6, size * 1.6, Color(tone, .14))
	ring(p, size, size, DARK)
	ring(p, size * .91, size, tone)
	ring(p, size * .63, size, WHITE)


func star(p: Vector3, length: float, width: float, tone: Color, offset: float) -> void:
	for i: int in 8:
		var dir := radial(i * TAU / 8. + offset)
		var radius := length * (.514 if i % 2 else 1.)
		var point := p + dir * radius * depth(p)
		streak(p, point, Vector2(width, .0), tone)


func spray(p: Vector3, t: float, size: float, count: int, tone: Color) -> void:
	var life := 1. - t
	for index: int in count:
		var w := index * TAU / count + .141 * sin(index * 2.7)
		var dir := radial(w)
		var length := size * (.76 + .29 * sin(index * 1.77))
		var a := p + dir * t * length * depth(p)
		var tip := a + dir * length * .72 * life * depth(p)
		var r := size * .049 * life * (1. + .38 * sin(w * 3.))
		streak(a, tip, Vector2(r * 1.34, .0), DARK)
		streak(a, tip, Vector2(r, .0), tone if index % 3 else WHITE)
		streak(tip, tip + dir * length * .193 * life * depth(p), Vector2(r * .71, .0), tone)
