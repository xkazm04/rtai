extends RefCounted
## A broken pool edge, fingered runs and small satellite drops. Geometry
## is stamped once per shift slot and can grow without new draw calls.
const INK := Color(.003, .0, .002)
const CORE := Color(.304, .0, .0)
const WET := Color(.855, .003, .005)
const DRY := Color(.179, .0, .001)
const FLASH := Color(.983, .827, .798)
var _mesh := ImmediateMesh.new()


func build(slot: int) -> Mesh:
	var phase: float = slot * 1.324
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_pool(phase)
	for i: int in 44:
		var angle: float = i * 2.337 + phase
		var thick: float = .022 + fposmod(i * .136 + phase, .059)
		var length: float = 1.31 + fposmod(i * .719 + phase * .293, 1.317)
		var ray := Vector2.from_angle(angle)
		var at := ray * length * Vector2(1., .784)
		var colour: Color = WET if i % 4 else CORE
		if i % 4 == 2:
			_run(at, ray, thick, colour)
		_drop(at, ray, thick, colour)
		if i % 4:
			_drop(at + ray.rotated(1.397) * thick * 2.61, ray, thick * .457, DRY)
	_mesh.surface_end()
	return _mesh


func _pool(phase: float) -> void:
	var last := _edge(TAU, phase)
	for i: int in range(1, 84):
		var angle: float = TAU * i / 83.
		var p := _edge(angle, phase)
		var edge: Color = WET if i % 13 else CORE
		_triangle(Vector2.ZERO, last * 1.027, p * 1.027, INK)
		_triangle(Vector2.ZERO, last, p, edge)
		var scale_m: float = .775 + .120 * sin(angle * 4. + phase)
		_triangle(Vector2.ZERO, last * scale_m, p * scale_m, CORE)
		if i % 21 == 3:
			_triangle(last * .86, p * .91, p * .87 + p.orthogonal() * .188, FLASH)
		last = p


func _edge(a: float, phase: float) -> Vector2:
	var taper: float = pow(maxf(.0, sin(a * 6. + phase)), 5.)
	var scale_m: float = .943 + .143 * cos(a * 4.) + .248 * taper
	scale_m += .137 * sin(7. * a + phase) + .064 * cos(a * 29. - phase)
	scale_m += .427 * maxf(.0, cos(a))
	return Vector2.from_angle(a) * Vector2(1., .811) * scale_m


func _run(end: Vector2, axis: Vector2, thick: float, colour: Color) -> void:
	var n: Vector2 = axis.orthogonal() * thick
	var mid: Vector2 = end * .718 + n * .118
	var start: Vector2 = end * .29
	_triangle(start + n, start - n, mid + n * .318, colour)
	_triangle(mid + n * .318, mid - n * .387, start - n, colour)
	_triangle(mid + n * .318, mid - n * .387, end, colour)


func _drop(at: Vector2, axis: Vector2, size_m: float, colour: Color) -> void:
	var n: Vector2 = axis.orthogonal() * size_m
	var last: Vector2 = at + axis * size_m
	for i: int in range(1, 10):
		var a: float = TAU * i / 9.
		var p := at + n * sin(a) + axis * size_m * cos(a) * (1.43 - .43 * cos(a))
		_triangle(at, last, p, colour)
		last = p


func _triangle(a: Vector2, b: Vector2, c: Vector2, tone: Color) -> void:
	_mesh.surface_set_color(tone)
	_mesh.surface_add_vertex(SilentArt06.world(a))
	_mesh.surface_add_vertex(SilentArt06.world(b))
	_mesh.surface_add_vertex(SilentArt06.world(c))
