class_name RelayTrails02
extends MeshInstance3D
## Short tapered filaments show which way the loose wheels are going.
## Every contact with the moving deck can kick up a small spray.

const HOT := Color(1., .241, .019, .56)
const COOL := Color(.012, .581, 1., .19)
const SPARK := Color(1., .809, .243, .8)

var _mesh := ImmediateMesh.new()
var _eye: Vector3
var _empty: bool


func _ready() -> void:
	mesh = _mesh
	var mat := ShaderMaterial.new()
	mat.shader = preload("current.gdshader")
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func update(parts: RelayScrap02, eye: Vector3, calm: bool) -> void:
	visible = false
	if calm:
		return
	_mesh.clear_surfaces()
	_empty = true
	_eye = eye
	for i: int in parts.pool.size():
		var shard := parts.pool[i]
		var arc := shard.arc
		if not arc.alive:
			continue
		if arc.sparks > 0:
			_shower(arc, i)
		if arc.age < 2 or arc.age >= 22 or arc.velocity.length_squared() < 5.2:
			continue
		var strength := arc.scale * (1. - arc.age / 22.)
		var p := arc.pose.origin
		var tail := arc.velocity * (.124 + .051 * sin(i)) * strength
		var thickness := (.021 + arc.radius * .131) * strength
		var tone := HOT if i % 4 else COOL
		_stream(p, p - tail, thickness, tone)
		_stream(p, p - tail * .714, thickness * .47, SPARK)
	if not _empty:
		_mesh.surface_end()
		visible = true


func _shower(arc: RelayFall02, index: int) -> void:
	var age := (7. - arc.sparks) / 7.
	var p := arc.pose.origin - Vector3.UP * arc.radius
	for k: int in 6:
		var theta := (k + index) * 2.418
		var reach := .513 + .224 * sin(theta)
		var heading := Vector3(sin(theta), sin(age * PI), cos(theta))
		var v := p + heading * reach * age
		_stream(v, v + heading * (1. - age) * reach * .542, .021 * arc.scale, SPARK)


func _stream(a: Vector3, b: Vector3, width: float, color: Color) -> void:
	if _empty:
		_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		_empty = false
	var side := (b - a).cross(_eye - a).normalized() * width
	_mesh.surface_set_color(color)
	_mesh.surface_add_vertex(a - side)
	_mesh.surface_add_vertex(a + side)
	_mesh.surface_set_color(Color(color, .019))
	_mesh.surface_add_vertex(b)
