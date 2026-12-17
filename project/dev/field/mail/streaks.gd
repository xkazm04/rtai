class_name MailStreaks
extends MeshInstance3D
## Batch camera-facing ribbons and flares on the additive layer. Soot has
## its own alpha-blended surface, opened only while a wreck is smoking.

var _mesh := ImmediateMesh.new()
var _smoke := ImmediateMesh.new()
var _ash := ShaderMaterial.new()
var _smoking: bool
var _pov: Vector3
var _eye: Basis


func _ready() -> void:
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	mat.shader = preload("trail.gdshader")
	material_override = mat
	_ash.shader = preload("plume.gdshader")
	_ash.render_priority = -1
	@warning_ignore("return_value_discarded")
	MailMetal.mount(self, _smoke, _ash)


func _begin(camera: Camera3D, t: float) -> void:
	_smoking = false
	_smoke.clear_surfaces()
	_ash.set_shader_parameter(&"clock", t)
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_pov = camera.global_position
	_eye = camera.global_basis


func _end() -> void:
	_mesh.surface_end()
	if _smoking:
		_smoke.surface_end()


func _plume(path: Array[Vector3], age: int) -> void:
	var total := mini(path.size(), age)
	for i: int in range(total - 1, 0, -3):
		var p := path[i]
		var depth := _pov.z - p.z
		if depth < 11.:
			continue
		var u := i / 34.
		var r := 2.52 + u * 3.646
		var v := p + Vector3(sin(.833 * i + age * .041) * .46, u * 2.9, 0.)
		var tone := Color(1. - u, .7 * u, .0, .837 * (1. - u) * smoothstep(11., 23., depth))
		_puff(v, r, tone)


func _fireball(p: Vector3, age: int, variation: int) -> void:
	var age_s := age / 60.
	var cool := 1. - smoothstep(.16, .86, age_s)
	var grow := sqrt(age_s + .013)
	for i: int in 7:
		var v := i * 2.74 + variation * 1.638
		var distance := 4.42 + sin(i) * 1.73
		var a := Vector3(sin(v) * distance, cos(v) * distance, 5.51 + sin(v * 4.76) * 2.6)
		var center := p + a * grow + Vector3.BACK * (age_s * age_s) * 26.
		var strength := smoothstep(13., 28., _pov.z - center.z)
		var size := 1.13 + grow * (4.38 + cos(v) * 1.47)
		var tint := Color(.57 + .43 * cool, .0, .1 + .816 * i / 7., .83 * cool * strength)
		_puff(center, size, tint)


func _puff(v: Vector3, r: float, tone: Color) -> void:
	if tone.a < .01:
		return
	if not _smoking:
		_smoke.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		_smoking = true
	var a := _eye.x * r
	var b := _eye.y * r
	_soot(v - a - b, Vector2.ZERO, tone)
	_soot(v + a - b, Vector2.RIGHT, tone)
	_soot(v + a + b, Vector2.ONE, tone)
	_soot(v - a - b, Vector2.ZERO, tone)
	_soot(v + a + b, Vector2.ONE, tone)
	_soot(v - a + b, Vector2.DOWN, tone)


func _soot(p: Vector3, uv: Vector2, tone: Color) -> void:
	_smoke.surface_set_color(tone)
	_smoke.surface_set_uv(uv)
	_smoke.surface_add_vertex(p)


func _ribbon(a: Vector3, b: Vector3, r: Vector2, c: Color, fade: bool = true) -> void:
	var side := (b - a).cross(_pov - a).normalized()
	var tip := Color(c, .0) if fade else c
	_vertex(a - side * r.x, c, 0.)
	_vertex(b - side * r.y, tip, 0.)
	_vertex(a + side * r.x, c, 1.)
	_vertex(a + side * r.x, c, 1.)
	_vertex(b - side * r.y, tip, 0.)
	_vertex(b + side * r.y, tip, 1.)


func _flare(p: Vector3, r: float, c: Color) -> void:
	var a := _eye.x * r
	var b := _eye.y * r
	_vertex(p - a - b, c, 0., 1.)
	_vertex(p + a - b, c, 1., 1.)
	_vertex(p + a + b, c, 1., 2.)
	_vertex(p - a - b, c, 0., 1.)
	_vertex(p + a + b, c, 1., 2.)
	_vertex(p - a + b, c, 0., 2.)


func _vertex(p: Vector3, c: Color, u: float, v: float = .0) -> void:
	_mesh.surface_set_color(c)
	_mesh.surface_set_uv(Vector2(u, v))
	_mesh.surface_add_vertex(p)
