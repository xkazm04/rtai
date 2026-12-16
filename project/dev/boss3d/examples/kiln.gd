extends DuelRig3D
## Kiln. The two presses share a casting and telescope from independently moving shoulders.
const Jet = preload("res://dev/boss3d/examples/kiln_jet.gd")
const Pressure = preload("res://dev/boss3d/examples/kiln_pressure.gd")
const Cast = preload("res://dev/boss3d/examples/kiln_cast.gd")
const Opener = preload("res://dev/boss3d/examples/kiln_opener.gd")

var _jet := Jet.new()
var _pose := Pressure.new()
var _drawing := Opener.new()
var _paint: ShaderMaterial
var _eye: MeshInstance3D
var _grate: MeshInstance3D
var _gauges: Array[MeshInstance3D] = []
var _arms: Array[MeshInstance3D] = []
var _caps: Array[MeshInstance3D] = []
var _rods: Array[MeshInstance3D] = []
var _thighs: Array[MeshInstance3D] = []
var _knees: Array[MeshInstance3D] = []
var _shins: Array[MeshInstance3D] = []
var _clock: int = -999
var _wind: float = 0.
var _punch: float = 0.
var _stamp: float = 0.
var _bend: float = 0.
var _heat: float = 0.
var _turn: float = 0.
var _fall: float = 0.
var _wreck: int = 0


func setup(kit: DuelKit3D) -> void:
	_paint = kit.armor[1]
	add_child(_jet)
	body = _part(self, Cast.new().shell())
	_eye = _part(body, Cast.new().iris())
	_grate = _part(body, Cast.new().grate())
	_grate.position = Vector3(0, -.7, 1.08)
	var pin: ArrayMesh = Cast.new().needle()
	eye_offset = Vector3(0, .26, 1.56)
	var stack: ArrayMesh = Cast.new().stack()
	var upper: ArrayMesh = Cast.new().link()
	var joint: ArrayMesh = Cast.new().cap()
	var piston: ArrayMesh = Cast.new().piston()
	var tool: ArrayMesh = Cast.new().press()
	var knee: ArrayMesh = Cast.new().knee()
	var foot: ArrayMesh = Cast.new().foot()
	for i: int in 2:
		vents.append(_part(body, stack))
		_arms.append(_part(self, upper))
		_caps.append(_part(self, joint))
		_gauges.append(_part(_caps[i], pin))
		_gauges[i].position = Vector3(0, .016, .862)
		_rods.append(_part(self, piston))
		impacts.append(_part(self, tool))
		_thighs.append(_part(self, upper))
		_knees.append(_part(self, knee))
		_shins.append(_part(self, piston))
		feet.append(_part(self, foot))


func _part(parent: Node3D, shape: ArrayMesh) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.material_override = _paint
	parent.add_child(part)
	return part


func animate(d: DuelState3D) -> void:
	var now: int = d.tick - d.approach
	if _clock == now and d.hull > 0:
		return
	_clock = now
	var t: float = now * SimClock.TICK_DT
	position = DuelKit3D.at(d.boss)
	var spin: float = angle_difference(rotation.y, atan2(d.facing.x, d.facing.y))
	rotation.y += .16 * spin
	_turn = lerpf(_turn, smoothstep(.08, .74, absf(spin)), .27)
	_wreck = _wreck + 1 if d.hull == 0 else 0
	_fall = smoothstep(4., 33., _wreck)
	_bend = lerpf(_bend, float(d.broken > 0), .15)
	_heat = move_toward(_heat, float(d.phase == 2), .017)
	_pose.update(d, rotation.y)
	_stroke(d)
	_furnace(d, t)
	for i: int in 2:
		var s: float = i * 2. - 1.
		_tower(i, s, t)
		_press(i, s, t)
		_leg(i, s, t)
	_jet.animate(d, self)


## Key the press stroke to progress through the active tell. The soles meet the
## deck on pulse release even if the second phase shortens the windup.
func _stroke(d: DuelState3D) -> void:
	var load_up: float = clampf(1. - float(d.left) / d.duration, 0., 1.)
	if d.tick < d.INTRO or d.move.id not in [&"pulse", &"rush"]:
		load_up = 0.
	var relax: float = 1. - smoothstep(.14, .55, float(-d.left) / d.move.recovery)
	var drive: float = smoothstep(.81, 1., load_up)
	if d.broken or d.ended():
		_wind = move_toward(_wind, 0., .14)
		_punch = move_toward(_punch, 0., .113)
		_stamp = move_toward(_stamp, 0., .09)
		return
	_wind = smoothstep(.03, .77, load_up) * (1. - drive)
	_punch = drive * relax if d.move.id == &"rush" else 0.
	_stamp = drive * relax if d.move.id == &"pulse" else 0.
	if d.move.id == &"rush":
		_wind *= -.52


func _furnace(d: DuelState3D, t: float) -> void:
	var shock: float = sin(d.recoil * PI * .1)
	var shudder: float = sin(t * 39.) * _bend
	var burst: float = sin(_heat * PI) * (1. - _fall)
	var piston: float = .064 * sin(t * 3.) + .21 * _wind - .33 * _stamp - .24 * _punch
	var height: float = 2.76 + _pose.lift + piston - .57 * _bend + .49 * burst
	var bounce: float = smoothstep(33., 38., _wreck) * (1. - smoothstep(38., 47., _wreck))
	body.position = Vector3(
		.041 * shudder + .029 * _pose.fire * sin(t * 61.),
		lerpf(height, 1.62, _fall) + .13 * bounce,
		.19 * _punch - .29 * shock - .21 * _pose.fire
	)
	var pitch: float = _pose.pitch + .19 * _punch + .14 * minf(0., _wind) + .32 * _bend
	body.rotation = Vector3(
		pitch - .18 * shock - .17 * burst,
		.05 * sin(t * 1.7) * (1. - _pose.brace),
		.018 * shudder + .22 * _pose.stagger
	)
	body.rotation = body.rotation.lerp(Vector3(.23, 0, -.106), _fall)
	var aperture: float = 1. - .41 * shock - .61 * _bend + .56 * minf(0., _wind) - .09 * _heat
	var fire: float = .89 + .12 * sin(t * 6.) + .48 * maxf(_pose.hot, absf(_wind)) + .21 * _heat
	_grate.scale.y = maxf(.012, fire * (1. - _fall) * (1. - .6 * _bend))
	_grate.visible = _fall < .91
	_eye.position = Vector3(.027 * sin(t * 2.7), .26, 1.362)
	aperture += .14 * _pose.brace - .53 * _pose.stagger - .36 * _pose.compression
	_eye.scale.y = maxf(.012, aperture * (1. - _fall))
	_eye.visible = _fall < .94


func _tower(i: int, s: float, t: float) -> void:
	var pressure: float = .04 * sin(t * 7. + i * PI) + .19 * _wind + .18 * _stamp + .59 * _heat
	var open: float = (
		1.33 + pressure + .14 * i + .46 * _pose.brace + .05 * _pose.fire * sin(51. * t)
	)
	vents[i].position = Vector3(s * .81, lerpf(open, 1.23, _fall), -.51)
	vents[i].rotation.z = (
		-s * (.025 + .067 * _heat + .62 * _fall + .23 * _pose.stagger + .17 * _pose.fire)
	)


func _press(i: int, s: float, t: float) -> void:
	var idle: float = .09 * sin(t * 3.1 + i * PI)
	var lift: float = 1.63 * maxf(0., _wind) - .69 * minf(0., _wind)
	var rest: float = 1.33 + idle + lift + .18 * _heat
	var weight: float = maxf(_stamp, maxf(_bend, _fall))
	var height: float = lerpf(rest + .68 * _punch, .89, weight)
	var spread: float = 3.03 + .23 * absf(_wind) - 1.22 * _punch + .17 * _heat + .22 * _fall
	var forward: float = 1.04 + 1.18 * minf(0., _wind) + 1.1 * _punch + .21 * _stamp
	var at: Vector3 = _pose.tool(i, Vector3(s * spread, height, forward))
	impacts[i].position = at
	impacts[i].rotation.y = s * (.08 + .1 * _wind + .27 * _fall - .59 * _pose.squeeze)
	var collar: float = 3.41 + lift * .88 - .59 * weight + .24 * _heat - .64 * _fall
	var joint := Vector3(s * spread, maxf(height + 1.49, collar), forward - .51 * _punch)
	joint = _pose.shoulder(i, joint)
	_caps[i].position = joint
	var charge: float = maxf(_wind, -1.93 * _wind) + .11 * _heat
	var pressure: float = .21 + idle + .71 * maxf(_pose.hot, charge) + .43 * _punch + .34 * _stamp
	_gauges[i].rotation.z = PI * (.5 - pressure * (1. - weight * .71))
	Pressure.link(_arms[i], body.transform * Vector3(1.34 * s, .29, 0), joint)
	Pressure.link(_rods[i], at + Vector3.UP * .66, joint + Vector3.DOWN * .39)


func _leg(i: int, s: float, t: float) -> void:
	var march: float = maxf(_punch, _turn) * (1. - _fall)
	var step: float = t * 22. + i * PI
	var stride: float = maxf(0., sin(step)) * march
	var base := Vector3(s * (1.29 + .22 * _bend + .33 * _fall), 0., .08 + s * .29)
	if _pose.walk.length_squared() <= .001:
		base.y += stride * .24
		base.z -= .33 * march * cos(step)
	base += _pose.foot_offset(i)
	var knee := Vector3(
		s * (1.51 + .16 * _stamp + .28 * _pose.hot), 1.08 + .21 * stride - .26 * _fall, .33 + base.z
	)
	feet[i].position = base
	feet[i].rotation.y = s * (.26 + .26 * _fall)
	_knees[i].position = knee
	Pressure.link(_thighs[i], knee, body.transform * Vector3(s * .77, -.8, 0))
	Pressure.link(_shins[i], base + Vector3.UP * .32, knee)


func draw_overhead(canvas: Node2D, center: Vector2, px: float, angle: float) -> void:
	canvas.draw_set_transform(center, angle, Vector2.ONE * (px / Opener.UNIT))
	_drawing.draw(canvas, float(_clock) * SimClock.TICK_DT)
	canvas.draw_set_transform(Vector2.ZERO, 0., Vector2.ONE)
