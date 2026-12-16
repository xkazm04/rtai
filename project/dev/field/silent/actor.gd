class_name SilentActor06
extends Node3D
## A common biped rig drives the carrier and the tall binocular porters.

const PORTER := preload("res://dev/field/silent/porter.gd")
const CARRIER := preload("res://dev/field/silent/carrier.gd")

var frame := Node3D.new()
var head := Node3D.new()
var thighs: Array[Node3D] = []
var shins: Array[Node3D] = []
var ankles: Array[Node3D] = []
var arms: Array[Node3D] = []
var wrists: Array[Node3D] = []
var paint: ShaderMaterial
var _tall: bool
var _pace: float = .0
var _kneel: float = 1.
var _motion: bool
var _bundle: Node3D


func build(guard: bool, mat: ShaderMaterial, motion: bool) -> void:
	_tall = guard
	_motion = motion
	paint = mat.duplicate() as ShaderMaterial if guard else mat
	add_child(frame)
	frame.add_child(head)
	if guard:
		_place(frame, PORTER.new().body())
		_place(head, PORTER.new().optic())
		head.position = Vector3(0., .476, 0.)
		_limbs(PORTER.new().thigh(), PORTER.new().shin(), PORTER.new().shoe())
	else:
		_carrier()


func _carrier() -> void:
	_place(frame, CARRIER.new().body())
	var shell := SilentArt06.mount(head, RivetShell3D.new().helmet(), paint)
	shell.scale = Vector3.ONE * 1.57
	head.position = Vector3(0., .691, .048)
	_limbs(CARRIER.new().thigh(), CARRIER.new().shin(), CARRIER.new().shoe())
	for side: int in [-1, 1]:
		var shoulder := Node3D.new()
		frame.add_child(shoulder)
		shoulder.position = Vector3(.504 * side, .091, .004)
		_place(shoulder, CARRIER.new().arm(side))
		arms.append(shoulder)
		var elbow := Node3D.new()
		shoulder.add_child(elbow)
		elbow.position = Vector3(0., -.393, .016)
		_place(elbow, CARRIER.new().cuff(side))
		wrists.append(elbow)
	var packet := SilentArt06.new()
	packet.box(Vector3(.0, -.038, -.452), Vector3(.687, .475, .243), packet.SAFETY, .068)
	packet.box(Vector3(.0, -.038, -.578), Vector3(.477, .271, .034), packet.EGG, .012)
	packet.box(Vector3(.0, -.038, -.601), Vector3(.134, .497, .034), packet.NAVY, .013)
	packet.box(Vector3(.0, -.038, -.627), Vector3(.091, .136, .021), packet.AQUA, .013)
	_bundle = SilentArt06.mount(frame, packet.finish(), paint)


func _place(root: Node3D, shape: Mesh) -> void:
	@warning_ignore("return_value_discarded")
	SilentArt06.mount(root, shape, paint)


func _limbs(thigh: Mesh, shin: Mesh, shoe: Mesh) -> void:
	for i: int in 2:
		var hip := Node3D.new()
		var knee := Node3D.new()
		var ankle := Node3D.new()
		add_child(hip)
		hip.add_child(knee)
		knee.add_child(ankle)
		knee.position.y = -.711 if _tall else -.431
		ankle.position.y = -.663 if _tall else -.403
		thighs.append(hip)
		shins.append(knee)
		ankles.append(ankle)
		_place(hip, thigh)
		_place(knee, shin)
		_place(ankle, shoe)


func carry(s: SilentRun06) -> void:
	var m: SilentMotion06 = s.runner
	_bundle.visible = s.papers > 0
	position = SilentArt06.world(m.at)
	rotation.y = PI * .5 - m.face
	_pace = lerpf(_pace, clampf(m.speed / 1.53, 0., 1.), .29)
	var phase: float = m.gait * 4.86
	var work: bool = s.operating >= 0
	var low: float = 1. if m.tucked and not work else (.0 if m.loud or work else .42)
	_kneel = move_toward(_kneel, low, .062)
	var shift: float = sin(phase * 2.) * .038 * _pace + _idle(s.tick) * .018
	var pelvis: float = .943 - .24 * _kneel + shift
	frame.position.y = pelvis + .292
	frame.rotation.x = .114 + .186 * _kneel + .08 * _pace
	frame.rotation.y = sin(phase) * .121 * _pace
	head.rotation.x = -frame.rotation.x - .057
	head.rotation.y = (.104 * _kneel + _idle(s.tick) * .136) * (1. - _pace)
	for i: int in 2:
		var side: int = i * 2 - 1
		var cycle: float = phase + i * PI
		_leg(i, pelvis, cycle, .342)
		arms[i].rotation.z = side * (.29 + _kneel * .235)
		arms[i].rotation.x = .29 + sin(cycle) * .614 * _pace
		wrists[i].rotation.x = -.705 + sin(cycle) * .077 * _pace
		if work:
			arms[i].rotation.x = -.42 + .135 * sin(s.press * .192 + i * PI)
			wrists[i].rotation.x = -1.426


func scan(g: SilentWarden06, tick: int) -> void:
	position = SilentArt06.world(g.at)
	rotation.y = PI * .5 - g.bearing
	_pace = lerpf(_pace, clampf(g.pace / 1.25, 0., 1.), .214)
	var phase: float = g.stride * 3.47
	var pelvis: float = 1.428 + .046 * sin(phase * 2.) * _pace
	frame.position.y = pelvis
	frame.rotation.z = cos(phase) * .053 * _pace
	head.rotation.x = .051 + .107 * g.certainty + .037 * _idle(tick)
	head.rotation.y = sin(phase + .733) * .063 * _pace
	paint.set_shader_parameter(&"panic", g.certainty)
	for i: int in 2:
		_leg(i, pelvis, phase + i * PI, .495)


func _idle(tick: int) -> float:
	return sin(tick * .047) if _motion else 0.


func _leg(i: int, pelvis: float, t: float, span: float) -> void:
	var side: int = i * 2 - 1
	var upper: float = -shins[i].position.y
	var lower: float = -ankles[i].position.y
	var lift: float = pow(maxf(.0, cos(t)), 2.) * (.183 if _tall else .147) * _pace
	var floor_y: float = .192 if _tall else .184
	var forward: float = sin(t) * span * _pace + side * .106 * (1. - _pace)
	var height: float = pelvis - floor_y - lift
	var d: float = clampf(Vector2(height, forward).length(), .18, upper + lower - .002)
	var bend: float = acos(
		clampf((d * d + upper * upper - lower * lower) / (2. * d * upper), -1., 1.)
	)
	var shin: float = (
		PI - acos(clampf((upper * upper + lower * lower - d * d) / (2. * upper * lower), -1., 1.))
	)
	thighs[i].position = Vector3(side * (.216 if _tall else .236), pelvis, 0.)
	thighs[i].rotation.x = -atan2(forward, height) - bend
	shins[i].rotation.x = shin
	ankles[i].rotation.x = -thighs[i].rotation.x - shin + .966 * lift
	ankles[i].rotation.y = side * (.051 if _tall else .139)
