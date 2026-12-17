extends Node3D
## Pools of gold mark the face, the stage and each job. Green and violet shafts
## come through the water and from the upper gallery. A single high key casts
## stable shadows across the whole island.

const Lens = preload("res://dev/field/lens.gd")
const HONEY := Color("ffaf61")
const DEEP := Color("559eff")
const AQUA := Color("2de2de")
const JAZZ := Color("e166fb")


func install(camera: Camera3D) -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("20102e")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9b90da")
	env.ambient_light_energy = .161
	# Live enamel already reflects the painted gallery. The offline pass can
	# trace additional glints from nearby objects on the screen.
	env.ssr_enabled = Lens.offline()
	env.ssr_max_steps = 32
	env.ssao_enabled = true
	env.ssao_radius = .79
	env.ssao_intensity = 3.17
	env.ssao_light_affect = .72
	_grade(env)
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 8.15
	env.fog_depth_end = 51.08
	env.fog_depth_curve = 1.39
	env.fog_light_color = Color("332244")
	env.fog_density = .699
	env.fog_sky_affect = .058
	_haze(env)
	camera.environment = env
	_depth(camera)
	_key()
	_booth()
	_stage()
	_market()


func _grade(env: Environment) -> void:
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.137
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.078
	env.adjustment_saturation = 1.096
	env.tonemap_white = 4.12
	env.glow_enabled = true
	env.glow_intensity = .351
	env.glow_hdr_threshold = .988
	env.glow_hdr_scale = .821
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE


func _depth(camera: Camera3D) -> void:
	var focus := CameraAttributesPractical.new()
	focus.dof_blur_far_enabled = true
	focus.dof_blur_far_distance = 13.79
	focus.dof_blur_far_transition = 13.5
	focus.dof_blur_amount = .045
	camera.attributes = focus


func _haze(env: Environment) -> void:
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = .0079
	env.volumetric_fog_albedo = Color("ac8fbc")
	env.volumetric_fog_ambient_inject = .214
	env.volumetric_fog_emission = Color("150d29")
	env.volumetric_fog_emission_energy = .12
	env.volumetric_fog_anisotropy = .311
	env.volumetric_fog_length = 36.
	env.volumetric_fog_detail_spread = 1.487
	env.volumetric_fog_temporal_reprojection_enabled = false


func _key() -> void:
	var lamp := DirectionalLight3D.new()
	add_child(lamp)
	lamp.rotation_degrees = Vector3(-58, -37, 0)
	lamp.light_color = Color("ffe3bf")
	lamp.light_energy = .712
	lamp.light_specular = .35
	lamp.light_volumetric_fog_energy = .269
	lamp.shadow_enabled = true
	lamp.directional_shadow_max_distance = 36.
	if not Lens.offline():
		lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		lamp.directional_shadow_max_distance = 25.
	lamp.shadow_blur = 1.19
	lamp.shadow_normal_bias = .424
	lamp.shadow_bias = .032
	var wash := DirectionalLight3D.new()
	add_child(wash)
	wash.rotation_degrees = Vector3(-21, 143, 0)
	wash.light_color = Color("81dbec")
	wash.light_energy = .68
	wash.light_specular = .361
	wash.light_volumetric_fog_energy = .359


func _booth() -> void:
	_spot(Vector3(-2.2, 6.21, 9.92), Vector3(1.34, 1.46, 7.82), Color("ffd685"), 8.62, 33.)
	_spot(Vector3(5., 5., 4.66), Vector3(2., 1.9, 7.1), JAZZ, 5.7, 37.)
	_pool(Vector3(2.33, 1.4, 9.91), HONEY, 2.19, 3.8)
	_pool(Vector3(-3.48, 1.42, 8.86), JAZZ, 1.92, 3.7)
	_pool(Vector3(.001, .6, 4.626), AQUA, 3.7, 5.78)
	_pool(Vector3(-4.37, 3., 6.08), HONEY, 2.7, 4.48)


func _stage() -> void:
	_spot(Vector3(-.84, 5.55, 1.76), Vector3(.74, .66, -.12), HONEY, 6.7, 31.)
	_pool(Vector3(1.426, 2.03, -1.02), JAZZ, 3.7, 4.)
	_pool(Vector3(2.902, .06, 1.05), AQUA, 2.81, 3.48)
	_pool(Vector3(-4.603, 1., 1.732), HONEY, 2.51, 3.77)
	_pool(Vector3(-2., .77, -2.52), AQUA, 2.068, 3.46)


func _market() -> void:
	_spot(Vector3(-7., 6.73, -6.76), Vector3(-4.5, 1.3, -10.35), HONEY, 7.2, 36.)
	_spot(Vector3(-13.89, 6.57, -12.41), Vector3(-15., 1., -15.6), HONEY, 7., 31.)
	_spot(Vector3(-18.09, 6.81, -6.46), Vector3(-19., .86, -7.5), DEEP, 4.27, 38.)
	_spot(Vector3(2.15, 5.75, -14.19), Vector3(4., 1.21, -16.9), HONEY, 5.91, 33.)
	_pool(Vector3(-19., 2.54, -9.369), AQUA, 2.35, 4.35)
	_pool(Vector3(-20., .95, -6.17), HONEY, 2.78, 4.6)
	_pool(Vector3(-13.56, 1.04, -17.28), AQUA, 2.31, 4.44)
	_pool(Vector3(5.96, 1.1, -18.84), JAZZ, 3.17, 4.58)
	_pool(Vector3(-11.47, 1.34, -11.15), JAZZ, 2.13, 4.93)
	_pool(Vector3(-10.67, 2.641, -15.34), HONEY, 2.32, 4.521)
	_pool(Vector3(-5.914, 1.52, -6.476), HONEY, 1.613, 2.654)
	_pool(Vector3(-5.41, 2.59, -12.85), JAZZ, 2.35, 4.63)
	_pool(Vector3(-8.57, 2.18, -6.01), HONEY, 2.88, 5.04)
	_pool(Vector3(1.39, 1.53, -11.13), Color("b762ff"), 2.46, 5.)
	_pool(Vector3(6.76, 2.4, -5.51), HONEY, 2.67, 5.56)
	_pool(Vector3(-1.589, .667, -17.87), AQUA, 2.24, 5.76)


func _pool(p: Vector3, color: Color, energy: float, reach: float) -> void:
	var lamp := OmniLight3D.new()
	add_child(lamp)
	lamp.position = p
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.omni_attenuation = 1.26
	lamp.light_specular = .314
	lamp.light_volumetric_fog_energy = .332


func _spot(p: Vector3, aim: Vector3, color: Color, energy: float, angle: float) -> void:
	var lamp := SpotLight3D.new()
	add_child(lamp)
	lamp.position = p
	lamp.look_at(aim)
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.spot_range = p.distance_to(aim) * 1.52
	lamp.shadow_enabled = true
	lamp.light_volumetric_fog_energy = 3.32
	lamp.shadow_blur = 1.44
	lamp.shadow_normal_bias = .314
	lamp.shadow_bias = .041
	lamp.spot_angle = angle
	lamp.light_specular = .38
	lamp.spot_angle_attenuation = 1.33
	lamp.spot_attenuation = .975
