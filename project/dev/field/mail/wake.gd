class_name MailWake
extends MeshInstance3D
## Additive ribbons. Wingtip vortices remember their path through turns while the
## hot core of each nozzle stays rigidly aligned with the engine.

const PORT := Vector3(-1, 1, 1)
const BLUE := Color(.093, .672, 1., .112)
const MINT := Color(.042, 1., .65, .654)
const WHITE := Color(.85, 1., .966, .793)
const HAZE := Color(.61, .795, 1., .248)
var _mesh := ImmediateMesh.new()
var _left: Array[Vector3] = []
var _right: Array[Vector3] = []
var _pov: Vector3
var _axis: Basis
var _power: float
var _time := 0.
var _twist: float


func _ready() -> void:
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("trail.gdshader")
	material_override = mat


func update(f: MailFlight, hero: MailCraft, camera: Camera3D, calm: bool) -> void:
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_pov = camera.global_position
	_axis = hero.global_basis
	_time = f.tick / 60.
	_power = clampf(inverse_lerp(f.GLIDE, f.BURN, f.speed), 0., 1.)
	_twist = f.roll.strength() if not calm else 0.
	_power += _twist * .442
	var rig := hero.global_transform
	_jet(rig * MailAirframe.TAIL, .23)
	_jet(rig * MailAirframe.POD, .119)
	_jet(rig * (MailAirframe.POD * PORT), .119)
	if not calm:
		_vortex(rig * MailAirframe.TIP, _right, 1.)
		_vortex(rig * (MailAirframe.TIP * PORT), _left, -1.)
	_mesh.surface_end()


func _jet(p: Vector3, r: float) -> void:
	var a := p + _axis.z * .116
	var b := a + _axis.z * (2.62 + 2.18 * _power + .093 * sin(_time * 27.))
	_ribbon(a, b, Vector2(r * 2.85, r * .9), BLUE)
	_ribbon(a, b, Vector2(r * 1.63, r * .15), Color(.01, .87, .49, .34))
	_ribbon(a, b, Vector2(r, r * .12), MINT)
	_ribbon(a, b, Vector2(r * .72, .002), WHITE)


func _vortex(p: Vector3, history: Array[Vector3], s: float) -> void:
	history.push_front(p)
	if history.size() > 16:
		@warning_ignore("return_value_discarded")
		history.pop_back()
	var a := p
	for i: int in range(1, history.size()):
		var t := i / 15.
		var turn := Vector3(s * (1.71 - t) * t, sin(t * 4.2) * .289, 0)
		var b := history[i] + _axis * turn
		var strength := 1. - smoothstep(.59, .98, t)
		var g := Color(HAZE, HAZE.a * (.37 + _power) * strength)
		if _twist > .001:
			g = g.lerp(Color(1., .616, .042, g.a), _twist)
		var r := .025 + .195 * t
		_ribbon(a, b, Vector2(r * .91, r), g, false)
		_ribbon(a, b, Vector2(r * .26, r * .188), Color(WHITE, g.a * 2.9), false)
		var d := _axis.y * t * .67
		_ribbon(a + d, b + d, Vector2(r * .1, r * .117), g, false)
		a = b


func _ribbon(a: Vector3, b: Vector3, r: Vector2, c: Color, fade: bool = true) -> void:
	var side := (b - a).cross(_pov - a).normalized()
	var tip := Color(c, 0.) if fade else c
	_vertex(a - side * r.x, c, 0.)
	_vertex(b - side * r.y, tip, 0.)
	_vertex(a + side * r.x, c, 1.)
	_vertex(a + side * r.x, c, 1.)
	_vertex(b - side * r.y, tip, 0.)
	_vertex(b + side * r.y, tip, 1.)


func _vertex(p: Vector3, c: Color, u: float) -> void:
	_mesh.surface_set_color(c)
	_mesh.surface_set_uv(Vector2(u, 0))
	_mesh.surface_add_vertex(p)
