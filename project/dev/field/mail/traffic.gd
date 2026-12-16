class_name MailTraffic
extends Node3D
## Two pathfinders lead the player across the route. Airships pass at a
## constant height well beyond the course boundary.

var _scouts: Array[MeshInstance3D] = []
var _ships: Array[MeshInstance3D] = []
var _night: Array[Vector3] = []
var _amber: Array[Vector3] = []
var _trail := MeshInstance3D.new()
var _mesh := ImmediateMesh.new()
var _eye: Vector3


func _ready() -> void:
	var surface := MailMetal.enamel(true)
	surface.set_shader_parameter(&"grit", 3.)
	var model := MailFleet.new().airship()
	for i: int in 10:
		var airship := MailMetal.mount(self, model, surface)
		airship.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_ships.append(airship)
	for tone: Color in [MailMetal.BLUE, MailMetal.CITRUS]:
		var body := MailFleet.new().scout(tone)
		var pilot := MailMetal.mount(self, body, surface)
		_scouts.append(pilot)
	var wake := ShaderMaterial.new()
	wake.shader = preload("trail.gdshader")
	_trail.material_override = wake
	_trail.mesh = _mesh
	_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_trail)


func update(f: MailFlight, t: float, camera: Camera3D) -> void:
	_eye = camera.position
	for i: int in _ships.size():
		var jet := _ships[i]
		var s := 1. if i % 2 == 0 else -1.
		var p := Vector3(
			s * (92. - sin(t * .19) * 21.), 122. + 9. * sin(i * 4.86), -160. - i * 304.
		)
		jet.visible = absf(p.z - f.p.z) < 587.
		jet.position = p
		jet.rotation = Vector3(0, s * .389, .091 + sin(t * .4) * .042)
	_mesh.clear_surfaces()
	if f.tick > 0:
		_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in 2:
		var scout := _scouts[i]
		var history := _night if i == 0 else _amber
		var point := _point(f, i, t)
		var previous := history[0] if not history.is_empty() else point + Vector3.BACK
		var move := previous.direction_to(point)
		var heading := Vector3(move.y * .54, -move.x * .67, -move.x * .989)
		scout.rotation = scout.rotation.lerp(heading, .14)
		scout.position = point
		history.push_front(point)
		if history.size() > 69:
			@warning_ignore("return_value_discarded")
			history.pop_back()
		_ribbon(history, scout)
	if f.tick > 0:
		_mesh.surface_end()


func _point(f: MailFlight, i: int, t: float) -> Vector3:
	var z := f.p.z - (46. + i * 26. + 9.1 * sin(t * .79 + i * 2.7))
	var next := mini(f.index, MailChart.STOPS.size() - 1)
	if z < MailChart.STOPS[next].z and next < MailChart.STOPS.size() - 1:
		next += 1
	var center := MailChart.spine(next, z)
	var sweep := t * .574 + i * .74
	var dx := cos(sweep) * 18. + i * 5.1
	var dy := 5.4 + sin(t * .88 + i * .73) * 8.6 + i * 7.71
	return Vector3(center.x + dx, center.y + dy, z)


func _ribbon(history: Array[Vector3], scout: MeshInstance3D) -> void:
	var tail := scout.global_transform * Vector3(0, 0, 1.58)
	for i: int in range(1, history.size()):
		var h := i / 69.
		var to := history[i] + scout.global_basis.z * 1.62
		var side := (to - tail).cross(_eye - tail).normalized()
		var fade := smoothstep(11., 25., _eye.z - to.z)
		var tint := Color(.67, .89, 1., .81 * (1. - h) * fade)
		_lace(tail, to, side * .138, tint)
		var offset := Vector3.DOWN * .289 + Vector3.LEFT * .223
		_lace(tail + offset, to + offset, side * .068, Color(tint, tint.a * .65))
		_lace(tail, to, side * .442, Color(.165, .376, 1., .17 * (1. - h) * fade))
		tail = to


func _lace(a: Vector3, b: Vector3, edge: Vector3, tone: Color) -> void:
	_mesh.surface_set_color(tone)
	_mesh.surface_set_uv(Vector2(.5, .5))
	_mesh.surface_add_vertex(a - edge)
	_mesh.surface_add_vertex(b - edge)
	_mesh.surface_add_vertex(b + edge)
	_mesh.surface_add_vertex(a - edge)
	_mesh.surface_add_vertex(a + edge)
	_mesh.surface_add_vertex(b + edge)
