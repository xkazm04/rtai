class_name CloudManta03
extends Node3D
## A pair of continuous spars sets the phase of every collector and balances
## an independently articulated prow. Two residual waves roll down the tails.
const HOME := Vector3(3.592, 3.512, -11.237)
const SPAN: int = 11
const TAIL: int = 18

var prow: MeshInstance3D
var paint := CloudMetal03.enamel()
var wing: Array[MeshInstance3D] = []
var plume: Array[MeshInstance3D] = []
var charge: float
var thrust: float
var hit: float
var _angle: float
var _swell: float
var _fold: float
var _clock: float
var _heat: float


func build() -> void:
	paint.shader = preload("solar.gdshader")
	var core := CloudMetal03.attach(self, CloudSolar03.hull(), paint)
	core.name = "Collector"
	prow = CloudMetal03.attach(self, CloudCrown03.mask(), paint, Vector3(0, 0, 1.966))
	for i: int in SPAN:
		var mesh := CloudSolar03.vane(i, SPAN)
		for j: int in 2:
			wing.append(CloudMetal03.attach(self, mesh, paint))
	var segment := CloudSolar03.plume()
	for i: int in TAIL * 2:
		plume.append(CloudMetal03.attach(self, segment, paint))
	position = HOME


func pose(d: CloudBattle03) -> void:
	_clock = d.tick * SimClock.TICK_DT
	var a: float = d.age
	var casting: bool = d.stage == d.Stage.CAST
	var foe: bool = casting and d.actor == d.FOE
	var t: float = a - d.contact
	var action: float = smoothstep(0, 26, a) if foe else 0.
	charge = action * (1. - smoothstep(-26, -3, t))
	thrust = action * smoothstep(-21, -3, t) * (1. - smoothstep(8, d.duration - d.contact - 2, t))
	hit = 0.
	if casting and d.change[3] < 0:
		hit = sin(PI * clampf(t / 25., 0., 1.))
	_angle += (.049 if d.angry else .037) + .043 * thrust
	_swell = sin(_angle)
	_fold = .23 * charge + .81 * thrust if d.kind == d.Action.DIVE else -.25 * charge
	_heat = move_toward(_heat, float(d.angry and not d.healed), .033)
	paint.set_shader_parameter(&"heat", _heat)
	paint.set_shader_parameter(
		&"calm", smoothstep(0, 29, d.age) if d.healed and d.stage == d.Stage.END else 0.
	)
	paint.set_shader_parameter(&"charge", charge)
	paint.set_shader_parameter(&"phase", _angle)
	paint.set_shader_parameter(&"flash", .63 * hit)
	_fly(d)
	prow.rotation.x = .18 + .08 * cos(_angle) + .25 * thrust - .19 * hit
	prow.rotation.y = .076 * sin(_angle * .51)
	for i: int in 2:
		_wing(i, 2. * i - 1.)
		_tail(i, 2. * i - 1.)
	if d.stage != d.Stage.END and thrust > 0.:
		_clear_deck()
	if d.stage == d.Stage.END and not d.healed and d.finisher == &"win":
		_disassemble(d.age)


func _fly(d: CloudBattle03) -> void:
	var player: Vector3 = CloudFighter03.HOME[d.victim] + Vector3.UP * 1.27
	var home := HOME + Vector3(.34 * sin(_clock * .73), .266 * _swell, .56 * cos(_clock * 1.02))
	var danger: float = (
		smoothstep(0., 2., d.watch.order.find(3)) if not d.watch.order.is_empty() else 0.
	)
	position = home + Vector3(.69 * hit, .39 * hit + 1.12 * charge, -.88 * hit - 1.62 * charge)
	position.y += .135 * (1. - danger)
	var pitch: float = .136 + .073 * _swell + .331 * thrust - .421 * charge - .29 * hit
	var bank: float = -.017 + .105 * cos(_angle * .58) - .305 * charge
	var direction: float = -.326 + .055 * sin(_angle * .71)
	if d.kind == d.Action.DIVE:
		var aim: Vector3 = home.lerp(player, .707)
		aim.y = 2.283
		position = position.lerp(aim, thrust)
		bank += .338 * thrust
		direction -= .312 * thrust
		pitch -= .109 * thrust
	else:
		position += Vector3(-.531, -.186, 2.1) * thrust
		bank += .049 * thrust
	if d.stage == d.Stage.END:
		var exit: float = smoothstep(8, 109, d.age)
		var peace: bool = d.healed or d.finisher == &"loss"
		if peace:
			position += Vector3(-2, 5.23, -11.) * exit
			bank -= exit * .771
			pitch -= exit * .497
		else:
			position += Vector3(8. * exit, 1.9 * exit - 14. * exit * exit, -6.7 * exit)
			bank += exit * 2.17
			pitch += exit * 1.21
	rotation = Vector3(pitch, direction, bank)


func _clear_deck() -> void:
	var lift: float = 0.
	for blade: MeshInstance3D in wing:
		var extents: AABB = blade.global_transform * blade.mesh.get_aabb()
		lift = maxf(lift, .139 - extents.position.y)
	position.y += lift


func _disassemble(age: int) -> void:
	for i: int in wing.size():
		var part: MeshInstance3D = wing[i]
		var time: float = maxf(0., age - (32. - 1.4 * i)) * SimClock.TICK_DT
		var direction := Vector3(
			-.74 if i % 2 == 0 else .74, .49 * sin(i * 1.13), .44 * cos(i * 2.98)
		)
		part.position += direction * (3.52 * time)
		part.position -= basis.inverse() * Vector3.UP * (4.91 * time * time)
		part.rotate_x(time * (5.2 + 2.6 * cos(i)))


func _wing(index: int, side: float) -> void:
	var joint := Vector3(side * 1.024, .192, .041)
	for i: int in SPAN:
		var u: float = (i + .5) / SPAN
		var wave: float = cos(_angle - u * 3.86 - index * .16)
		var rise: float = -.182 + sin(PI * u) * .497 + .262 * wave
		rise += .328 * charge + .041 * thrust + .247 * _fold
		var sweep: float = .08 + .42 * u + _fold
		var axis := Basis(Vector3.UP, side * sweep) * Basis(Vector3.BACK, side * rise)
		var pitch: float = .413 + .231 * u + .179 * sin(_angle - u * 3.1)
		var part: MeshInstance3D = wing[i * 2 + index]
		var span: Vector3 = axis.x * .645 * side
		part.transform = Transform3D(axis * Basis(Vector3.RIGHT, pitch), joint + .5 * span)
		joint += span


func _tail(index: int, side: float) -> void:
	var joint := Vector3(.64 * side, -.23, -1.69)
	for i: int in TAIL:
		var u: float = (i + .5) / TAIL
		var wave: float = _angle * 1.14 - 5.3 * u + side * .96
		var sway: float = -.261 - 1.11 * sin(PI * u) - side * .153 + .474 * cos(wave)
		var sag: float = -.727 + 1.02 * u + .391 * sin(wave) + side * .109
		var roll: float = side * .34 + .56 * cos(wave)
		var b := Basis(Vector3.UP, sway) * Basis(Vector3.RIGHT, sag) * Basis(Vector3.BACK, roll)
		var above: float = to_global(joint).y
		var travel: Vector3 = basis * (-b.z)
		if above < 1.6 and travel.y < .139:
			var steer: Vector3 = travel
			steer.y = maxf(travel.y, .396 - .641 * above)
			var local_axis: Vector3 = basis.inverse() * steer.normalized()
			b = Basis(Quaternion(-b.z, local_axis)) * b
		var step: Vector3 = -b.z * .524
		var panel: MeshInstance3D = plume[2 * i + index]
		panel.transform = Transform3D(
			b.scaled_local(Vector3(1.47 - .95 * u, 1., 1.)), joint + step * .5
		)
		joint += step
