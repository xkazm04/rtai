extends MeshInstance3D
## The hot slag ridge *is* the live pulse. No forecast, no floor decal. Spread the
## grid around the contact circle in the vertex shader so only the rim is drawn.
var _slag := ShaderMaterial.new()


func _init() -> void:
	top_level = true
	visible = false
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := PlaneMesh.new()
	ring.size = Vector2(2., 2.)
	ring.subdivide_width = 191
	ring.subdivide_depth = 7
	mesh = ring
	_slag.shader = preload("res://dev/boss3d/examples/kiln_slag.gdshader")
	material_override = _slag


func animate(d: DuelState3D) -> void:
	visible = (
		d.move.id == &"pulse"
		and d.tick >= d.INTRO
		and d.left <= 0
		and -d.left <= DuelThreat3D.last(d.move.id)
		and not d.broken
		and not d.ended()
	)
	if not visible:
		return
	position = DuelKit3D.at(d.boss)
	var span: float = d.wave() + d.move.reach
	custom_aabb = AABB(Vector3(-span, 0., -span), Vector3(2. * span, 1., 2. * span))
	_slag.set_shader_parameter(&"front", Vector3(d.wave(), d.move.reach, DuelThreat3D.CLEAR))
