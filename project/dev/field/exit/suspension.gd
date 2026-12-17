extends Node3D
## Separate chassis and hubs. Fixed-rate springs follow simulated loading.

var coach: MeshInstance3D
var _stops: MeshInstance3D
var _pull := Vector3.ZERO
var _wheels: Array[MeshInstance3D] = []
var _spin := Vector2.ZERO
var _lean := Vector3.ZERO
var _rate := Vector3.ZERO


func build(paint: Material) -> void:
	coach = ExitCast04.mount(self, preload("res://dev/field/exit/muscle.gd").new().body(), paint)
	_stop_lights()
	var tire: Mesh = ExitCast04.new().wheel()
	for z: float in [1.71, -1.4]:
		for side: float in [-1., 1.]:
			var hub := ExitCast04.mount(self, tire, paint)
			hub.position = Vector3(1.387 * side, .626 if z > 0 else .461, z)
			if z < 0:
				hub.scale *= .86
			else:
				hub.scale = Vector3(.974, 1.16, 1.16)
			_wheels.append(hub)


func sync(path: ExitRoad04, race: ExitChase04, calm: bool) -> void:
	var g: ExitGrip04 = race.grip
	_stops.visible = g.pedal > .16
	transform = path.frame(race.s, race.route, race.x)
	position += basis.y * race.lift
	rotate_object_local(Vector3.UP, -g.yaw - race.bend * .067)
	rotate_object_local(Vector3.RIGHT, race.pitch)
	_axles(race)
	_loads(race, calm)
	var past: float = sin(race.s * .61) * (.009 if not calm else .003)
	coach.position.y = _lean.y + past
	coach.rotation = Vector3(_lean.x, 0, _lean.z)
	if not calm:
		_link_motion(race, past)


func _link_motion(race: ExitChase04, flutter: float) -> void:
	var strain: float = clampf(race.grip.side_load, -1., 1.)
	var lift: float = smoothstep(.0, .29, race.lift)
	var slack: float = minf(.155, absf(_rate.y) * .083 + lift * .056)
	var target := Vector3(-strain * .082, slack + flutter * 2., .027 + lift * .041)
	_pull = _pull.lerp(target, .146)
	(coach.material_override as ShaderMaterial).set_shader_parameter(&"pull", _pull)


func _axles(race: ExitChase04) -> void:
	var grip: ExitGrip04 = race.grip
	var rear: float = 1. - grip.hand * .82 + grip.throttle * grip.scrub * .111
	_spin.x = fmod(_spin.x - grip.speed * SimClock.TICK_DT * rear / .626, TAU)
	_spin.y = fmod(_spin.y - grip.speed * SimClock.TICK_DT / .461, TAU)
	for i: int in _wheels.size():
		var wheel: MeshInstance3D = _wheels[i]
		var side: float = signf(wheel.position.x)
		var steer: float = grip.wheel * (1. + grip.wheel * side * .31)
		var camber: float = grip.side_load * .089
		wheel.rotation = Vector3(_spin.y if i > 1 else _spin.x, -steer if i > 1 else 0., camber)
		var load: float = grip.front_load if i > 1 else 1. - grip.front_load
		var dump: float = smoothstep(.042, .67, race.lift)
		wheel.position.y = (.461 if i > 1 else .626) - .087 * dump + (.5 - load) * .026


func _loads(race: ExitChase04, calm: bool) -> void:
	var g: ExitGrip04 = race.grip
	var roll: float = g.side_load * .206 + g.slip * .075
	var dive: float = (.475 - g.front_load) * .247
	var ride: float = .028 * smoothstep(.0, .54, race.lift) - .013 * absf(roll / .09)
	var strength: float = .34 if calm else 1.
	if race.crowd.burst == 44:
		_rate.z -= race.crowd.side * 1.9 * strength
		_rate.x -= .93 * strength
	if race.landing == 15:
		_rate.y -= 2.7 * strength
		_rate.x -= 1.46 * strength
	if race.impact == 34:
		_rate.y += 1.5 * race.severity * strength
		_rate.z -= race.contact_side * 2.73 * race.severity * strength
		_rate.x -= 2.15 * race.severity * strength
	var target := Vector3(dive, ride, roll) * (.48 if calm else 1.)
	_rate += ((target - _lean) * 367. - _rate * 21.) * SimClock.TICK_DT
	_lean += _rate * SimClock.TICK_DT


func _stop_lights() -> void:
	var lens := ExitCast04.new()
	for side: int in [-1, 1]:
		var p := Vector3(.878 * side, .863, 2.623)
		lens.box(p, Vector3(.822, .22, .036), ExitCast04.RED)
	var lit := StandardMaterial3D.new()
	lit.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lit.albedo_color = Color("f42e18")
	lit.emission_enabled = true
	lit.emission = Color("ff1c0c")
	lit.emission_energy_multiplier = 3.24
	_stops = ExitCast04.mount(coach, lens.finish(), lit)
	_stops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
