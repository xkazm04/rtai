class_name RelayCurrent02
extends MeshInstance3D
## One additive surface for the braided magnetic pulse, arcs and retrieval burst.

const SURGE := Color(.09, .92, 1., .452)
const AURA := Color(.005, .64, 1., .061)
const CORE := Color(.807, 1., 1., .84)

var _mesh := ImmediateMesh.new()
var _eye: Vector3
var _right: Vector3
var _up: Vector3


func _ready() -> void:
	mesh = _mesh
	var mat := ShaderMaterial.new()
	mat.shader = preload("current.gdshader")
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func update(d: RelayRun02, cam: Camera3D, muzzle: Vector3) -> void:
	var age := RelayRun02.PULSE - d.cooldown
	var life := 11 if d.struck or d.moved else 8
	visible = (d.pulses + d.opened > 0 and age < life) or d.link.drawing
	if not visible:
		return
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_eye = d.eye
	_right = cam.global_basis.x
	_up = cam.global_basis.y
	if d.link.drawing and age >= 6:
		_arc(muzzle, d.link.core, d.tick % 6)
		_burst(d.link.core, d.tick % 12 / 12., .22, 11)
		_mesh.surface_end()
		return
	var dest := d.beam_end
	if d.struck:
		dest += dest.direction_to(d.eye) * .52
	if age < 8:
		_arc(muzzle, dest, age)
		_burst(muzzle, age * .125, .022, 11)
		if d.rewind.amplified:
			_ring(muzzle.lerp(dest, .056), age * .125)
	if d.struck or d.moved:
		_burst(dest, age / 11., .94, 23)
	_mesh.surface_end()


func _ring(point: Vector3, t: float) -> void:
	var radius := point.distance_to(_eye) * (.037 + t * .075)
	var previous := point + _right * radius
	for i: int in 24:
		var angle := (i + 1) * TAU / 24.
		var next := point + (_right * cos(angle) + _up * sin(angle)) * radius
		_streak(previous, next, radius * .14 * (1. - t), Color(1., .51, .02, .71))
		previous = next


func _arc(origin: Vector3, dest: Vector3, age: int) -> void:
	var prev := origin
	var gain := 1. - age * .104
	var side := origin.direction_to(dest).cross(origin.direction_to(_eye)).normalized()
	for i: int in 24:
		var t := pow((i + 1) / 24., 3.16)
		var pulse := i * 4.82 + age * .93
		var point := origin.lerp(dest, t)
		var depth := point.distance_to(_eye)
		point += side * sin(pulse) * depth * .012 * sin(t * PI)
		var r := gain * depth * (.0042 + .0017 * sin(pulse * .28))
		_streak(prev, point, r * 8., AURA)
		_streak(prev, point, r * 2.7, SURGE)
		_streak(prev, point, r, CORE)
		if i % 4 == 0:
			_streak(prev, point + side * r * 7., r * .72, SURGE)
		prev = point


func _burst(p: Vector3, t: float, size: float, count: int) -> void:
	for i: int in count:
		var w := i * TAU / count
		var dir := _right * cos(w) + _up * sin(w)
		var len := size * (.58 + .35 * sin(i * 1.77))
		var a := p + dir * t * len
		var b := a + dir * len * .69 * (1. - t)
		var radius := size * .033 * (1. - t) * (1. + .5 * sin(w * 3.))
		_streak(a, b, radius * 4., AURA)
		_streak(a, b, radius, CORE if i % 3 else SURGE)
		_streak(b, b + dir * len * .294, radius * .37, SURGE)


func _streak(a: Vector3, b: Vector3, r: float, tone: Color) -> void:
	var side := (b - a).cross(_eye - a).normalized() * r
	_mesh.surface_set_color(tone)
	_mesh.surface_add_vertex(a - side)
	_mesh.surface_add_vertex(b - side * .37)
	_mesh.surface_add_vertex(b + side * .37)
	_mesh.surface_add_vertex(a - side)
	_mesh.surface_add_vertex(b + side * .37)
	_mesh.surface_add_vertex(a + side)
