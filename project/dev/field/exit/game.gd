extends Node3D
## Last Exit. The field host owns pause, retry and the clock.
var outcome: StringName = &""
var chase := ExitChase04.new()

var _path := ExitRoad04.new()
var _deck := ExitDeck04.new()
var _traffic := ExitTraffic04.new()
var _bay := preload("res://dev/field/exit/bay.gd").new()
var _sound := preload("res://dev/field/exit/engine.gd").new()
var _calm: bool = false
var _effects := preload("res://dev/field/exit/effects.gd").new()
var _hud := preload("res://dev/field/exit/hud.gd").new()
var _frame := Node3D.new()
var _msaa: Viewport.MSAA
var _coach: MeshInstance3D
var _head: MeshInstance3D
var _wheels: Array[MeshInstance3D] = []
var _lens := Camera3D.new()
var _paint := ShaderMaterial.new()
var _spin: float = 0.
var _yaw: float = 0.
var _look: float = 0.


func _ready() -> void:
	_msaa = get_viewport().msaa_3d
	get_viewport().msaa_3d = Viewport.MSAA_4X
	_calm = PlayerSettings.shared().reduced_motion
	add_child(_sound)
	_daylight()
	add_child(_bay)
	_bay.build(_path)
	add_child(_deck)
	add_child(_traffic)
	_deck.build(_path)
	_paint.shader = preload("res://dev/servo3d/express/enamel.gdshader")
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://dev/servo3d/outline.gdshader")
	_paint.next_pass = ink
	_traffic.build(_path, chase, _paint)
	_vehicle()
	_hud.chase = chase
	_hud.road = _path
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(_effects)
	_effects.path = _path
	_effects.calm = _calm
	_effects.build(_frame, _coach, _lens, chase)
	layer.add_child(_hud)
	_sync()


func _exit_tree() -> void:
	get_viewport().msaa_3d = _msaa


func advance(pilot: bool) -> void:
	if outcome != &"":
		return
	var control: Vector3 = chase.pilot() if pilot else _controls()
	outcome = chase.advance(control)
	_sync()


func report() -> Dictionary:
	return {
		"parcels": chase.collected,
		"target": ExitChase04.PACKETS,
		"distance_m": roundi(chase.s),
		"gap_m": roundi(chase.truck - chase.s),
		"collisions": chase.struck,
		"jumps": chase.jumps,
		"avoided": chase.dodged,
		"boosts": chase.boosts,
		"fork": chase.bridge,
		"manifest": chase.collected >= ExitChase04.PACKETS,
		"tail": chase.truck - chase.s <= ExitChase04.TAIL
	}


func _controls() -> Vector3:
	var x: float = Input.get_axis(&"move_left", &"move_right")
	var y: float = Input.get_axis(&"move_down", &"move_up")
	# Let a pad driver take the whole steering range without sacrificing throttle.
	if InputDevice.shared().pad:
		x = signf(x) * pow(maxf(0., (absf(x) - .08) / .92), 1.21)
	var pedals: float = Input.get_axis(&"guard", &"fire")
	if absf(pedals) > .08:
		y = pedals
	if Input.is_action_pressed(&"interact"):
		y = 1.
	if Input.is_action_pressed(&"melee"):
		y = -1.
	return Vector3(x, y, float(Input.is_action_pressed(&"handbrake")))


func _daylight() -> void:
	add_child(_lens)
	_lens.current = true
	_lens.far = 446.
	_lens.near = .15
	var sky := ShaderMaterial.new()
	sky.shader = preload("res://dev/servo3d/express/summer.gdshader")
	sky.set_shader_parameter(&"skyline", preload("res://dev/servo3d/express/cumulus.png"))
	var env := Environment.new()
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky.sky_material = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bed7ff")
	env.ambient_light_energy = .041
	env.ssao_enabled = true
	env.ssao_radius = .38
	env.ssao_intensity = 2.45
	env.ssao_light_affect = .72
	env.glow_enabled = true
	env.glow_bloom = .008
	env.glow_intensity = .84
	_lens.environment = env
	var lamp := DirectionalLight3D.new()
	add_child(lamp)
	lamp.rotation_degrees = Vector3(-47, 52, 0)
	lamp.shadow_enabled = true
	lamp.directional_shadow_max_distance = 74.
	lamp.shadow_blur = .86
	lamp.shadow_normal_bias = .54
	lamp.shadow_bias = .035


func _vehicle() -> void:
	add_child(_frame)
	_coach = ExitCast04.mount(_frame, ExitCast04.new().cabin(), _paint)
	_head = ExitCast04.mount(_coach, ExitCast04.new().helmet(), _paint)
	_head.position = Vector3(0, 1.971, .051)
	_head.scale *= 1.21
	@warning_ignore("return_value_discarded")
	ExitCast04.mount(_coach, ExitCast04.new().driver(), _paint)
	var tire: Mesh = ExitCast04.new().wheel()
	for z: float in [1.02, -1.02]:
		for side: float in [-1., 1.]:
			var wheel := ExitCast04.mount(_frame, tire, _paint)
			wheel.position = Vector3(1.285 * side, .542, z)
			if z < 0:
				wheel.scale *= .86
				wheel.position.y = .461
			_wheels.append(wheel)


func _sync() -> void:
	var turn: float = chase.bend * (.41 if chase.drifting else .113)
	_yaw = lerpf(_yaw, -turn - chase.slide * .022, .106)
	_frame.transform = _path.frame(chase.s, chase.route, chase.x)
	_frame.position += _frame.basis.y * chase.lift
	_frame.rotate_object_local(Vector3.UP, _yaw)
	_frame.rotate_object_local(Vector3.RIGHT, chase.pitch)
	_spin = fmod(_spin - chase.speed / 32.4, TAU)
	var bump: float = chase.impact / 34.
	var now: float = chase.tick * SimClock.TICK_DT
	var spring: float = .104 * sin(chase.landing * .44) * chase.landing / 15.
	_coach.position.y = .011 * sin(chase.s * .87) + .068 * bump * sin(now * 51.) + spring
	_coach.rotation.z = chase.steer * .044 + chase.bend * .019 + bump * .12 * sin(now * 35.)
	_coach.rotation.x = .024 if chase.dash > 0 else -.03 * float(chase.braking)
	_head.rotation = Vector3(.054 * sin(now * 9.), _yaw * .43, -chase.steer * .121)
	for i: int in _wheels.size():
		var wheel: MeshInstance3D = _wheels[i]
		var front: bool = i > 1
		wheel.rotation = Vector3(_spin, -chase.steer * .313 if front else 0., 0.)
	_traffic.sync(chase)
	_deck.pavement.set_shader_parameter(&"buggy", _frame.position - Vector3.UP * chase.lift * .78)
	_deck.pavement.set_shader_parameter(&"truck", _traffic.lorry.position)
	_bay.sync(chase)
	_hud.sync()
	_camera()
	_effects.sync()
	_sound.sync(chase)


func _camera() -> void:
	var road: Transform3D = _path.frame(chase.s, chase.route, chase.x)
	var bend: float = ExitRoad04.bend(chase.s + 10., chase.route)
	_look = lerpf(_look, bend * .61 + chase.steer * .17, .068)
	var eye := Vector3(_look, .0, 0.)
	eye.y = 2.935 + chase.speed * .008
	eye.z = 6.53 if _calm else 6.353 + .026 * (chase.speed - 35.)
	eye.x -= .087 * chase.x
	eye.y += chase.lift * .881
	var aim := Vector3(_look * 1.18 - chase.x * .256, .648, -7.3)
	aim.y += chase.lift * .433
	_lens.position = road * eye
	var up: Vector3 = road.basis.y.lerp(Vector3.UP, .997 if _calm else .506)
	_lens.look_at(road * aim, up)
	_lens.fov = 59. if _calm else 58.2 + maxf(0., chase.speed - 38.) * .522
