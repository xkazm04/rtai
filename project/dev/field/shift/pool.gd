extends RefCounted
## Pools of ambient occlusion below the rigid meshes keep tiny parts grounded
## in the half-lit deck, including when a spot does not cast its own shadow.


static func cast(
	parent: Node3D, size: Vector2, center: Vector2 = Vector2.ZERO, strength: float = .83
) -> void:
	var shape := PlaneMesh.new()
	shape.size = size
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://dev/field/shift/pool.gdshader")
	ink.set_shader_parameter(&"strength", strength)
	ink.render_priority = -4
	var mesh := ShiftKit01.mount(parent, shape, ink, Vector3(center.x, .007, center.y))
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
