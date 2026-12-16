class_name MailHorizon
extends Node3D
## The cloud painting is shared with Express Blue. Water stays in world space.

var _sea := ShaderMaterial.new()
var _sheet: MeshInstance3D


func setup(camera: Camera3D) -> void:
	var dome := ShaderMaterial.new()
	dome.shader = preload("dome.gdshader")
	dome.set_shader_parameter(&"blue", preload("res://dev/servo3d/express/cumulus.png"))
	var env := Environment.new()
	env.sky = Sky.new()
	env.sky.sky_material = dome
	env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("acc8ff")
	env.ambient_light_energy = .1
	env.glow_enabled = true
	env.glow_intensity = .834
	env.glow_strength = .915
	env.glow_bloom = .014
	env.ssao_enabled = true
	env.ssao_radius = .47
	env.ssao_light_affect = .8
	env.ssao_intensity = 2.1
	camera.environment = env
	_daylight()
	var plane := PlaneMesh.new()
	plane.size = Vector2(2350., 1560.)
	_sea.shader = preload("sea.gdshader")
	_sheet = MailMetal.mount(self, plane, _sea)
	_sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func update(camera: Camera3D, clock: float) -> void:
	_sheet.position = Vector3(0., -.23, camera.position.z - 489.)
	_sea.set_shader_parameter(&"clock", clock)


func _daylight() -> void:
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-52, 37, 0)
	sun.directional_shadow_max_distance = 248.
	sun.shadow_enabled = true
	sun.shadow_blur = .49
	sun.shadow_bias = .015
	sun.shadow_normal_bias = .58
	sun.directional_shadow_split_1 = .055
	sun.directional_shadow_split_2 = .201
	sun.directional_shadow_split_3 = .49
