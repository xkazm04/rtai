extends MultiMeshInstance3D
## A small fan of droplets thrown from each tyre footprint in the wet.
## The whole spray is one draw. Its clock and wheel loads come from the race.
const PER_TYRE := 79
var _water := ShaderMaterial.new()


func _ready() -> void:
	var spray := MultiMesh.new()
	spray.transform_format = MultiMesh.TRANSFORM_3D
	spray.use_custom_data = true
	spray.mesh = QuadMesh.new()
	spray.instance_count = 2 * PER_TYRE
	for i: int in spray.instance_count:
		var side: float = -1. if i < PER_TYRE else 1.
		var axle := Vector3(side * 1.409, .049, 1.738)
		spray.set_instance_transform(i, Transform3D(Basis.IDENTITY, axle))
		var jitter := Color(
			fposmod(i * .618034, 1.),
			fposmod(i * .451321, .999),
			fposmod(i * .28743, .999),
			.5 * side + .5
		)
		spray.set_instance_custom_data(i, jitter)
	spray.custom_aabb = AABB(Vector3(-5., -.36, .86), Vector3(10., 2.5, 6.42))
	multimesh = spray
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_water.shader = preload("res://dev/field/exit/spray.gdshader")
	_water.set_shader_parameter(&"stone", preload("res://dev/field/exit/wet_street.png"))
	material_override = _water


func sync(race: ExitChase04, calm: bool) -> void:
	visible = not calm and race.lift < .196 and race.speed > 15.
	if not visible:
		return
	var grip: ExitGrip04 = race.grip
	var splash: float = grip.scrub * .51 + .62 * smoothstep(0., 14., race.landing)
	var volume: float = smoothstep(15., 43., race.speed) + splash
	var lean: float = .031 * grip.slide - .048 * grip.spin
	var wet := Vector4(volume, lean, grip.pedal + .4 * grip.hand, race.tick * SimClock.TICK_DT)
	_water.set_shader_parameter(&"contact", Vector2(race.x, race.s))
	_water.set_shader_parameter(&"flow", wet)
