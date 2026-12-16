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
var _frame := preload("res://dev/field/exit/suspension.gd").new()
var _treads := preload("res://dev/field/exit/skids.gd").new()
var _wreck := preload("res://dev/field/exit/wreck.gd").new()
var _msaa: Viewport.MSAA
var _lens := Camera3D.new()
var _paint := ShaderMaterial.new()
var _look: float = 0.
var _pull: float = .0
var _rush: float = .0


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
	add_child(_frame)
	_frame.build(_paint)
	add_child(_treads)
	add_child(_wreck)
	_wreck.build(_paint)
	_hud.chase = chase
	_hud.road = _path
	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(_effects)
	_effects.path = _path
	_effects.calm = _calm
	_effects.build(_frame, _frame.coach, _lens, chase)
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
		"drift_boosts": chase.slides,
		"slip_ticks": chase.style,
		"near_misses": chase.passes,
		"tugs_wrecked": chase.smashed,
		"rail_scuffs": chase.scuffs,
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


func _sync() -> void:
	_frame.sync(_path, chase, _calm)
	_traffic.sync(chase)
	_treads.sync(chase, _frame)
	_wreck.sync(chase, _path.frame(chase.s, chase.route, chase.x), _calm)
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
	_look = lerpf(_look, bend * .68 + chase.grip.yaw * .45, .076)
	var force: float = clampf(chase.grip.longitudinal * .042, -1., 1.)
	_pull = lerpf(_pull, force, .089)
	_rush = lerpf(_rush, minf(1., chase.dash * .073), .086)
	var eye := Vector3(_look, .0, 0.)
	eye.y = 2.935 + chase.speed * .008
	eye.z = 6.53
	if not _calm:
		eye.z = maxf(5.916, 6.097 + .022 * (chase.speed - 35.) + .112 * _pull + .103 * _rush)
		eye.y += .087 * _pull + .111 * _rush - .116
	eye.x -= .087 * chase.x
	eye.y += chase.lift * .881
	var aim := Vector3(_look * 1.18 - chase.x * .256, .526, -7.3)
	aim.y += chase.lift * .433
	_lens.position = road * eye
	var up: Vector3 = road.basis.y.lerp(Vector3.UP, .997 if _calm else .506)
	_lens.look_at(road * aim, up)
	_lens.fov = 59. if _calm else 57.7 + maxf(0., chase.speed - 38.) * .46 + .914 * _rush
