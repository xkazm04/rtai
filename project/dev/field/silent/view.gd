extends Camera3D
## Low, offset opening shot, then let the runner see the entire lane.
const AZIMUTH: float = .392
const START_FOV: float = 58.34
const MAX_FRAME: float = 16. / 9.
var _focus := Vector3.ZERO
var _survey: float = 0.
var _previous: int = -1
var _motion: bool
var _ram_yaw: float = INF
var _keep_player: bool = false
var _face: float = .0
var _follow: int = -1
var _shift: float = .0


func setup(motion: bool) -> void:
	_motion = motion
	current = true
	near = .072
	far = 412.
	keep_aspect = Camera3D.KEEP_WIDTH
	_frame()
	@warning_ignore("return_value_discarded")
	get_viewport().size_changed.connect(_frame)
	var skybox := ShaderMaterial.new()
	skybox.shader = preload("res://dev/field/silent/horizon.gdshader")
	skybox.set_shader_parameter(&"clouds", preload("res://dev/servo3d/express/cumulus.png"))
	var env := Environment.new()
	env.sky = Sky.new()
	env.sky.sky_material = skybox
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("acc6ff")
	env.ambient_light_energy = .048
	env.ssao_enabled = true
	env.ssao_radius = .52
	env.ssao_intensity = 2.79
	env.ssao_light_affect = .83
	env.glow_enabled = false
	env.glow_bloom = .008
	env.glow_intensity = .486
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 29.
	env.fog_depth_end = 219.
	env.fog_depth_curve = .68
	env.fog_density = .344
	env.fog_light_color = Color("7eaeff")
	env.fog_sky_affect = .0
	environment = env


# Retain the vertical space for the courier and the gauges on very wide screens.
# In a normal window the horizontal field stays exactly as composed.
func _frame() -> void:
	var size_px: Vector2 = get_viewport().get_visible_rect().size
	var aspect: float = size_px.x / maxf(1., size_px.y)
	if aspect <= MAX_FRAME:
		fov = START_FOV
		return
	var span: float = tan(deg_to_rad(START_FOV) * .5)
	fov = rad_to_deg(2. * atan(span * aspect / MAX_FRAME))


func sync(s: SilentRun06) -> void:
	var m: SilentMotion06 = s.runner
	_survey = move_toward(_survey, 1. if s.survey else 0., .039 if _motion else 1.)
	var p: Vector2 = m.at
	var walk: float = 1.
	if s.sector == 0:
		walk = maxf(smoothstep(66., 209., s.age), smoothstep(.0, 4.54, m.travelled))
	if not _motion:
		walk = 1.
	walk = maxf(walk, _survey)
	var lateral: float = clampf(p.x - 1.24, -7.54, 8.678)
	var depth: float = clampf(p.y - 2.45, -11.02, 4.118)
	var target := Vector3(1.64, .02, 2.67).lerp(Vector3(lateral, 0., depth), walk)
	target = _pan(s, target).lerp(Vector3(1.48, .0, -.518), _survey)
	if _previous != s.sector:
		_focus = target
		_previous = s.sector
	_focus = _focus.lerp(target, .106 if _motion else 1.)
	_setup(s, walk)


func _pan(s: SilentRun06, target: Vector3) -> Vector3:
	var t: int = s.orders.patrol
	_shift = 0.
	if t < 1 or not _motion:
		_follow = -1
		return target
	if _follow < 0:
		var low: float = INF
		for i: int in s.watch.guards.size():
			var g: SilentWarden06 = s.watch.guards[i]
			var score: float = g.at.distance_to(s.runner.at) - 7. * g.certainty
			if not g.scrapped and score < low:
				low = score
				_follow = i
	if _follow < 0:
		return target
	var unit: SilentWarden06 = s.watch.guards[_follow]
	var drift: Vector3 = (SilentArt06.world(unit.at) - target).limit_length(11.)
	_shift = smoothstep(0., 26., t) * (1. - smoothstep(72., 98., t)) * (1. - _survey)
	return target + drift * .217 * _shift


func _setup(s: SilentRun06, walk: float) -> void:
	var m: SilentMotion06 = s.runner
	var pitch: float = lerpf(.578, .811, walk) + .354 * _survey + .077 * _shift
	var distance: float = lerpf(22.8, 24.2, walk) + 21.3 * _survey + 3.08 * _shift
	var yaw: float = AZIMUTH + .112 * walk - .437 * _survey
	if s.recall.age >= 0 and (m.speed > .1 or s.survey):
		_keep_player = true
	var cut: float = s.recall.focus() if _motion and not _keep_player else 0.
	var focus: Vector3 = _focus
	if cut > 0.:
		focus = focus.lerp(SilentArt06.world(s.recall.point, 1.37), cut)
		if not is_finite(_ram_yaw):
			_ram_yaw = _choose(s, yaw)
		distance = lerpf(distance, 9.83, cut)
		pitch = lerpf(pitch, .51, cut)
		yaw = lerp_angle(yaw, _ram_yaw, cut)
	if _motion and s.orders.shot.active():
		var shot: SilentShot06 = s.orders.shot
		var vol: float = smoothstep(0., 17., shot.age) * (1. - smoothstep(37., 55., shot.age))
		var dir: Vector2 = shot.origin.direction_to(shot.dest)
		var d: float = shot.origin.distance_to(shot.dest)
		var centre := SilentArt06.world(shot.origin.lerp(shot.dest, .536), 1.323)
		if shot.age == 0:
			_face = _bearing(dir, yaw)
			if shot.finisher:
				_face += .433
		distance = lerpf(distance, maxf(6.11, 5.84 + d * .744), vol)
		pitch = lerpf(pitch, .387 if d < 3. else .517, vol)
		if shot.finisher:
			pitch -= .091 * vol
			distance -= .471 * vol
		yaw = lerp_angle(yaw, _face, vol)
		focus = focus.lerp(centre, vol)
	_place(focus, distance, pitch, yaw)


func _place(focus: Vector3, distance: float, pitch: float, yaw: float) -> void:
	var offset := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	position = focus + offset * distance
	look_at(focus)


func _bearing(axis: Vector2, yaw: float) -> float:
	var a: float = atan2(axis.y, -axis.x)
	if cos(yaw - a) < 0.:
		a += PI
	return lerp_angle(a, yaw, .32)


func _choose(s: SilentRun06, bearing: float) -> float:
	var p: Vector2 = s.recall.point
	for range_m: float in [7.6, 5., 3., 1.5]:
		for i: int in 24:
			var a: float = bearing + ceilf(i * .5) * PI / 12. * (-1. if i % 2 else 1.)
			var eye: Vector2 = p + Vector2(sin(a), cos(a)) * range_m
			if s.roof.clear(p, eye, .238):
				return a
	return bearing
