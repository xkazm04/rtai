extends Node3D

var _floor: ShaderMaterial = ShaderMaterial.new()
var _paper: ShaderMaterial = ShaderMaterial.new()
var _blades: ShaderMaterial = ShaderMaterial.new()
var _feet: Array[Node3D] = []
var _alarm: float = 0.
var _visor: ShaderMaterial


func setup(deck: MeshInstance3D, armor: Array[ShaderMaterial], _camera: Camera3D) -> void:
	_floor.shader = preload("res://dev/servo3d/deck.gdshader")
	deck.material_override = _floor
	var sky_mat: ShaderMaterial = ShaderMaterial.new()
	sky_mat.shader = preload("res://dev/servo3d/horizon.gdshader")
	sky_mat.set_shader_parameter(&"sunset", preload("res://dev/servo3d/sunset.png"))
	var env: Environment = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("ac8ba2")
	env.ambient_light_energy = .66
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun: DirectionalLight3D = DirectionalLight3D.new()
	add_child(sun)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.
	sun.shadow_blur = .68
	sun.look_at(Vector3(.54, -.4, .81))
	sun.light_color = Color("ffdab0")
	sun.light_energy = 1.65
	var roof: CarbonRoof = CarbonRoof.new()
	add_child(roof)
	var steel: ShaderMaterial = armor[1].duplicate() as ShaderMaterial
	steel.next_pass = null
	roof.build(steel)
	_prepare(armor[1])


func _prepare(coat: ShaderMaterial) -> void:
	_blades.shader = preload("res://dev/servo3d/carbon/vanes.gdshader")
	for obj: MeshInstance3D in get_parent().find_children("*", "MeshInstance3D", true, false):
		if obj.is_in_group(&"Rotor"):
			var lens: MeshInstance3D = MeshInstance3D.new()
			var plate: PlaneMesh = PlaneMesh.new()
			plate.size = Vector2(2.07, 2.07)
			lens.mesh = plate
			lens.position.y = .284
			lens.material_override = _blades
			lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			obj.add_child(lens)
		if obj.is_in_group(&"Hub"):
			_visor = coat.duplicate() as ShaderMaterial
			_visor.set_shader_parameter(&"scanner", true)
			obj.material_override = _visor
		if obj.is_in_group(&"Claw"):
			_feet.append(obj)
	_receipts()


func update(duel: DeliveryDuel) -> void:
	_alarm = move_toward(_alarm, 1. if duel.phase == 2 else 0., .02)
	_floor.set_shader_parameter(&"player", duel.player)
	_floor.set_shader_parameter(&"hub", duel.boss)
	_floor.set_shader_parameter(&"heat", _alarm)
	_floor.set_shader_parameter(&"height", duel.height())
	_visor.set_shader_parameter(&"alarm", _alarm)
	_visor.set_shader_parameter(&"flash", smoothstep(6, 10, duel.recoil))
	_blades.set_shader_parameter(&"speed", 0. if duel.hull == 0 else .44 if duel.broken else .91)
	if _feet.size() == 2:
		_floor.set_shader_parameter(&"left", _feet[0].global_position)
		_floor.set_shader_parameter(&"right", _feet[1].global_position)
	_paper.set_shader_parameter(&"time", (duel.tick - duel.approach) * SimClock.TICK_DT)


func _receipts() -> void:
	var strip: PlaneMesh = PlaneMesh.new()
	strip.size = Vector2(.134, .361)
	strip.subdivide_depth = 8
	var mesh: MultiMesh = MultiMesh.new()
	mesh.transform_format = MultiMesh.TRANSFORM_3D
	mesh.mesh = strip
	mesh.instance_count = 48
	mesh.custom_aabb = AABB(Vector3(-25, -2, -25), Vector3(50, 16, 50))
	for i: int in mesh.instance_count:
		mesh.set_instance_transform(i, Transform3D.IDENTITY)
	var notes: MultiMeshInstance3D = MultiMeshInstance3D.new()
	notes.multimesh = mesh
	_paper.shader = preload("res://dev/servo3d/carbon/receipt.gdshader")
	notes.material_override = _paper
	add_child(notes)
