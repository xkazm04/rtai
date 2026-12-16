class_name MailRoute
extends MeshInstance3D
## Wisps travel from one ring to the next along two curved streamlines.
## Build the ribbons once, then use the flight clock for their moving highlights.

var _sheet := ImmediateMesh.new()
var _mat := ShaderMaterial.new()


func _ready() -> void:
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh = _sheet
	_mat.shader = preload("light.gdshader")
	material_override = _mat
	_sheet.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(1, MailChart.STOPS.size()):
		_link(i, false, -1.)
		_link(i, false, 1.)
		if i in MailChart.VIOLET or i - 1 in MailChart.VIOLET:
			_link(i, false, .0, true)
		if MailChart.FORKS.has(i):
			_link(i, true, 0.)
	_sheet.surface_end()


func update(f: MailFlight, calm: bool) -> void:
	_mat.set_shader_parameter(&"clock", 0. if calm else f.tick / 60.)
	_mat.set_shader_parameter(&"travel", -f.p.z)


func _at(i: int, u: float, gold: bool, side: float, hatch: bool) -> Vector3:
	var a := MailChart.target(i - 1)
	var b := MailChart.target(i, gold)
	if hatch:
		if i in MailChart.VIOLET:
			b = MailChart.under(i)
		else:
			a = MailChart.under(i - 1)
	var p := a.bezier_interpolate(a + Vector3.FORWARD * 42., b + Vector3.BACK * 42., b, u)
	var r := 4.6 * sin(u * PI) * side
	var turn := i * .74 + u * 5.7
	return p + Vector3(cos(turn) * r, -2. + sin(turn) * r, 0)


func _link(i: int, gold: bool, side: float, hatch: bool = false) -> void:
	var tint := Color(.164, .98, 1., .32) if not gold else Color(1., .758, .169, .28)
	if hatch:
		tint = Color(1., .263, .84, .429)
	_sheet.surface_set_color(tint)
	var prior := _at(i, .066, gold, side, hatch)
	var edge := Vector3.UP
	for j: int in range(1, 37):
		var u := .066 + .838 * j / 36.
		var point := _at(i, u, gold, side, hatch)
		var rot := side * sin(3. * u)
		var after := Vector3(sin(rot), cos(rot), 0) * (1.26 + sin(7. * u) * .67)
		_vertex(prior - edge, 0.)
		_vertex(prior + edge, 1.)
		_vertex(point + after, 1.)
		_vertex(prior - edge, 0.)
		_vertex(point + after, 1.)
		_vertex(point - after, 0.)
		prior = point
		edge = after


func _vertex(p: Vector3, u: float) -> void:
	_sheet.surface_set_uv(Vector2(u, -p.z))
	_sheet.surface_add_vertex(p)
