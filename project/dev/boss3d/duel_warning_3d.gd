class_name DuelWarning3D
extends MeshInstance3D
## Draw the remaining danger. Each moving leading edge samples the rig's world positions.
const SHAPES: Dictionary[StringName, int] = {
	&"drop": 0,
	&"rush": 1,
	&"pulse": 2,
	&"sort": 3,
	&"sweep": 4,
	&"clamp": 5,
	&"vent": 6,
	&"shear": 5,
	&"mailshot": 7,
	&"salvo": 7
}
var _shader: ShaderMaterial = ShaderMaterial.new()


func _init() -> void:
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = Vector2(64, 64)
	mesh = plane
	position.y = .038
	_shader.shader = preload("res://dev/servo3d/hazard.gdshader")
	material_override = _shader
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func visible_for(d: DuelState3D) -> bool:
	var id: StringName = d.move.id
	return (
		d.show_areas
		and d.tick >= d.INTRO
		and not d.ended()
		and not d.broken
		and not d.reply_spent()
		and -d.left <= DuelThreat3D.last(id)
		and (id != &"pulse" or d.left > 0)
	)


func project(d: DuelState3D) -> void:
	visible = visible_for(d)
	var id: StringName = d.move.id
	if not visible:
		return
	var windup: bool = id == &"pulse" and d.left > 0
	var center: Vector2 = d.boss if id == &"pulse" else d.target
	if id == &"sort":
		center = d.pattern.marks[1]
	_shader.set_shader_parameter(&"start", d.boss)
	_shader.set_shader_parameter(&"target", d.destination() if id == &"rush" else center)
	_shader.set_shader_parameter(&"attack", 0 if windup else SHAPES[id])
	_shader.set_shader_parameter(&"fill_amount", 1. - float(d.left) / d.duration)
	_shader.set_shader_parameter(&"reach", 3.6 if windup else d.move.reach)
	_shader.set_shader_parameter(&"wave", d.wave())
	_shader.set_shader_parameter(&"tick", float(d.tick))
	_shader.set_shader_parameter(&"axis", d.pattern.forward)
	_shader.set_shader_parameter(&"live", d.left <= 0)
	_shape(id, d)


func _shape(id: StringName, d: DuelState3D) -> void:
	match id:
		&"sort":
			_shader.set_shader_parameter(&"first", d.pattern.marks[0])
			_shader.set_shader_parameter(&"third", d.pattern.marks[2])
			_shader.set_shader_parameter(&"cadence", Vector2(d.left, DuelPattern3D.INTERVAL))
		&"sweep":
			_shader.set_shader_parameter(&"first", d.pattern.sweep_at(-d.left))
			_shader.set_shader_parameter(&"arc", d.pattern.side * DuelPattern3D.ARC)
			_shader.set_shader_parameter(&"arm", d.pattern.arm())
		&"mailshot", &"salvo":
			_shader.set_shader_parameter(&"first", ServoReply3D.shot(d, 0, maxi(0, -d.left)))
			_shader.set_shader_parameter(&"third", ServoReply3D.shot(d, 0, ServoReply3D.FLIGHT))
			_shader.set_shader_parameter(&"arc", ServoReply3D.SPREAD if id == &"salvo" else 0.)
			_shader.set_shader_parameter(&"stop_at", ServoReply3D.PORT if id == &"salvo" else 0.)
		&"clamp", &"shear":
			_shader.set_shader_parameter(&"first", d.pattern.clamp_at(1, -d.left))
			_shader.set_shader_parameter(&"third", d.pattern.clamp_at(0, -d.left))
			_shader.set_shader_parameter(&"stop_at", d.pattern.stop())
		&"vent":
			_shader.set_shader_parameter(&"first", d.pattern.vent_tip())
			_shader.set_shader_parameter(&"stop_at", DuelPattern3D.THROAT)
