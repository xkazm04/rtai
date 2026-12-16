extends MeshInstance3D
## World-space pressure plume. A connected, pulsing hot core carries the jet,
## with faster scraps of slag, expansion rings and a short trail of cooling ash.
const WHITE := Color(2., 1.86, .98)
const LEMON := Color(1.82, 1., .11)
const ORANGE := Color(1., .25, .018)
const COAL := Color(.79, .04, .008, .78)
const DARK := Color(.23, .021, .015, .61)

var _plume := ImmediateMesh.new()
var _flame := ShaderMaterial.new()
var _eye: Vector3
var _end: Vector3
var _axis: Vector3
var _up: Vector3
var _side: Vector3
var _rivet: Vector3
var _camera: Vector3
var _t: float


func _init() -> void:
	top_level = true
	mesh = _plume
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flame.shader = preload("res://dev/boss3d/examples/kiln_heat.gdshader")


func animate(d: DuelState3D, rig: DuelRig3D) -> void:
	_plume.clear_surfaces()
	var age: int = -d.left
	var burst: bool = d.move.id == &"vent" and age > -58 and age < DuelPattern3D.FIRE + 19
	var strike: bool = d.move.id == &"clamp" and age > 0 and age < DuelPattern3D.CLOSE + 20
	if not (burst or strike) or d.ended() or d.broken or d.tick < d.INTRO:
		return
	_t = d.tick * SimClock.TICK_DT
	_rivet = DuelKit3D.at(d.player, 1.14 + d.height())
	var lens: Camera3D = get_viewport().get_camera_3d() if is_inside_tree() else null
	_camera = lens.global_position if lens else _rivet + Vector3(1., 5., 8.)
	_eye = rig.transform * (rig.body.transform * rig.eye_offset)
	_end = DuelKit3D.at(d.pattern.vent_tip(), .67) if burst else _clash(rig)
	_axis = _eye.direction_to(_end)
	_side = Vector3.UP.cross(_axis).normalized()
	_up = _axis.cross(_side)
	_flame.set_shader_parameter(&"nozzle", _eye)
	_flame.set_shader_parameter(&"axis", _axis)
	_flame.set_shader_parameter(&"worker", _rivet)
	_flame.set_shader_parameter(&"time_s", _t)
	_plume.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _flame)
	_plume.surface_set_uv(Vector2.ZERO)
	if strike:
		_clamp(d, rig, age)
	elif age < 0:
		_inhale(smoothstep(-58., 0., age))
	elif age <= DuelPattern3D.FIRE:
		_stream()
	else:
		_ash((age - DuelPattern3D.FIRE) / 19.)
	_plume.surface_end()


func _clamp(d: DuelState3D, rig: DuelRig3D, age: int) -> void:
	if age <= DuelPattern3D.CLOSE:
		for i: int in 2:
			var fist: Vector3 = rig.transform * rig.impacts[i].position
			var old: Vector2 = d.pattern.clamp_at(i, maxi(age - 4, 0))
			var drag: Vector3 = DuelKit3D.at(old - d.pattern.clamp_at(i, age))
			for k: int in 7:
				var jolt: float = .12 * sin(k * 1.1 + age * 1.4)
				var edge: Vector3 = _axis * (.76 + jolt) + Vector3.UP * (k * .197 - .56)
				_shard(fist + edge, drag * (1. + jolt), .044 + jolt * .18, WHITE, ORANGE)
	if age >= DuelPattern3D.CLOSE - 1:
		var u: float = (age - DuelPattern3D.CLOSE + 2.) / 22.
		_shower(_end, u, 2.6)
		if u < .44:
			_ring(_end, u * 3.6, .15 * (1. - u / .44))


func _clash(rig: DuelRig3D) -> Vector3:
	var center: Vector3 = rig.impacts[0].position.lerp(rig.impacts[1].position, .5)
	return rig.transform * (center + Vector3(0., .31, .87))


func _radial(a: float) -> Vector3:
	return _side * cos(a) + _up * sin(a)


func _inhale(heat: float) -> void:
	for i: int in 18:
		var u: float = fposmod(_t * 1.94 + i * .173, 1.)
		var ray: Vector3 = _radial(i * 2.39 + _t * 2.8)
		var p: Vector3 = _eye + ray * (1. - u) * 1.12 + _axis * (1. - u) * .63
		_shard(p, -ray * (.12 + heat * .26), .033 * heat, Color(ORANGE, u), LEMON)
	_ring(_eye + .12 * _axis, .36 + .42 * heat, .08 * heat)
	_ring(_eye + .08 * _axis, .14 + .13 * heat, .113 * heat)


func _stream() -> void:
	_core()
	for i: int in 48:
		var u: float = fposmod(i * .347 + _t * (1.71 + sin(i) * .24), 1.)
		var ray: Vector3 = _radial(i * 2.47 + _t * 3.)
		var size: float = .33 + smoothstep(0., .22, u) * .61
		var p: Vector3 = _eye.lerp(_end, u) + ray * size * (.6 + .32 * sin(i * 3.1))
		var drift: Vector3 = _axis * (1.9 + .8 * sin(i * 1.39)) + ray * .23
		var tint: Color = COAL if i % 3 == 0 else ORANGE
		_shard(p, drift * minf(1., (1. - u) * 8.), size * .095, LEMON, tint)
	for i: int in 4:
		var u: float = fposmod(_t * 1.68 + i * .25, 1.)
		_ring(_eye.lerp(_end, u), .37 + .65 * sqrt(u), .083)
	_ring(_eye + _axis * .14, .47, .12)
	_shower(_end, fposmod(_t * 2.5, 1.), .96)
	_ash(0.)


func _core() -> void:
	var a: Vector3 = _eye
	_plume.surface_set_uv(Vector2.RIGHT)
	var r: float = .32
	for i: int in 10:
		var u: float = (i + 1.) / 10.
		var b: Vector3 = _eye.lerp(_end, u)
		var radius: float = .32 + .51 * smoothstep(0., .21, u)
		for j: int in 8:
			var dir: Vector3 = _radial(j * PI * .25)
			var across: Vector3 = _radial((j + 1) * PI * .25)
			var color: Color = WHITE if j % 3 != 1 else LEMON
			_quad(a + r * dir, a + r * across, b + radius * across, b + radius * dir, color)
		a = b
		r = radius
	_plume.surface_set_uv(Vector2.ZERO)


func _ring(p: Vector3, radius: float, width: float) -> void:
	for j: int in 20:
		if j % 5 == 4:
			continue
		var angle: float = _t * 8. + j * TAU / 20.
		var a: Vector3 = p + _radial(angle) * radius
		var b: Vector3 = p + _radial(angle + TAU / 20.) * radius
		var extra: Vector3 = (_radial(angle) * .52 - _axis) * width
		_quad(a, b, b + extra, a + extra, LEMON)


func _shower(p: Vector3, age: float, size: float) -> void:
	for j: int in 39:
		var velocity := Vector3(sin(2.4 * j), .47 + absf(sin(4.3 * j)), cos(2.4 * j))
		velocity *= .94 + .38 * sin(j * 6.79)
		var at: Vector3 = p + velocity * size * age + Vector3.DOWN * size * age * age * 1.35
		var off: Vector3 = (velocity - 2.7 * age * Vector3.UP) * .43 * (1. - age)
		_shard(at, off, .035 * (1. - age), WHITE, LEMON if j % 3 == 0 else ORANGE)


func _ash(fade: float) -> void:
	for j: int in 68:
		var u: float = fposmod(j * .47 + _t * (1.44 + .19 * sin(j)), 1.)
		var ray: Vector3 = _radial(j * 2.39 + u * 1.43)
		var at: Vector3 = _eye.lerp(_end, u) + ray * (.66 + .53 * absf(cos(j)) + .47 * fade)
		at.y += .44 * fade
		var tint: Color = DARK if j % 4 == 0 else LEMON
		_shard(at, (_axis * .37 + ray * .056) * (1. - fade), .032 * (1. - fade), tint, ORANGE)


func _shard(p: Vector3, line: Vector3, width: float, head: Color, tail: Color) -> void:
	var cross: Vector3 = (_camera - p).cross(line).normalized() * width
	var center: Vector3 = p + line * .33
	_point(p, head)
	_point(center + cross, tail)
	_point(center - cross, tail)
	_point(center + cross, tail)
	_point(center - cross, tail)
	_point(p + line, Color(tail, .07))


func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	_plume.surface_set_color(col)
	_plume.surface_add_vertex(a)
	_plume.surface_add_vertex(b)
	_plume.surface_add_vertex(c)
	_plume.surface_add_vertex(a)
	_plume.surface_add_vertex(c)
	_plume.surface_add_vertex(d)


func _point(p: Vector3, tint: Color) -> void:
	_plume.surface_set_color(tint)
	_plume.surface_add_vertex(p)
