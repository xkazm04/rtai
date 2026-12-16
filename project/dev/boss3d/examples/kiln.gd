extends DuelRig3D
## Kiln. The two presses share a casting and telescope from independently moving shoulders.
const Plant = preload("res://dev/boss3d/duel_plant_3d.gd")
const Pulse = preload("res://dev/boss3d/examples/kiln_pulse.gd")
const Jet = preload("res://dev/boss3d/examples/kiln_jet.gd")
const Pressure = preload("res://dev/boss3d/examples/kiln_pressure.gd")
const Cast = preload("res://dev/boss3d/examples/kiln_cast.gd")
const Opener = preload("res://dev/boss3d/examples/kiln_opener.gd")

var _plant := Plant.new()
var _pulse := Pulse.new()
var _jet := Jet.new()
var _pose := Pressure.new()
var _drawing := Opener.new()
var _paint: ShaderMaterial
var _eye: MeshInstance3D
var _grate: MeshInstance3D
var _gauges: Array[MeshInstance3D] = []
var _stems: Array[MeshInstance3D] = []
var _arms: Array[MeshInstance3D] = []
var _caps: Array[MeshInstance3D] = []
var _rods: Array[MeshInstance3D] = []
var _thighs: Array[MeshInstance3D] = []
var _knees: Array[MeshInstance3D] = []
var _shins: Array[MeshInstance3D] = []
var _clock: int = -999
var _bend: float = 0.
var _heat: float = 0.
var _fall: float = 0.
var _wreck: int = 0


func setup(kit: DuelKit3D) -> void:
	_paint = kit.armor[1]
	add_child(_jet)
	add_child(_pulse)
	body = _part(self, Cast.new().shell())
	_eye = _part(body, Cast.new().iris())
	_grate = _part(body, Cast.new().grate())
	_grate.position = Vector3(0, -.7, 1.08)
	var pin: ArrayMesh = Cast.new().needle()
	eye_offset = Vector3(0, .26, 1.56)
	var stack: ArrayMesh = Cast.new().stack()
	var sleeve: ArrayMesh = Cast.new().sleeve()
	var upper: ArrayMesh = Cast.new().link()
	var joint: ArrayMesh = Cast.new().cap()
	var piston: ArrayMesh = Cast.new().piston()
	var tool: ArrayMesh = Cast.new().press()
	var knee: ArrayMesh = Cast.new().knee()
	var foot: ArrayMesh = Cast.new().foot()
	for i: int in 2:
		vents.append(_part(body, stack))
		_stems.append(_part(body, sleeve))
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
	rotation.y = Plant.bearing(d, rotation.y)
	_wreck = _wreck + 1 if d.hull == 0 else 0
	_fall = smoothstep(4., 33., _wreck)
	_bend = lerpf(_bend, float(d.broken > 0), .15)
	_heat = move_toward(_heat, float(d.phase == 2), .017)
	_pose.update(d, rotation.y)
	_plant.place(d, self, _pose.stance(-1.), _pose.stance(1.))
	_furnace(d, t)
	for i: int in 2:
		var s: float = i * 2. - 1.
		_tower(i, s, t)
		_press(i, s, t)
		_leg(i, s)
	_jet.animate(d, self)
	_pulse.animate(d)


func _furnace(d: DuelState3D, t: float) -> void:
	var shock: float = d.weight * d.recoil * .1
	var shudder: float = sin(t * 39.) * _bend
	var burst: float = sin(_heat * PI) * (1. - _fall)
	var piston: float = .064 * sin(t * 3.) * (1. - _pose.hot)
	var height: float = 2.76 + piston - .57 * _bend + .49 * burst
	var bounce: float = smoothstep(33., 38., _wreck) * (1. - smoothstep(38., 47., _wreck))
	var motion: Vector3 = _pose.offset
	motion.x += (_plant.sway + .029 * _pose.fire * sin(t * 61.)) * (1. - _pose.brace)
	body.position = Vector3(
		.041 * shudder + motion.x, lerpf(height + motion.y, 1.62, _fall) + .13 * bounce, motion.z
	)
	body.rotation = (
		_pose.tilt
		+ Vector3(
			.32 * _bend - .17 * burst,
			.05 * sin(t * 1.7) * (1. - _pose.hot),
			.018 * shudder - _plant.sway * .35
		)
	)
	body.rotation = body.rotation.lerp(Vector3(.23, 0, -.106), _fall)
	react(d)
	_sight(t, shock)


func _sight(t: float, shock: float) -> void:
	var aperture: float = 1. - .41 * shock - .61 * _bend - .09 * _heat
	aperture -= .58 * _pose.ready + .43 * _pose.stagger + .51 * _pose.compression
	aperture += .14 * _pose.brace - .37 * _pose.crush - .28 * _pose.prep
	var fire: float = .89 + .12 * sin(t * 6.) + .48 * _pose.hot + .21 * _heat
	_grate.scale.y = maxf(.012, fire * (1. - _fall) * (1. - .6 * _bend))
	_grate.visible = _fall < .91
	var watch: float = .027 * sin(t * 2.7) * (1. - _pose.hot)
	_eye.position = Vector3(watch - .28 * _pose.tilt.y, .26 - .06 * _pose.lift, 1.362)
	_eye.scale.y = maxf(.012, aperture * (1. - _fall))
	_eye.visible = _fall < .94


func _tower(i: int, s: float, t: float) -> void:
	var pressure: float = .04 * sin(t * 7. + i * PI) + .59 * _heat
	pressure += 1.02 * _pose.lift - .24 * _pose.prep + .42 * _pose.crush
	pressure += .18 * _pose.ready + .75 * _pose.thrust - .19 * _pose.skid
	var loaded: float = .5 + .5 * s * _pose.side
	pressure += (1.11 - .84 * loaded) * _pose.haul + (.32 + .75 * loaded) * _pose.valve
	pressure += .41 * _pose.wind + .21 * _pose.drag
	var open: float = 1.33 + pressure + .14 * i + .46 * _pose.brace
	open += .05 * _pose.fire * sin(51. * t) + .67 * _pose.intake
	var fan: float = .025 + .067 * _heat + .62 * _fall + .23 * _pose.stagger + .35 * _pose.fire
	fan += .26 * _pose.valve + .16 * _pose.haul
	vents[i].rotation = Vector3(-.64 * _pose.ready - .81 * _pose.punch, 0., -s * fan)
	var socket := Vector3(s * .81, 1.21, -.51)
	var axis: Vector3 = vents[i].basis.y
	var rise: float = lerpf(open, 1.23, _fall) - socket.y
	vents[i].position = socket + axis * rise
	_stems[i].visible = rise > .92
	if _stems[i].visible:
		Pressure.link(_stems[i], socket, socket + axis * (rise - .86))


func _press(i: int, s: float, t: float) -> void:
	var idle: float = .09 * sin(t * 3.1 + i * PI)
	var weight: float = maxf(_bend, _fall)
	var height: float = lerpf(1.33 + idle + .18 * _heat, .89, weight)
	var spread: float = 3.17 + .17 * _heat + .22 * _fall
	# The arms fly back when the boiler buckles, opening the near flank.
	var rest_z: float = 1.04 - 2.67 * _bend * (1. - _fall)
	var at: Vector3 = _pose.tool(i, Vector3(s * spread, height, rest_z))
	impacts[i].position = at
	var turn: float = .08 + .1 * _pose.lift + .27 * _fall - .06 * _pose.squeeze
	turn += .41 * _pose.ready - .08 * _pose.punch - .33 * _pose.load_arc
	impacts[i].rotation.y = s * turn
	var collar: float = 3.41 - .59 * weight + .24 * _heat - .64 * _fall
	var joint := Vector3(s * spread, maxf(height + 1.49, collar), rest_z)
	joint = _pose.shoulder(i, joint, at)
	_caps[i].position = joint
	var charge: float = _pose.hot + .11 * _heat
	var pressure: float = .21 + idle + .71 * charge + .43 * _pose.punch + .34 * _pose.stamp
	_gauges[i].rotation.z = PI * (.5 - pressure * (1. - weight * .71))
	Pressure.link(_arms[i], body.transform * Vector3(1.34 * s, .29, 0), joint)
	Pressure.link(_rods[i], at + Vector3.UP * .66, joint + Vector3.DOWN * .39)


func _leg(i: int, s: float) -> void:
	var base: Vector3 = _plant.ankle(i, self)
	base += Vector3(.33 * _fall * s, .33 * _pose.thrust, -.47 * _pose.thrust)
	var hip: Vector3 = body.transform * Vector3(s * .77, -.8, 0)
	var knee: Vector3 = hip.lerp(base, .54)
	knee += Vector3(s * (.45 + .22 * _pose.stamp + .21 * _pose.hot), .188, .43)
	feet[i].position = base
	feet[i].rotation.y = s * (.26 + .26 * _fall) + _plant.turn(i, self)
	_knees[i].position = knee
	Pressure.link(_thighs[i], knee, hip)
	Pressure.link(_shins[i], base + Vector3.UP * .32, knee)


func draw_overhead(canvas: Node2D, center: Vector2, px: float, angle: float) -> void:
	canvas.draw_set_transform(center, angle, Vector2.ONE * (px / Opener.UNIT))
	_drawing.draw(canvas, float(_clock) * SimClock.TICK_DT)
	canvas.draw_set_transform(Vector2.ZERO, 0., Vector2.ONE)
