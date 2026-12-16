class_name CloudFighter03
extends Node3D
## A small forward-kinematic rig for each postal bot. Feet stay on the
## carrier while the chassis loads up. The struts follow separate knee hubs.
const HOME: Array[Vector3] = [
	Vector3(-1.064, 0, -.268), Vector3(-4.291, 0, -2.822), Vector3(-3.971, 0, -6.667)
]
const YAW: Array[float] = [.66, .884, 1.047]
const HEIGHT: Array[float] = [.939, .967, 1.037]
const WAIST: Array[float] = [1.207, 1.956, 1.314]
const NECK: Array[float] = [.61, .632, .731]
const SHOULDER: Array[Vector3] = [
	Vector3(.51, .106, 0), Vector3(.427, .151, 0), Vector3(.789, .21, 0)
]
var id: int
var palm: Vector3
var head: MeshInstance3D
var paint := CloudMetal03.enamel()
var chest: MeshInstance3D
var glow: float
var legs: Array[MeshInstance3D] = []
var shins: Array[MeshInstance3D] = []
var feet: Array[MeshInstance3D] = []
var arms: Array[MeshInstance3D] = []
var hands: Array[MeshInstance3D] = []
var wings: Array[MeshInstance3D] = []
var wheel: MeshInstance3D
var skirt: MeshInstance3D
var umbrella: MeshInstance3D
var shade: MeshInstance3D
var _cheer: float
var _spring: float
var _load: float
var _off: float
var _ward: float
var _link: float
var _hurt: float
var _down: float
var _clock: float


func build(index: int) -> void:
	id = index
	position = HOME[id]
	scale = Vector3.ONE * HEIGHT[id]
	chest = CloudMetal03.attach(self, CloudShells03.chest(id), paint)
	head = CloudMetal03.attach(chest, CloudFaces03.make(id), paint, Vector3.UP * NECK[id])
	var poses: Array[ArrayMesh] = [CloudLimbs03.shoulder(id), CloudLimbs03.forearm(id)]
	for i: int in 2:
		var arm := CloudMetal03.attach(chest, poses[0], paint)
		arms.append(arm)
		hands.append(
			CloudMetal03.attach(arm, poses[1], paint, Vector3.DOWN * CloudLimbs03.LENGTH[id])
		)
	if id < 2:
		var sole := CloudLimbs03.boot(id)
		var upper := CloudLimbs03.strut(id, true)
		var lower := CloudLimbs03.strut(id, false)
		for i: int in 2:
			feet.append(CloudMetal03.attach(self, sole, paint))
			legs.append(CloudMetal03.attach(self, upper, paint))
			shins.append(CloudMetal03.attach(self, lower, paint))
	else:
		wheel = CloudMetal03.attach(self, CloudShells03.wheel(), paint, Vector3.UP * .557)
		CloudShells03.axle(self, paint)
	if id == 1:
		var feather := CloudLimbs03.pinion()
		for i: int in 2:
			wings.append(CloudMetal03.attach(chest, feather, paint))
		umbrella = CloudMetal03.attach(self, CloudLimbs03.shade(), paint)
		shade = CloudMetal03.attach(
			umbrella, CloudCanopy03.new().open_sail(), paint, Vector3.DOWN * 1.223
		)
		skirt = CloudMetal03.attach(chest, CloudLimbs03.skirt(), paint, Vector3.DOWN * .359)


func pose(d: CloudBattle03, aim: Vector3) -> void:
	_clock = d.tick * SimClock.TICK_DT + id * 2.39
	var active: bool = d.stage == d.Stage.CAST
	var casting: bool = active and d.actor == id
	var t: float = d.age - d.contact
	var weight: float = smoothstep(0, 12, d.age) if casting else 0.
	_load = weight * (1. - smoothstep(-30, -12, t))
	_off = weight * smoothstep(-26, -3, t) * (1. - smoothstep(8, d.duration - d.contact - 2, t))
	_ward = _off if d.kind == d.Action.COVER else 0.
	_link = _off if d.kind == d.Action.LINK else 0.
	_hurt = sin(PI * clampf(t / 23., 0., 1.)) if active and d.change[id] < 0 else 0.
	_down = move_toward(_down, float(d.hp[id] == 0), .052)
	glow = move_toward(glow, float(d.stage == d.Stage.CHOOSE and d.actor == id), .11)
	paint.set_shader_parameter(&"powered", .13 * glow + .46 * _link + .29 * _ward)
	paint.set_shader_parameter(&"flash", .54 * _hurt)
	var fly: float = 0. if id == 1 else _off - _ward
	var move: Vector3 = aim - HOME[id]
	var leap: float = smoothstep(-30, -5, t) * (1. - smoothstep(4, 38, t)) * weight
	position = HOME[id] + move * (.697 * fly) - move.normalized() * (.28 * _load + .34 * _hurt)
	position.y += (sin(fly * PI) * .86 + .123 * leap) * float(id != 2) - .33 * fly
	if id == 1:
		position.y += .16 + .075 * sin(_clock * 2.1) + .52 * _link
	else:
		position.y += .044 * glow
	rotation.y = lerp_angle(YAW[id], atan2(move.x, move.z), .96 * fly)
	_pose_special(d, t)
	_torso(aim)
	_limbs()


func _pose_special(d: CloudBattle03, t: float) -> void:
	_cheer = 0.
	if d.stage == d.Stage.END and d.finisher == &"win" and d.hp[id] > 0:
		_cheer = smoothstep(0, 23, d.age) * (1. - smoothstep(78, 102, d.age))
	if id == 1:
		shade.visible = _link > .1
		var open: float = smoothstep(.272, .951, _link)
		shade.scale = Vector3(.054 + open, .96, .054 + open)
	if id == 2:
		var jump: float = smoothstep(-24, 3, t) if _link > 0. else 0.
		rotation.x = TAU * jump - 1.144 * _link
		position += Vector3.UP * 1.254 - basis.y * 1.21
		position += Vector3(.507, .319, 0.) * _link
		position.y += .792 * sin(_link * PI) * float(t < 0.)
	# Recoil compresses the suspension once the soles or tread meet the deck.
	var lift: float = maxf(0., (.051 if id == 1 else 0.) - position.y)
	if id == 2:
		lift = maxf(lift, .562 * HEIGHT[id] - wheel.global_position.y)
	position.y += lift
	_spring = minf(lift / HEIGHT[id], .079 if id == 2 else .23)


func _torso(aim: Vector3) -> void:
	var breath: float = sin(_clock * 3.1)
	var low: float = .17 if id == 2 else .41
	var rise: float = WAIST[id] + .033 * breath - .136 * _load + .067 * _off
	chest.position = Vector3(
		0, rise - _down * low - _spring, .065 * glow + .23 * _off * float(id == 1)
	)
	chest.rotation.x = (
		.067 + .037 * breath + .19 * _load + .121 * _off - .361 * _hurt + .486 * _down
	)
	chest.rotation.y = .056 * sin(_clock * 1.65) - .56 * _load + .53 * _off - .43 * _ward
	chest.rotation.z = .047 * cos(_clock * 2.67) + .163 * _hurt
	var gaze: Vector3 = to_local(aim)
	head.rotation.y = clampf(atan2(gaze.x, gaze.z) - chest.rotation.y, -.32, .48)
	head.rotation.x = -.145 - .106 * glow + .366 * _down - .11 * _link - .312 * _cheer
	if id == 2:
		wheel.rotation.x = -.33 * _clock + _off * PI * 3.
	if id == 1:
		for i: int in 2:
			var s: float = i * 2. - 1.
			wings[i].position = Vector3(s * .163, .216, -.265)
			wings[i].rotation.y = s * .374 + (PI if i == 0 else 0.)
			wings[i].rotation.z = (-.075 + .127 * sin(_clock * 2.09) + _link * .846 + .453 * _cheer)
			wings[i].scale.x = .843 + .157 * _link
		skirt.rotation.x = .168 + .112 * sin(_clock * 2.) + .385 * _off


func _limbs() -> void:
	for i: int in 2:
		var s: float = i * 2. - 1.
		var socket: Vector3 = SHOULDER[id]
		socket.x *= s
		arms[i].position = socket
		var forward: float = .17 + .136 * sin(_clock * 3. + i * PI)
		if id == 2 and i == 1:
			forward += .665 * (1. - _off)
		forward += 1.17 * _off * (1. if i == 0 else .36) - .75 * _load * s
		forward += _cheer * (.072 if i == 0 else 1.68)
		arms[i].rotation = Vector3(
			-forward, 0, s * (.62 - .37 * _ward + .19 * _link - .44 * _off * float(id == 1))
		)
		var bend: float = [.679, .46, 1.291][id]
		if id == 2 and i == 1:
			bend += .434 * (1. - _off)
		hands[i].rotation = Vector3(-bend - .36 * _load + .261 * _off, 0, -s * .246)
		if id != 2:
			_leg(i, s)
	palm = hands[0].to_global(Vector3.DOWN * CloudLimbs03.REACH[id])
	if id == 1:
		umbrella.position = to_local(palm)
		umbrella.rotation = Vector3(
			-.319 - 1.597 * _off - .58 * _link - .16 * _cheer, .53 * _off, .289 + .109 * _link
		)


func _leg(i: int, s: float) -> void:
	var step: float = .217 if id == 1 else .466
	var p := Vector3(step * s, .0, -.179 * s)
	p.y += maxf(0., -.18 * s * _off)
	feet[i].position = p
	feet[i].rotation.y = s * .236
	var hip: Vector3 = chest.transform * Vector3(.199 * s, -.316, 0)
	var ankle: Vector3 = p + Vector3.UP * .188
	var knee: Vector3 = ankle.lerp(hip, .499) + Vector3(.074 * s, .042, .149 + .241 * _load)
	_link_leg(legs[i], knee, hip)
	_link_leg(shins[i], ankle, knee)


func _link_leg(part: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var axis: Vector3 = b - a
	var z: Vector3 = Vector3.RIGHT.cross(axis).normalized()
	part.transform = Transform3D(Basis(axis.cross(z).normalized(), axis, z), a)
