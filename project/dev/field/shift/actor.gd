class_name ShiftActor01
extends Node3D
## Separate torso, swivel head, wrists, knees and ankles stay linked while walking.
var body: MeshInstance3D
var head: MeshInstance3D
var upper: Array[MeshInstance3D] = []
var lower: Array[MeshInstance3D] = []
var arms: Array[MeshInstance3D] = []
var hands: Array[MeshInstance3D] = []
var role: int
var chart: MeshInstance3D
var _pulse: MeshInstance3D
var _phase: float = 0.
var _gait: float = 0.
var _ink: Material
var _height: float
var _drive := preload("res://dev/field/shift/treads.gd").new()


func build(kind: int, material: Material) -> void:
	role = kind
	_ink = material
	if role == 2:
		_tracks()
		return
	var medic: bool = role == 1
	if medic:
		_medic()
	else:
		_worker()
	_height = 2.202 if medic else 1.683
	var thigh: Mesh = upper[0].mesh
	var leg: Mesh = lower[0].mesh
	var arm: Mesh = arms[0].mesh
	var fist: Mesh = hands[0].mesh
	upper.append(ShiftKit01.mount(self, thigh, _ink))
	lower.append(ShiftKit01.mount(upper[1], leg, _ink))
	arms.append(ShiftKit01.mount(body, arm, _ink))
	hands.append(ShiftKit01.mount(arms[1], fist, _ink))
	for i: int in 2:
		var s: int = i * 2 - 1
		upper[i].position = Vector3(s * .14, 1.05, 0) if medic else Vector3(s * .208, .65, 0)
		lower[i].position.y = -.433 if medic else -.238
		arms[i].position = Vector3(s * .307, 1.736, 0) if medic else Vector3(s * .438, 1.198, 0)
		hands[i].position.y = -.32 if medic else -.275
		hands[i].scale.x = s


func _worker() -> void:
	const Kit = preload("res://dev/field/shift/rivet.gd")
	body = ShiftKit01.mount(self, Kit.new().torso(), _ink)
	head = ShiftKit01.mount(body, RivetShell3D.new().helmet(), _ink)
	head.scale = Vector3.ONE * 1.18
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(head, preload("res://dev/field/shift/mask.gd").new().hardware(), _ink)
	upper.append(ShiftKit01.mount(self, Kit.new().thigh(), _ink))
	lower.append(ShiftKit01.mount(upper[0], Kit.new().boot(), _ink))
	arms.append(ShiftKit01.mount(body, Kit.new().arm(), _ink))
	hands.append(ShiftKit01.mount(arms[0], Kit.new().fist(), _ink))


func _medic() -> void:
	const Kit = preload("res://dev/field/shift/patch.gd")
	body = ShiftKit01.mount(self, Kit.new().torso(), _ink)
	head = ShiftKit01.mount(body, Kit.new().head(), _ink)
	_pulse = ShiftKit01.mount(head, Kit.new().pulse(), _ink, Vector3(0, -.016, .434))
	upper.append(ShiftKit01.mount(self, Kit.new().thigh(), _ink))
	lower.append(ShiftKit01.mount(upper[0], Kit.new().boot(), _ink))
	arms.append(ShiftKit01.mount(body, Kit.new().arm(), _ink))
	hands.append(ShiftKit01.mount(arms[0], Kit.new().fist(), _ink))
	chart = ShiftKit01.mount(body, Kit.new().board(), _ink)
	chart.position = Vector3(0, 1.561, .546)
	chart.rotation.x = .406


func _tracks() -> void:
	const Kit = preload("res://dev/field/shift/tow.gd")
	body = ShiftKit01.mount(self, Kit.new().hull(), _ink)
	head = ShiftKit01.mount(body, Kit.new().head(), _ink)
	_height = .973
	_drive.fit(self, _ink)


func animate(tick: int, stride: float, speech: bool, task: bool) -> void:
	var t: float = tick / 60. + role * 1.842
	_phase += minf(.105, stride) * (4.39 if role == 0 else 3.36)
	_gait = move_toward(_gait, clampf(stride * 16., 0., 1.), .14)
	var bounce: float = .012 * sin(t * 3.1)
	bounce += .024 * sin(_phase * 2. - 1.4) * _gait
	body.position.y = bounce
	body.rotation.z = .021 * sin(_phase) * _gait
	body.rotation.x = 0.
	body.rotation.y = .094 * cos(_phase) * _gait
	head.position.y = _height + .009 * sin(t * 2.7)
	head.rotation.y = .13 * sin(t * 1.7)
	head.rotation.z = .077 * sin(t * 2.27)
	head.rotation.x = .103 * sin(t * 8.15) if speech else .036 * cos(t * 2.07)
	if _pulse:
		var cycle := fposmod(t * 1.36, 1.)
		var rise := sin(PI * smoothstep(.04, .48, cycle))
		_pulse.scale.y = .463 + rise * .713 + (.219 if speech else 0.)
	if task:
		head.rotation.x += .173
	if role == 2:
		_drive.roll(transform)
		head.rotation.y += .214 * sin(t * 3.14)
		body.rotation.x = .023 * sin(t * 13.) * _gait
		return
	for i: int in 2:
		_step(i, t, task or speech)


func _step(i: int, t: float, working: bool) -> void:
	var side: float = i * 2. - 1.
	var phase: float = _phase + i * PI
	var lift: float = maxf(0., cos(phase)) * _gait
	var stride: float = sin(phase) * _gait
	var reach: float = .732 if role == 0 else .525
	upper[i].rotation.x = -stride * reach - lift * .54
	lower[i].rotation.x = lift * .865
	var elbow: float = .66 if working else .15
	arms[i].rotation.x = stride * .523 - elbow * .47 + .05 * sin(t * 2.56)
	arms[i].rotation.z = side * (.158 + .046 * sin(t * 3.04))
	hands[i].rotation.y = 0.
	hands[i].rotation.x = -.216 - elbow * .7
	if working:
		hands[i].rotation.x -= (.5 + .5 * side) * (.4 + .234 * sin(t * 5.87))
	if role == 1:
		arms[i].rotation = Vector3(-.406, .01, side * .022)
		hands[i].rotation = Vector3(-1.428, side * -.202, side * -.097)
		chart.rotation.y = 0.
		chart.position.y = 1.561
		chart.rotation.x = .421 + .041 * sin(t * 3.75)


func operate(trial: ShiftTrial01, leading: bool) -> void:
	var punch := sin(absf(trial.pulse) * PI / 18.)
	var nod := .188 if trial.pulse > 0 or trial.saved else -.23
	head.rotation.x += punch * nod
	if not leading:
		head.rotation.y += punch * .163
		return
	var value := trial.cursor - .5
	if trial.station == ShiftQuay01.Site.SCALE:
		body.position.y += .105 * trial.cursor
		body.rotation.z -= .113 * trial.cursor
		head.rotation.x -= trial.cursor * .39
	else:
		head.rotation.y += .741 * value
		body.rotation.z += .119 * value
	if role == 0:
		arms[1].rotation.x -= .521 + trial.cursor * .446 - punch * .429
		hands[1].rotation.y += .916 * value
	elif role == 1:
		chart.rotation.y = .461 * value
		chart.position.y -= .062 * punch
		hands[1].rotation.x -= .153 * punch


func salute(age: int) -> void:
	var rise := sin(PI * clampf(age / 53., 0., 1.))
	head.rotation.x -= .173 * rise
	head.rotation.z += .245 * rise
	body.position.y += .063 * rise
	if role == 0:
		arms[1].rotation.x -= rise * 1.78
		arms[1].rotation.z += rise * .49
	elif role == 1:
		chart.position.y += .147 * rise
		hands[0].rotation.x -= .484 * rise
		hands[1].rotation.x -= .484 * rise


# Rivet anticipates the throw, cradles the case, then lifts at the elbow.
func receive(age: int, paid: int) -> void:
	var reach := smoothstep(6., 22., age) * (1. - smoothstep(4., 24., paid))
	var kick := smoothstep(26., 31., age) * (1. - smoothstep(31., 44., age))
	var pitch := sin(PI * smoothstep(.0, 22., paid))
	var gaze := smoothstep(9., 31., age) * (1. - smoothstep(52., 98., age))
	head.rotation.x += .269 * gaze - .221 * pitch
	head.rotation.y += .131 * reach
	body.rotation.x = .082 * kick - .057 * pitch
	for k: int in 2:
		var s := float(k * 2 - 1)
		var upper_arm := arms[k]
		upper_arm.rotation.x = (
			lerpf(upper_arm.rotation.x, -1.24 + .139 * kick, reach) - .739 * pitch
		)
		upper_arm.rotation.z = lerpf(upper_arm.rotation.z, -.107 * s, reach) + s * .243 * pitch
		hands[k].rotation.x = lerpf(hands[k].rotation.x, -.231, reach)
		hands[k].rotation.y = s * .231 * reach
