extends Node3D
## Night Dispatch. The rain, splash normals and lightning use the combat clock so hit-stop
## also catches the rain in midair.
var _deck: ShaderMaterial = ShaderMaterial.new()
var _rain: ShaderMaterial = ShaderMaterial.new()
var _moon: DirectionalLight3D
var _glow: OmniLight3D
var _mist: DispatchWash = DispatchWash.new()


func setup(deck: MeshInstance3D, armor: Array[ShaderMaterial], camera: Camera3D) -> void:
	_deck.shader = preload("res://dev/servo3d/night/deck.gdshader")
	deck.material_override = _deck
	for mat: ShaderMaterial in armor:
		mat.shader = preload("res://dev/servo3d/night/armor.gdshader")
		mat.next_pass = null
	camera.environment = _atmosphere()
	add_child(DispatchGantries.new().build())
	_lights()
	_key()
	_rainfall()
	add_child(_mist)
	_mist.setup()


func update(duel: DeliveryDuel) -> void:
	var t: float = duel.tick * SimClock.TICK_DT
	_mist.animate(t, duel.hull > 0)
	_deck.set_shader_parameter(&"time_s", t)
	_deck.set_shader_parameter(&"player", duel.player)
	_deck.set_shader_parameter(&"boss", duel.boss)
	_rain.set_shader_parameter(&"time_s", t)
	_glow.position = (
		DeliveryKit.at(duel.player, 1.3) + DeliveryKit.at(duel.player.direction_to(duel.boss)) * .63
	)
	_glow.light_energy = .25 + 2.8 * float(duel.parry > 0) + duel.burst * .2
	var storm: float = fposmod(t + 2.35, 12.7)
	_moon.light_energy = 2.42 + (1. - smoothstep(.0, .44, storm)) * 2.35


func _atmosphere() -> Environment:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = preload("res://dev/servo3d/night/sky.gdshader")
	mat.set_shader_parameter(&"clouds", preload("res://dev/servo3d/night/sky.png"))
	var env: Environment = Environment.new()
	env.sky = Sky.new()
	env.sky.sky_material = mat
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9ab7e4")
	env.ambient_light_energy = .33
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = .81
	env.tonemap_white = 4.
	env.fog_enabled = true
	env.fog_density = .010
	env.fog_light_color = Color("304975")
	env.fog_light_energy = .67
	env.fog_sky_affect = .09
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = .004
	env.volumetric_fog_length = 43
	env.volumetric_fog_sky_affect = .12
	env.volumetric_fog_ambient_inject = .14
	env.glow_enabled = true
	env.glow_intensity = 1.17
	env.glow_strength = .93
	env.glow_hdr_threshold = .99
	env.glow_hdr_scale = 1.6
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.ssao_enabled = true
	env.ssao_radius = .76
	env.ssao_intensity = 2.
	env.ssr_enabled = true
	return env


func _lights() -> void:
	_moon = DirectionalLight3D.new()
	add_child(_moon)
	_moon.rotation_degrees = Vector3(-37, 142, 0)
	_moon.light_color = Color("a5caff")
	_moon.light_energy = 2.1
	_moon.shadow_enabled = true
	_moon.directional_shadow_max_distance = 43.
	_moon.light_volumetric_fog_energy = .14
	_moon.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_glow = OmniLight3D.new()
	add_child(_glow)
	_glow.light_color = Color("43fcea")
	_glow.omni_range = 2.18
	_glow.light_energy = .36
	_glow.light_volumetric_fog_energy = .2
	for i: int in 4:
		var light: SpotLight3D = SpotLight3D.new()
		add_child(light)
		var radial: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * (i + .65) / 4.)
		light.position = radial * 21.4 + Vector3.UP * 8.83
		light.look_at(radial * 5., Vector3.UP)
		light.light_color = Color("ffaf5e")
		light.spot_range = 30.
		light.spot_angle = 27.
		light.spot_angle_attenuation = 1.4
		light.light_energy = 10.
		light.light_size = .41
		light.light_specular = .53
		light.light_volumetric_fog_energy = .42


func _key() -> void:
	var rim: DirectionalLight3D = DirectionalLight3D.new()
	add_child(rim)
	rim.rotation_degrees = Vector3(-21, -71, 0)
	rim.light_color = Color("ffc477")
	rim.light_energy = .62
	rim.light_volumetric_fog_energy = 0.
	rim.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	rim.shadow_enabled = true
	rim.directional_shadow_max_distance = 36.


func _rainfall() -> void:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = QuadMesh.new()
	mm.instance_count = 26000
	for i: int in mm.instance_count:
		mm.set_instance_transform(i, Transform3D.IDENTITY)
	mm.custom_aabb = AABB(Vector3(-29, -1, -29), Vector3(58, 18, 58))
	var item: MultiMeshInstance3D = MultiMeshInstance3D.new()
	item.multimesh = mm
	_rain.shader = preload("res://dev/servo3d/night/rain.gdshader")
	item.material_override = _rain
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
