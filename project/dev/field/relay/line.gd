class_name RelayLine02
extends Node3D
## A moving frame of reference keeps the camera near zero. Train, belt, sea and high-altitude
## traffic each have their own speed and repeating interval.

var _journey := RelayJourney02.new()
var _paint := RelayPaint02.enamel()
var _sea := ShaderMaterial.new()
var _cars: Array[MeshInstance3D] = []
var _belt: Array[MeshInstance3D] = []
var _mail: Array[MeshInstance3D] = []
var _port: Array[MeshInstance3D] = []
var _arches: Array[MeshInstance3D] = []
var _cliffs: Array[MeshInstance3D] = []
var _blimps: Array[MeshInstance3D] = []


func setup(camera: Camera3D) -> void:
	_daylight(camera)
	var water := PlaneMesh.new()
	water.size = Vector2(684, 684)
	_sea.shader = preload("sea.gdshader")
	var surf := RelayPaint02.mount(self, water, _sea, Vector3.DOWN * 8.67)
	surf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_train()
	_scenery()
	add_child(_journey)
	_journey.setup(_paint)
	scroll(0., 0.)


func _train() -> void:
	var car := RelayCar02.new().build()
	for i: int in 5:
		_cars.append(RelayPaint02.mount(self, car, _paint))
	var tread := RelayPaint02.new()
	for i: int in 36:
		var p := Vector3(-3., .851, i * .33333 - 5.8)
		tread.box(
			p,
			Vector3(1.351, .064, .326),
			RelayPaint02.SLATE if i % 2 else RelayPaint02.RUBBER,
			.014
		)
	var track := tread.finish()
	for i: int in 7:
		_belt.append(RelayPaint02.mount(self, track, _paint))
	var ivory := RelayFreight02.new().carton(RelayPaint02.SHELL)
	var orange := RelayFreight02.new().carton(Color("d57d37"))
	var cart := RelayFreight02.new().cart()
	for i: int in 30:
		var obj := RelayPaint02.mount(self, orange if i % 3 == 2 else ivory, _paint)
		if not i % 2:
			obj.visible = i % 6 == 0
			obj.position = Vector3(3.04, .872, 0)
			obj.mesh = cart
			_mail.append(obj)
			continue
		obj.rotation.y = sin(i * 4.82) * .24
		var size := .919 + sin(i * 3.13) * .15
		obj.scale = Vector3(1.13, size, .88 + .211 * sin(i * 1.83))
		obj.position = Vector3((-3. if i % 2 else 3.) + .098 * sin(i * 3.8), .885 + .36 * size, 0)
		_mail.append(obj)


func _scenery() -> void:
	var viaduct := RelayExpress02.new().pier()
	var dock := RelayCoast02.new().crane()
	var isle := RelayCoast02.new().cliff()
	var craft := RelayCoast02.new().airship()
	for i: int in 13:
		var obj := RelayPaint02.mount(self, viaduct, _paint, Vector3.RIGHT * 38)
		_arches.append(obj)
	for i: int in 6:
		var obj := RelayPaint02.mount(self, dock, _paint, Vector3.LEFT * 57)
		_port.append(obj)
	for i: int in 4:
		var obj := RelayPaint02.mount(self, isle, _paint, Vector3.RIGHT * 99)
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_cliffs.append(obj)
	for i: int in 3:
		var obj := RelayPaint02.mount(self, craft, _paint)
		obj.position = Vector3(56. - i * 48., 35. - i * 4., -76. - i * 37.)
		obj.rotation = Vector3(0, .321 + i * .24, .068)
		obj.scale = Vector3.ONE * (1.157 - .112 * i)
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_blimps.append(obj)


func scroll(meters: float, seconds: float) -> void:
	var train := meters + seconds * 18.
	_sea.set_shader_parameter(&"run", train)
	_move(_cars, meters - 8., 24., 16.)
	_move(_belt, meters + seconds * 2., 12., 10.)
	_move(_port, train, 48., 41.)
	_journey.scroll(meters, train, seconds)
	for wharf: MeshInstance3D in _port:
		var marker := train - wharf.position.z
		wharf.visible = marker < 375. or marker > 1220.
	_move(_arches, train, 16., 24.)
	_move(_cliffs, meters + seconds * 7., 96., 66.)
	for i: int in _blimps.size():
		var obj := _blimps[i]
		obj.position.x = 57. - i * 48. - seconds * (1.441 + .341 * i)
		obj.position.y = 25. - i * 3. + sin(seconds * .51 + i) * 1.44
		obj.rotation.z = .038 + sin(seconds * .431 + i) * .052
	for i: int in _mail.size():
		var t := meters + seconds * (2. if i % 2 else -1.)
		_mail[i].position.z = (
			fposmod(t - i * 2.15 + .46 * sin(i), 64.5) - 64.5 + 2.6 + (0. if i % 2 else -1.)
		)


func _move(objects: Array[MeshInstance3D], offset: float, step: float, rear: float) -> void:
	for i: int in objects.size():
		objects[i].position.z = (
			fposmod(offset - i * step - rear, step * objects.size()) - step * objects.size() + rear
		)


func _daylight(camera: Camera3D) -> void:
	var sky := ShaderMaterial.new()
	sky.shader = preload("sky.gdshader")
	sky.set_shader_parameter(&"skyline", preload("res://dev/servo3d/express/cumulus.png"))
	var env := Environment.new()
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky.sky_material = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bed7ff")
	env.ambient_light_energy = .045
	env.ssao_enabled = true
	env.ssao_radius = .44
	env.ssao_intensity = 2.
	env.ssao_light_affect = .85
	env.glow_enabled = true
	env.glow_bloom = .012
	env.glow_intensity = .79
	env.glow_strength = .91
	camera.environment = env
	var key := DirectionalLight3D.new()
	add_child(key)
	key.rotation_degrees = Vector3(-47, -58, 0)
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 55.
	key.shadow_blur = .79
	key.shadow_normal_bias = .52
	key.shadow_bias = .024
