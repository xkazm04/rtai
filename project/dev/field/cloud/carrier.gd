class_name CloudCarrier03
extends Node3D
## A cantilever flight deck. The outer spar, lamps and intake nacelles
## continue below the walking surface so swings can carry us over the edge.

const RIGHT_EDGE := Vector3(.732, 0, -.681)
const OUT := Vector3(.681, 0, .732)

var _paint := CloudMetal03.enamel(false)
var _floor := ShaderMaterial.new()
var _sun := DirectionalLight3D.new()
var _sky := Sky.new()
var _drift: bool
var _mail: Array[MeshInstance3D] = []
var _loads: Array[Node3D] = []


func build(camera: Camera3D) -> void:
	_light(camera)
	_skin()
	_edge()
	_perimeter()
	var shell := CloudHangar03.bay()
	var structure := CloudMetal03.attach(self, shell, _paint, Vector3(-13.406, 0, -13.6))
	structure.rotation.y = .461
	for i: int in 2:
		var step := Vector3(-8.954 if i == 0 else -4.502, 0, -14.5 - i * 5.31)
		var frame := CloudMetal03.attach(self, CloudHangar03.crane(), _paint, step)
		frame.rotation.y = .199 + .069 * i
		frame.scale = Vector3.ONE * (1. - .286 * i)
		var load_frame := CloudMetal03.attach(frame, CloudHangar03.lift(), _paint)
		_loads.append(load_frame)
	var envelope := CloudHangar03.letter()
	for i: int in 16:
		var letter := CloudMetal03.attach(self, envelope, _paint)
		letter.scale = Vector3.ONE * (.53 + .67 * fmod(.661 * i, 1.))
		_mail.append(letter)


func set_flare(active: bool) -> void:
	var sky_brush := _sky.sky_material as ShaderMaterial
	sky_brush.set_shader_parameter(&"evening", active)
	_floor.set_shader_parameter(&"evening", active)
	_sun.rotation_degrees = Vector3(-34, 112, 0) if active else Vector3(-47, 105, 0)


func _light(camera: Camera3D) -> void:
	var brush := ShaderMaterial.new()
	brush.shader = preload("ocean.gdshader")
	brush.set_shader_parameter(&"seascape", preload("bluewater.png"))
	_sky.sky_material = brush
	_sky.process_mode = Sky.PROCESS_MODE_REALTIME
	_drift = not PlayerSettings.shared().reduced_motion
	_sky.radiance_size = Sky.RADIANCE_SIZE_256
	var env := Environment.new()
	env.sky = _sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.ambient_light_color = Color("bed7ff")
	env.ambient_light_energy = .03
	env.ssao_enabled = true
	env.ssao_radius = .391
	env.ssao_intensity = 2.3
	env.ssao_light_affect = .772
	env.glow_enabled = true
	env.glow_bloom = .008
	env.glow_intensity = .789
	env.glow_strength = .806
	camera.environment = env
	add_child(_sun)
	_sun.rotation_degrees = Vector3(-47, 105, 0)
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 42.
	_sun.shadow_blur = .79
	_sun.shadow_normal_bias = .57
	_sun.shadow_bias = .041


func _skin() -> void:
	var m := CloudMetal03.new()
	var path := PackedVector2Array(
		[
			Vector2(-24, -5.41),
			Vector2(-4.172, -5.41),
			Vector2(6.88, 4.87),
			Vector2(7.46, 6.81),
			Vector2(-3, 15.51),
			Vector2(-7.23, 22.),
			Vector2(-24, 22.)
		]
	)
	_floor.shader = preload("deck.gdshader")
	var at := Transform3D(Basis(Vector3.RIGHT, -PI * .5), Vector3.DOWN * .056)
	m.plate(path, at, .112, m.MILK, m.INK)
	var skin := m.bake(self, _floor)
	m = CloudMetal03.new()
	at.origin.y = -.37
	m.plate(path, at, .511, m.INK, m.SLATE)
	var tray := m.bake(skin, _paint)
	tray.name = "Tray"


func _edge() -> void:
	var m := CloudMetal03.new()
	var turn := Basis(Vector3.UP, .749)
	for i: int in 14:
		var p := Vector3(-4.12, -.216, 5.356) + RIGHT_EDGE * (.528 + i * 1.075)
		m.box(p, Vector3(1.063, .421, .32), m.EDGE, .039, turn)
		m.box(p + OUT * .151, Vector3(1.04, .316, .044), m.IRON, .017, turn)
		m.box(p + OUT * .171, Vector3(.644, .182, .061), m.INK, .014, turn)
		m.box(p + OUT * .206, Vector3(.485, .075, .027), m.SUN, .009, turn)
		for j: float in [-1., 1.]:
			m.drum(p + RIGHT_EDGE * j * .467 + OUT * .179, .023, .025, m.NIGHT, turn * m.FACE)
	for i: int in 3:
		var center := Vector3(.467, -1.47, .391) + RIGHT_EDGE * (2.89 * i)
		_engine(m, center, turn)
	var edge := m.bake(self, _paint)
	edge.name = "Rim"


func _engine(m: CloudMetal03, p: Vector3, b: Basis) -> void:
	m.drum(p - OUT * .944, 1.119, 2.623, m.INK, b * m.FACE)
	m.drum(p - OUT * .118, 1.14, .904, m.SLATE, b * m.FACE)
	m.drum(p + OUT * .342, 1.148, .201, m.LEMON, b * m.FACE)
	m.drum(p + OUT * .507, 1.08, .182, m.IRON, b * m.FACE)
	m.drum(p + OUT * .578, .877, .087, m.TAR, b * m.FACE)
	m.drum(p + OUT * .619, .691, .076, m.SUN, b * m.FACE)
	m.drum(p + OUT * .702, .539, .186, m.ORANGE, b * m.FACE)
	m.drum(p + OUT * .849, .464, .237, m.NIGHT, b * m.FACE)


func _perimeter() -> void:
	var m := CloudMetal03.new()
	for i: int in 9:
		var start := Vector3(-2.593, 0, -15.103) + Vector3(1.122, 0, .94) * i
		for x: float in [0., .824]:
			var p := start + Vector3(x, 0, x * .83)
			m.drum(p + Vector3.UP * .117, .062, .234, m.NIGHT)
		m.tube(start + Vector3.UP * .225, start + Vector3(.823, .225, .684), .063, m.IRON)
		m.tube(start + Vector3(.17, .225, .142), start + Vector3(.58, .225, .483), .067, m.LEMON)
	var row := m.bake(self, _paint)
	row.name = "Rails"


func drift(t: float, team: Array[CloudFighter03]) -> void:
	if _drift:
		var brush := _sky.sky_material as ShaderMaterial
		brush.set_shader_parameter(&"flight_time", t)
	_floor.set_shader_parameter(&"tag", team[0].position)
	_floor.set_shader_parameter(&"halo", team[1].position)
	_floor.set_shader_parameter(&"torque", team[2].position)
	for i: int in _loads.size():
		var gantry: Node3D = _loads[i]
		gantry.position = Vector3(3.13 + .28 * sin(.56 * t + i), 5.87, 0)
		gantry.rotation.z = .102 * sin(1.46 * t + i)
	for i: int in _mail.size():
		var u: float = fposmod(t * (.077 + .013 * (i % 4)) + i * .482, 1.)
		var h: float = 1.366 + 5.73 * fposmod(i * .316, 1.)
		var z: float = -27. + 19. * fposmod(.73 * i, 1.)
		var at: MeshInstance3D = _mail[i]
		at.position = Vector3(16. - u * 32., h + .51 * sin(u * 13. + i), z)
		at.rotation = Vector3(.71 * sin(t * 3. + i), .24 + .56 * sin(t + i), .41 * cos(t * 2.2 + i))
