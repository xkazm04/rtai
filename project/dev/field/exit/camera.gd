extends Camera3D
## Low launch tracking eases into a horizon-stabilised chase shot.
var _look: float = 0.
var _pull: float = .0
var _rush: float = .0
var _bank: float = .0
var _spring := Vector2.ZERO
var _velocity := Vector2.ZERO


func _ready() -> void:
	current = true
	far = 438.
	near = .125
	var sky := ShaderMaterial.new()
	sky.shader = preload("res://dev/field/exit/horizon.gdshader")
	sky.set_shader_parameter(&"city", preload("res://dev/field/exit/skyline_light.png"))
	var env := Environment.new()
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_256
	env.sky.sky_material = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b0c9ff")
	env.ambient_light_energy = .227
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = .733
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.061
	env.adjustment_saturation = .934
	env.fog_enabled = true
	env.fog_light_color = Color("475480")
	env.fog_light_energy = .61
	env.fog_density = .0094
	env.fog_sky_affect = .189
	env.glow_enabled = true
	env.glow_bloom = .026
	env.glow_intensity = .739
	environment = env
	_moon()


func _moon() -> void:
	var moon := DirectionalLight3D.new()
	moon.top_level = true
	moon.rotation_degrees = Vector3(-49., -37., 0.)
	moon.light_color = Color("ffdcc1")
	moon.light_energy = 1.137
	moon.light_specular = .175
	moon.shadow_enabled = true
	moon.shadow_blur = 1.46
	moon.shadow_normal_bias = 1.32
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance = 42.
	add_child(moon)
	var fill := DirectionalLight3D.new()
	fill.top_level = true
	fill.rotation_degrees = Vector3(-17., 151., 0.)
	fill.light_color = Color("68b4ff")
	fill.light_energy = .834
	fill.light_specular = .054
	add_child(fill)


func follow(road: Transform3D, chase: ExitChase04, calm: bool) -> void:
	var bend: float = ExitRoad04.bend(chase.s + 10., chase.route)
	_look = lerpf(_look, bend * .68 + chase.grip.yaw * .45, .076)
	var force: float = clampf(chase.grip.longitudinal * .042, -1., 1.)
	_pull = lerpf(_pull, force, .089)
	_rush = lerpf(_rush, minf(1., chase.dash * .073), .086)
	var eye := Vector3(_look, .0, 0.)
	eye.y = 2.694 + chase.speed * .009
	eye.z = 7.51
	if not calm:
		eye.z = maxf(7.356, 7.482 + .022 * (chase.speed - 35.) + .112 * _pull + .103 * _rush)
		_track(chase)
		eye.x += _spring.x
		eye.y += .087 * _pull + .111 * _rush - .116 + _spring.y
	eye.x += .362 * bend - .087 * chase.x
	eye.y += chase.lift * .881
	var aim := Vector3(_look * 1.18 - chase.x * .256, .784, -7.3)
	aim.y += chase.lift * .433
	if not calm and chase.tick < 48:
		var track: float = 1. - smoothstep(0., 48., chase.tick)
		eye += Vector3(1.924, -.422, -1.082) * track
		aim += Vector3(1.279, 1.081, .0) * track
	position = road * eye
	var up: Vector3 = road.basis.y.lerp(Vector3.UP, .997 if calm else .506)
	look_at(road * aim, up)
	if not calm:
		rotate_object_local(Vector3.BACK, _bank)
	fov = 62. if calm else 58.2 + maxf(0., chase.speed - 38.) * .46 + .914 * _rush


## A sprung chase mount lags rapid changes of direction. A hard landing or
## glancing impact starts one damped impulse, independent of render time.
func _track(race: ExitChase04) -> void:
	var g: ExitGrip04 = race.grip
	var drift: float = clampf(g.slide * .018 + g.spin * .055, -.364, .364)
	var rear: float = -.49 * g.side_load - drift
	var target := Vector2(rear, .044 * absf(drift) - .084 * g.hand)
	if race.landing == 15:
		_velocity.y -= 1.363
	if race.impact == 34:
		_velocity.x += race.contact_side * 1.964 * race.severity
		_velocity.y += 1.153 * race.severity
	_velocity += ((target - _spring) * 124. - _velocity * 16.8) * SimClock.TICK_DT
	_spring += _velocity * SimClock.TICK_DT
	var lean: float = .051 * g.side_load + .029 * g.slip + .009 * _velocity.x
	_bank = lerpf(_bank, clampf(lean, -.045, .045), .129)
