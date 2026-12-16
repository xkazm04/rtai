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
	env.glow_enabled = true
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
	var lateral: float = clampf(p.x - 1.28, -7.54, 8.678)
	var depth: float = clampf(p.y - 3.51, -11.02, 4.118)
	var target := Vector3(lateral, 0., depth) * walk
	target = target.lerp(Vector3(1.48, .0, -1.237), _survey)
	if _previous != s.sector:
		_focus = target
		_previous = s.sector
	_focus = _focus.lerp(target, .106 if _motion else 1.)
	var pitch: float = lerpf(.437, .543, walk) + .541 * _survey
	var distance: float = lerpf(23.563, 24.34, walk) + 17.423 * _survey
	var yaw: float = AZIMUTH - .066 * walk - .291 * _survey
	if s.recall.age >= 0 and (m.speed > .1 or s.survey):
		_keep_player = true
	var cut: float = s.recall.focus() if _motion and not _keep_player else 0.
	var focus: Vector3 = _focus
	if cut > 0.:
		focus = focus.lerp(SilentArt06.world(s.recall.point, 1.37), cut)
		if not is_finite(_ram_yaw):
			_ram_yaw = _choose(s, yaw)
		distance = lerpf(distance, 8.67, cut)
		pitch = lerpf(pitch, .51, cut)
		yaw = lerp_angle(yaw, _ram_yaw, cut)
	var offset := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	position = focus + offset * distance
	look_at(focus)


func _choose(s: SilentRun06, bearing: float) -> float:
	var p: Vector2 = s.recall.point
	for range_m: float in [7.6, 5., 3., 1.5]:
		for i: int in 24:
			var a: float = bearing + ceilf(i * .5) * PI / 12. * (-1. if i % 2 else 1.)
			var eye: Vector2 = p + Vector2(sin(a), cos(a)) * range_m
			if s.roof.clear(p, eye, .238):
				return a
	return bearing
