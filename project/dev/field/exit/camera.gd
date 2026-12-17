extends Camera3D
## Low launch tracking eases into a horizon-stabilised chase shot.
var _look: float = 0.
var _pull: float = .0
var _rush: float = .0


func _ready() -> void:
	current = true
	far = 276.
	near = .15
	var sky := ShaderMaterial.new()
	sky.shader = preload("res://dev/servo3d/night/sky.gdshader")
	sky.set_shader_parameter(&"clouds", preload("res://dev/servo3d/night/sky.png"))
	var env := Environment.new()
	env.sky = Sky.new()
	env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky.sky_material = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("bed7ff")
	env.ambient_light_energy = .041
	env.glow_enabled = true
	env.glow_bloom = .034
	env.glow_intensity = 1.11
	environment = env


func follow(road: Transform3D, chase: ExitChase04, calm: bool) -> void:
	var bend: float = ExitRoad04.bend(chase.s + 10., chase.route)
	_look = lerpf(_look, bend * .68 + chase.grip.yaw * .45, .076)
	var force: float = clampf(chase.grip.longitudinal * .042, -1., 1.)
	_pull = lerpf(_pull, force, .089)
	_rush = lerpf(_rush, minf(1., chase.dash * .073), .086)
	var eye := Vector3(_look, .0, 0.)
	eye.y = 3.197 + chase.speed * .008
	eye.z = 7.51
	if not calm:
		eye.z = maxf(7.151, 7.264 + .022 * (chase.speed - 35.) + .112 * _pull + .103 * _rush)
		eye.y += .087 * _pull + .111 * _rush - .116
	eye.x += .362 * bend - .087 * chase.x
	eye.y += chase.lift * .881
	var aim := Vector3(_look * 1.18 - chase.x * .256, .526, -7.3)
	aim.y += chase.lift * .433
	if not calm and chase.tick < 48:
		var track: float = 1. - smoothstep(0., 48., chase.tick)
		eye += Vector3(1.717, -.583, -1.34) * track
		aim += Vector3(1.346, 1.472, .0) * track
	position = road * eye
	var up: Vector3 = road.basis.y.lerp(Vector3.UP, .997 if calm else .506)
	look_at(road * aim, up)
	fov = 62. if calm else 61.2 + maxf(0., chase.speed - 38.) * .46 + .914 * _rush
