class_name CloudManta03
extends Node3D
## A pair of continuous spars sets the phase of every collector and balances
## an independently articulated prow. Two residual waves roll down the tails.
const HOME := Vector3(3.592, 3.512, -11.237)
const SPAN: int = 11
const TAIL: int = 18

var collectors := CloudCollectors03.new()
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
	collectors.mount(self, wing)
	var segment := CloudSolar03.plume()
	for i: int in TAIL * 2:
		plume.append(CloudMetal03.attach(self, segment, paint))
	position = HOME


func pose(d: CloudBattle03) -> void:
	_clock = CloudStunt03.frame(d) * SimClock.TICK_DT
	var a: float = d.age
	var casting: bool = d.stage == d.Stage.CAST
	var foe: bool = casting and d.actor == d.FOE
	var t: float = CloudStunt03.beat(d)
	var action: float = smoothstep(0, 19, a) if foe else 0.
	charge = action * (1. - smoothstep(-21, -2, t))
	thrust = action * smoothstep(-19, 0, t) * (1. - smoothstep(2, d.duration - d.contact - 5, t))
	hit = 0.
	if casting and d.change[3] < 0:
		var force: float = (
			1.27 if d.kind == d.Action.SCRAP else (.67 if d.kind == d.Action.STRIKE else .94)
		)
		hit = force * smoothstep(0, 7, t) * (1. - smoothstep(8, 31, t))
	if a <= d.contact or not casting or t > 0.:
		_angle += (.049 if d.angry else .037) + .043 * thrust
	_swell = sin(_angle)
	_fold = .23 * charge + .81 * thrust if d.kind == d.Action.DIVE else -.25 * charge
	if d.kind == d.Action.TIDE:
		_fold = -.183 * charge - .327 * thrust
	_fold += .3 * hit
	_paint(d, t)
	_fly(d)
	prow.rotation.x = .18 + .08 * cos(_angle) + .25 * thrust - .19 * hit
	prow.rotation.y = .076 * sin(_angle * .51)
	for i: int in 2:
		_wing(i, 2. * i - 1.)
		_tail(i, 2. * i - 1.)
	if d.stage != d.Stage.END and (thrust > 0. or charge > 0. or hit > 0. or d.salvage.ruined()):
		_clear_deck()
	collectors.pose(d)
	if d.stage == d.Stage.END and not d.healed and d.finisher == &"win":
		collectors.break_up(wing, d.age)


func _paint(d: CloudBattle03, t: float) -> void:
	_heat = move_toward(_heat, float(d.angry and not d.healed), .033)
	paint.set_shader_parameter(&"heat", _heat)
	paint.set_shader_parameter(
		&"calm", smoothstep(0, 29, d.age) if d.healed and d.stage == d.Stage.END else 0.
	)
	paint.set_shader_parameter(&"charge", charge)
	paint.set_shader_parameter(&"phase", _angle)
	paint.set_shader_parameter(&"flash", .447 * minf(1., hit) * (1. - smoothstep(8., 23., t)))


func _fly(d: CloudBattle03) -> void:
	var player: Vector3 = CloudFighter03.HOME[d.victim] + Vector3.UP * 1.24
	var home := HOME + Vector3(.34 * sin(_clock * .73), .266 * _swell, .56 * cos(_clock * 1.02))
	var hurt: float = _loss(d, 0) + _loss(d, 2) - .76 * _loss(d, 1)
	var bounce: float = 1. if d.actor != 2 else -1.
	var limp: float = sin(_angle * 1.97) * hurt
	position = home + Vector3(.837 * hit, .39 * hit, -1.167 * hit)
	position.y += .215 * limp - .124 * absf(hurt)
	var nose: float = .136 + .073 * _swell - .279 * hit
	var turn: float = -.326 + .055 * sin(_angle * .71) + .213 * hit * bounce
	var bank: float = (
		-.017 + .105 * cos(_angle * .58) - .164 * hurt + .08 * limp + .256 * hit * bounce
	)
	rotation = Vector3(nose, turn, bank)
	if d.stage == d.Stage.END:
		_leave(d)
	elif d.stage == d.Stage.CAST and d.actor == d.FOE:
		var target := atan2(player.x - home.x, player.z - home.z)
		if d.kind == d.Action.DIVE:
			_dive(player, target)
		elif d.kind == d.Action.TIDE:
			_tide()
		else:
			_lance(target)


func _loss(d: CloudBattle03, id: int) -> float:
	var tick: int = d.salvage.taken[id]
	return smoothstep(4, 26, CloudStunt03.frame(d) - tick) if tick >= 0 else 0.


func _dive(player: Vector3, aim: float) -> void:
	var attitude := Vector3(.471, aim, .087)
	var strike: Vector3 = player - Basis.from_euler(attitude).z * 3.314
	position += Vector3(.726, 1.623, -1.97) * charge
	rotation += Vector3(-.413, -.111, -.335) * charge
	position = position.lerp(strike, thrust)
	rotation = rotation.lerp(attitude, thrust)


func _tide() -> void:
	position += Vector3(.443, .79, -.261) * charge + Vector3(-.614, -.15, 1.294) * thrust
	rotation += Vector3(.302, .163, -.017) * charge
	rotation = rotation.lerp(Vector3(.19, -.316, -.035), thrust)


func _lance(aim: float) -> void:
	var side: float = -1. if aim < -.6 else 1.
	position += Vector3(-1.371 * side, .617, -1.687) * charge
	position += Vector3(-.58, .26, 2.284) * thrust
	rotation += Vector3(-.254, -.324 * side, .452 * side) * charge
	rotation = rotation.lerp(Vector3(.211, aim, -.181 * side), thrust)


func _leave(d: CloudBattle03) -> void:
	var depart: float = smoothstep(14, 142, d.age)
	if d.healed or d.finisher == &"loss":
		var dip: float = sin(PI * smoothstep(0, 77, d.age))
		position += Vector3(-.931, -.565, 1.126) * dip
		position += Vector3(.881, 4.294, -12.724) * depart
		rotation += Vector3(.148, .013, .21) * dip
		rotation += Vector3(-.129, .735, -.347) * depart
	else:
		var fall: float = minf(1., d.age / 114.)
		position += Vector3(5.43 * fall, 3.98 * fall - 18. * fall * fall, -5.7 * fall)
		rotation += Vector3(.926, -.483, 2.39) * fall


func _clear_deck() -> void:
	var lift: float = 0.
	for blade: MeshInstance3D in wing:
		var extents: AABB = blade.global_transform * blade.mesh.get_aabb()
		lift = maxf(lift, .139 - extents.position.y)
	position.y += lift


func _wing(index: int, side: float) -> void:
	var joint := Vector3(side * 1.024, .192, .041)
	for i: int in SPAN:
		var u: float = (i + .5) / SPAN
		var wave: float = cos(_angle - u * 3.86 - index * .16)
		var rise: float = -.182 + sin(PI * u) * .497 + .262 * wave
		rise += .258 * charge - .105 * thrust + .247 * _fold + .221 * hit * (u + .3)
		var sweep: float = .08 + .42 * u + _fold
		var axis := Basis(Vector3.UP, side * sweep) * Basis(Vector3.BACK, side * rise)
		var pitch: float = .413 + .231 * u + .179 * sin(_angle - u * 3.1) - .32 * hit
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
