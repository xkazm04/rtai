class_name RelayBatch
extends RefCounted
## A repeated box profile keeps a yard of hand-placed structures to one draw per moving group.
const DARK: Color = Color("233136")
const STEEL: Color = Color("696961")
const IRON: Color = Color("464f51")
const LIGHT: Color = Color("ff922c", .25)
const LIVERY: Color = Color("fcaa28", .75)

var _forms: Array[Transform3D] = []
var _colors: Array[Color] = []


func box(p: Vector3, size: Vector3, color: Color, axes: Basis = Basis.IDENTITY) -> void:
	_forms.append(Transform3D(axes * Basis.from_scale(size), p))
	_colors.append(color.srgb_to_linear())


func bar(a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var direction: Vector3 = (a - b).normalized()
	var along: Vector3 = Vector3.UP if absf(direction.y) < .99 else Vector3.RIGHT
	var axes: Basis = Basis.looking_at(direction, along)
	box(a.lerp(b, .5), Vector3(width, width, a.distance_to(b)), color, axes)


func attach(parent: Node3D, mat: ShaderMaterial, casts: bool = false) -> void:
	var views: MultiMesh = MultiMesh.new()
	views.transform_format = MultiMesh.TRANSFORM_3D
	views.use_colors = true
	views.mesh = BoxMesh.new()
	views.instance_count = _forms.size()
	for i: int in _forms.size():
		views.set_instance_transform(i, _forms[i])
		views.set_instance_color(i, _colors[i])
	var frame: MultiMeshInstance3D = MultiMeshInstance3D.new()
	frame.multimesh = views
	frame.material_override = mat
	if not casts:
		frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(frame)
