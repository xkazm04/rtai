extends Node3D
## A common biped rig drives the carrier and the tall binocular porters.

const PORTER := preload("res://dev/field/silent/porter.gd")
const WEAPON := preload("res://dev/field/silent/weapon.gd")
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
var _hand: MeshInstance3D
var _claw: Node3D
var _jaws: Array[MeshInstance3D] = []
var _aim: float = .0


func build(guard: bool, mat: ShaderMaterial, motion: bool) -> void:
	_tall = guard
	_motion = motion
	paint = mat.duplicate() as ShaderMaterial
	paint.set_shader_parameter(&"unit", 1.)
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
	_weapons()
	var packet := SilentArt06.new()
	packet.box(Vector3(.0, -.038, -.452), Vector3(.687, .475, .243), packet.SAFETY, .068)
	packet.box(Vector3(.0, -.038, -.578), Vector3(.477, .271, .034), packet.EGG, .012)
	packet.box(Vector3(.0, -.038, -.601), Vector3(.134, .497, .034), packet.NAVY, .013)
	packet.box(Vector3(.0, -.038, -.627), Vector3(.091, .136, .021), packet.AQUA, .013)
	_bundle = SilentArt06.mount(frame, packet.finish(), paint)


func _weapons() -> void:
	# The mesh builder retains its surfaces. Give every moving part its own builder.
	_hand = SilentArt06.mount(wrists[0], WEAPON.new().sidearm(), paint, Vector3(.0, -.62, .076))
	_claw = Node3D.new()
	wrists[0].add_child(_claw)
	_claw.position = Vector3(.0, -.63, .075)
	_claw.rotation = Vector3(PI * .5, .0, 1.327)
	for side: int in [-1, 1]:
		var blade: Mesh = WEAPON.new().shear(side)
		var pin := Vector3(side * .081, .0, .027)
		_jaws.append(SilentArt06.mount(_claw, blade, paint, pin))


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
