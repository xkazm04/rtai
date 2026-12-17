class_name CloudFighter03
extends Node3D
## A small forward-kinematic rig for each postal bot. Feet stay on the
## carrier while the chassis loads up. The struts follow separate knee hubs.
const HOME: Array[Vector3] = [
	Vector3(-.643, 0, -.496), Vector3(-4.551, 0, -2.931), Vector3(-3.758, 0, -6.212)
]
const YAW: Array[float] = [1.475, 1.263, 1.279]
const HEIGHT: Array[float] = [.939, .967, 1.037]
const WAIST: Array[float] = [1.207, 1.956, 1.314]
const NECK: Array[float] = [.836, .632, .731]
const SHOULDER: Array[Vector3] = [
	Vector3(.51, .106, 0), Vector3(.427, .151, 0), Vector3(.789, .21, 0)
]
var rifle: CloudRifle03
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
var _path := CloudStunt03.new()


func build(index: int) -> void:
	id = index
	position = HOME[id]
	scale = Vector3.ONE * HEIGHT[id]
	chest = CloudMetal03.attach(self, CloudShells03.chest(id), paint)
	head = CloudMetal03.attach(chest, CloudFaces03.make(id), paint, Vector3.UP * NECK[id])
	if id == 0:
		rifle = CloudRifle03.new()
		chest.add_child(rifle)
		rifle.build(paint)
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
	_path.play(d, id, aim)
	_off = _path.release
	_load = _path.load_up
	_link = _path.link + _path.scrap
	_hurt = _path.hurt
	_ward = _path.ward + _path.brace
	_down = move_toward(_down, float(d.hp[id] == 0), .052)
	glow = move_toward(glow, float(d.stage == d.Stage.CHOOSE and d.actor == id), .11)
	_path.lights(paint, glow, d.change[id])
	position = _path.at
	rotation = Vector3(_path.pitch, _path.yaw, _path.roll)
	_pose_special(d)
	_torso(aim)
	_limbs()
	if rifle:
		rifle.seat(d, self, aim)


func _pose_special(d: CloudBattle03) -> void:
	_cheer = 0.
	if d.stage == d.Stage.END and d.healed and d.hp[id] > 0:
		_cheer = smoothstep(0, 23, d.age) * (1. - smoothstep(103, 140, d.age))
	if id == 1:
		shade.visible = _link > .1
		var open: float = smoothstep(.272, .951, _link)
		shade.scale = Vector3(.054 + open, .96, .054 + open)
	if id == 2:
		position += Vector3.UP * 1.254 - basis.y * 1.21
	# Recoil compresses the suspension once the soles or tread meet the deck.
	var lift: float = maxf(0., (.081 if id == 1 else 0.) - position.y)
	if id == 2:
		lift = maxf(lift, .584 * HEIGHT[id] - wheel.global_position.y)
	position.y += lift
	_spring = minf(lift / HEIGHT[id], .079 if id == 2 else .23)


func _torso(aim: Vector3) -> void:
	var breath: float = sin(_path.clock * 3.1)
	var low: float = .17 if id == 2 else .41
	var rise: float = WAIST[id] + .033 * breath - .169 * _load + .081 * _off - .127 * _ward
	chest.position = Vector3(
		0, rise - _down * low - _spring, .065 * glow + .23 * _off * float(id == 1)
	)
	chest.rotation.x = (
		.067
		+ .037 * breath
		+ .171 * _load
		+ .076 * _off
		- .361 * _hurt
		+ .486 * _down
		+ .148 * _path.mourn
	)
	chest.rotation.y = (
		.056 * sin(_path.clock * 1.65)
		- .708 * _load
		+ .536 * _off
		- .414 * _ward
		+ .62 * _path.scrap
		- .473 * _link * float(id == 1)
	)
	chest.rotation.z = .047 * cos(_path.clock * 2.67) + .209 * _hurt - .27 * _path.recoil
	if id == 0:
		chest.rotation.y = .047 * breath - .091 * _ward - .062 * _load
		chest.rotation.x += -.183 * _load - .15 * _off
		chest.rotation.z *= .34
	_path.track(head, chest.to_local(aim), _down, _cheer)
	if id == 2:
		wheel.rotation.x = -.33 * _path.clock + _off * PI * 3.
	if id == 1:
		_path.spread(wings, skirt, _link, _cheer, _off)


func _limbs() -> void:
	for i: int in 2:
		var s: float = i * 2. - 1.
		var socket: Vector3 = SHOULDER[id]
		socket.x *= s
		arms[i].position = socket
		if id == 0:
			_leg(i, s)
			continue
		var forward: float = .17 + .136 * sin(_path.clock * 3. + i * PI)
		if id == 2 and i == 1:
			forward += .665 * (1. - _off)
		forward += 1.17 * _off * (1. if i == 0 else .36) - .75 * _load * s
		forward += 1.02 * _path.brace + .509 * _path.ward - .413 * _path.recoil * s
		forward += _cheer * (.072 if i == 0 else 1.68)
		arms[i].rotation = Vector3(
			-forward,
			0,
			s * (.62 - .37 * _ward + .19 * _link - .44 * (_off - _path.link) * float(id == 1))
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
		_path.umbrella(umbrella, global_basis.orthonormalized(), _cheer)


func _leg(i: int, s: float) -> void:
	var step: float = .217 if id == 1 else .333
	var p := Vector3(step * s, .0, (.389 if id == 0 else -.179) * s)
	p.y += .164 * _off * float(i == 0 and id != 0)
	p.z += (.329 if id == 1 else .093) * s * (_off - _path.ward)
	p.x += .094 * s * _ward
	feet[i].position = p
	feet[i].rotation.y = s * .236
	var hip: Vector3 = chest.transform * Vector3(.199 * s, -.316, 0)
	var ankle: Vector3 = p + Vector3.UP * .188
	var knee: Vector3 = ankle.lerp(hip, .499) + Vector3(.074 * s, .042, .149 + .241 * _load)
	_path.join_leg(legs[i], knee, hip)
	_path.join_leg(shins[i], ankle, knee)
