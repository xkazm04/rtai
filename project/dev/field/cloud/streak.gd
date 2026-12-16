class_name CloudStreak03
extends MeshInstance3D
## One dynamic surface shared by the sun, the couriers and their shields.
## Ribbon widths are in metres. The center line stays fixed in world space.

const AMBER := Color("ff9c18")
const SUN := Color("fff392")
const MINT := Color("39ffbe")
const BLUE := Color("26e6ff")
const RED := Color("ff4721")

var clock: float
var basis_view: Basis
var _eye: Vector3
var _active: bool
var _vertices := ImmediateMesh.new()
var _brush := ShaderMaterial.new()


func _init() -> void:
	mesh = _vertices
	_brush.shader = preload("corona.gdshader")
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func begin(lens: CloudLens03, tick: int) -> void:
	_vertices.clear_surfaces()
	basis_view = lens.global_basis
	_eye = lens.global_position
	clock = tick * SimClock.TICK_DT
	_active = false


func finish() -> void:
	if _active:
		_vertices.surface_end()


func stroke(a: Vector3, b: Vector3, width: float, tone: Color, thin: float = 1.) -> void:
	var axis: Vector3 = (a - b).cross(_eye - a).normalized() * width
	_panel(a, b, axis, axis * thin, tone)


func _panel(a: Vector3, b: Vector3, start: Vector3, end: Vector3, ink: Color) -> void:
	if not _active:
		_vertices.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _brush)
		_active = true
	_vertices.surface_set_color(ink)
	_vertices.surface_set_uv(Vector2.ZERO)
	_vertices.surface_add_vertex(a - start)
	_vertices.surface_set_uv(Vector2(.5, 0))
	_vertices.surface_add_vertex(a)
	_vertices.surface_add_vertex(b)
	_vertices.surface_add_vertex(b)
	_vertices.surface_set_uv(Vector2.ZERO)
	_vertices.surface_add_vertex(b - end)
	_vertices.surface_add_vertex(a - start)
	_vertices.surface_set_uv(Vector2(.5, 0))
	_vertices.surface_add_vertex(a)
	_vertices.surface_add_vertex(b)
	_vertices.surface_set_uv(Vector2.RIGHT)
	_vertices.surface_add_vertex(a + start)
	_vertices.surface_add_vertex(a + start)
	_vertices.surface_set_uv(Vector2(.5, 0))
	_vertices.surface_add_vertex(b)
	_vertices.surface_set_uv(Vector2.RIGHT)
	_vertices.surface_add_vertex(b + end)


func ring(p: Vector3, axis: Vector3, r: float, width: float, tone: Color) -> void:
	var b := Basis(Quaternion(Vector3.BACK, axis.normalized()))
	var a: Vector3 = b.x
	for i: int in 32:
		var t: float = TAU * (i + 1.) / 32.
		var v: Vector3 = b.x * cos(t) + b.y * sin(t)
		_panel(p + a * r, p + v * r, a * width, v * width, tone)
		a = v


func star(p: Vector3, r: float, tone: Color) -> void:
	for i: int in 8:
		var t: float = PI * i * .25 + .109
		var b: Vector3 = basis_view.x * cos(t) + basis_view.y * sin(t)
		stroke(p, p + b * r * (1. if i % 2 == 0 else .44), r * .113, tone, .0)


func burst(p: Vector3, t: float, tone: Color, radius: float) -> void:
	if t < 0. or t >= 1.:
		return
	var f: float = 1. - t
	var lift: float = 1. - f * f
	if t < .41:
		star(p, radius * (1. - t / .41) * .88, tone)
		ring(p, basis_view.z, radius * lift, radius * f * f * .061, tone)
	for i: int in 21:
		var ray := Vector3(sin(1.37 * i), cos(1.37 * i), .671 * sin(i * 1.41))
		ray *= radius * (.57 + .51 * sin(i * 1.77) ** 2)
		var gravity := Vector3.DOWN * radius * .56 * t * t
		var tip: Vector3 = p + ray * lift + gravity
		stroke(tip, tip - ray * .31 * f + Vector3.UP * .13 * t, radius * .031 * f, tone, 0.)


func beam(a: Vector3, b: Vector3, w: float, hue: Color) -> void:
	if w <= 0. or a.distance_squared_to(b) < .00001:
		return
	var axis: Vector3 = a.direction_to(b)
	stroke(a, b, w, Color(hue, .56), 1.24)
	stroke(a, b, w * .41, hue, 1.52)
	var twist := Basis(Quaternion(Vector3.BACK, axis))
	var from: Vector3 = a
	var travel: float = clock * 17.
	for i: int in 17:
		var u: float = (i + 1.) / 17.
		var arc: float = u * 18. - travel
		var v: Vector3 = twist.x * sin(arc) + twist.y * cos(arc)
		var to: Vector3 = a.lerp(b, u) + w * v * .936 * sin(u * PI)
		stroke(from, to, w * .148, hue)
		from = to
	for j: int in 3:
		var v: float = fposmod(clock * 1.92 + j * .333, 1.)
		ring(a.lerp(b, v), axis, w * (1.36 + v), .042, hue)


func cover(at: Vector3, aim: Vector3, u: float) -> void:
	if u <= 0.:
		return
	var b := Basis(Quaternion(Vector3.BACK, at.direction_to(aim)))
	var p: Vector3 = at + b.z * .83
	var a: Vector3 = b.y
	for i: int in 6:
		var t: float = TAU * (1. + i) / 6.
		var r: Vector3 = b.y * cos(t) + b.x * sin(t)
		var fill := Color(BLUE, u * .19)
		_panel(p + .5 * a, p + .5 * r, .5 * a, .5 * r, fill)
		stroke(p + a, p + r, .039 * u, Color(MINT, .83 * u))
		stroke(p + .81 * a, p + .81 * r, .016 * u, Color(BLUE, .71 * u))
		a = r


func siphon(eye: Vector3, target: Vector3, d: CloudBattle03) -> void:
	var age: float = CloudStunt03.beat(d)
	var weight: float = smoothstep(-39, -17, age) * (1. - smoothstep(8, 24, age))
	if weight <= 0.:
		return
	var tint: Color = Color("ff39a7")
	var axis: Vector3 = target.direction_to(eye)
	var pulse: float = fposmod(clock * 2.7, 1.)
	var wind: float = 1. - smoothstep(-2, 6, age)
	if d.perfect:
		tint = MINT
	elif d.blocked:
		tint = BLUE
	if wind > 0.:
		ring(target, axis, .674 + .362 * (1. - pulse), .041 * weight * wind, tint)
		star(eye, .583 * weight, Color("ff4a72"))
	if age < -12.:
		return
	var arc: float = smoothstep(-12, -1, age) * weight
	beam(eye, target, .156 * arc, tint)
	var wheel := Basis(Quaternion(Vector3.BACK, axis))
	var inverse: bool = d.perfect or d.blocked
	for i: int in 6:
		var u: float = fposmod(age * .043 + i * .1667, 1.)
		var theta: float = TAU * u + i * PI
		var deviation: Vector3 = wheel.x * sin(theta) + wheel.y * cos(theta)
		var offset: float = sin(u * PI) * .341
		var direction: Vector3 = -axis if inverse else axis
		var q: Vector3 = target.lerp(eye, 1. - u if inverse else u)
		var p: Vector3 = q + deviation * offset
		star(p, .226 * arc, tint)
		stroke(p, p - direction * (.31 + .416 * u), .054 * arc, tint, .0)
	burst(target, age / 28., tint, 1.067)
