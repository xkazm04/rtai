class_name DeliveryHub
extends Node3D
## Hydraulic links stretch between hinges. Both feet stay on the deck during the wind-up.
var hub: MeshInstance3D
var rack: Array[MeshInstance3D] = []
var boom: Array[MeshInstance3D] = []
var arm: Array[MeshInstance3D] = []
var rotor: Array[MeshInstance3D] = []
var thigh: Array[MeshInstance3D] = []
var shin: Array[MeshInstance3D] = []
var foot: Array[MeshInstance3D] = []
var drones: Array[MeshInstance3D] = []
var parcel: MeshInstance3D
var _angle: float = 0
var _hips: float = 0
var _wind: float = 0
var _fold: float = 0
var _shift: int = 0
var _crash: int = 0
var _fall: float = 0
var _deploy: float = 0
var _flare: float = 0
var _spin: float = 0
var _return_from: Vector3
var _cargo: DeliveryCargo = DeliveryCargo.new()


func setup(kit: DeliveryKit) -> void:
	hub = kit.part(self, &"Hub", 1)
	for i: int in 2:
		rack.append(kit.part(hub, &"Rack", 1))
		_cargo.load_rack(kit, rack[i])
		boom.append(kit.part(self, &"Boom", 1))
		arm.append(kit.part(self, &"Strut", 1))
		rotor.append(kit.part(self, &"Rotor", 1))
		thigh.append(kit.part(self, &"Strut", 1))
		shin.append(kit.part(self, &"Shin", 1))
		foot.append(kit.part(self, &"Claw", 1))
		drones.append(kit.part(self, &"Drone", 2))
	parcel = kit.part(self, &"Parcel", 2)


func animate(d: DeliveryDuel) -> void:
	if _crash > 110:
		return
	position = DeliveryKit.at(d.boss)
	_angle = lerp_angle(_angle, atan2(d.facing.x, d.facing.y), .16)
	rotation.y = _angle
	var t: float = d.tick * SimClock.TICK_DT
	var load_up: bool = d.left > 0 and d.tick >= d.INTRO and d.hull > 0
	_wind = lerpf(_wind, 1.0 - float(d.left) / d.duration if load_up else 0.0, .22)
	_fold = lerpf(_fold, 1.0 if d.broken else 0.0, .14)
	_shift = mini(80, _shift + 1) if d.phase == 2 else 0
	_crash = _crash + 1 if d.hull <= 0 else 0
	_fall = smoothstep(7, 33, _crash)
	_deploy = smoothstep(12, 31, _shift)
	_flare = smoothstep(11, 28, _shift) * (1. - smoothstep(30, 52, _shift)) * (1. - _fall)
	var slam: float = 0
	if d.move.id == &"pulse" and d.left <= 0:
		slam = maxf(0, 1.0 + d.left / 24.0)
	var spin: float = (.19 + _wind * .31 + .1 * _deploy) * (1. - .82 * _fold)
	if d.freeze == 0 or _crash:
		_spin = fmod(_spin + spin * (1. - _fall), TAU)
	_body(d, t, slam)
	for i: int in 2:
		var side: float = i * 2 - 1
		_wing(i, side)
		_leg(i, side, d)
		_lift(i, side, d, slam)
		_drone(i, side, d, t)
	_parcel(d)
	_cargo.unload(d.returns, global_basis, _shift, _crash)
	_cargo.advance()


func _body(d: DeliveryDuel, t: float, slam: float) -> void:
	var shock: float = sin(d.recoil * PI * .1)
	var buckle: float = smoothstep(2, 9, _shift) * (1. - smoothstep(10, 23, _shift))
	var kick: float = smoothstep(0, 8, _crash) * (1. - smoothstep(8, 24, _crash))
	var bounce: float = smoothstep(33, 38, _crash) * (1. - smoothstep(38, 45, _crash))
	_hips = 3.28 + sin(t * 3) * .075 - .8 * _fold - .58 * slam - .25 * _wind
	_hips += .86 * _flare - .36 * buckle + .26 * kick
	_hips = lerpf(_hips, 1.37, _fall) + .14 * bounce
	var lean: float = .13 * _wind + .52 * _fold - .24 * shock - .66 * _flare
	var z: float = .44 * _wind - .33 * shock - .53 * kick
	hub.position = Vector3(.26 * _fall, _hips, lerpf(z, -.16, _fall))
	hub.rotation = Vector3(
		lerpf(lean - .37 * kick, .41, _fall), .07 * sin(t * 2), -.46 * _fall + .12 * bounce
	)


func _wing(i: int, side: float) -> void:
	if rack[i].top_level:
		return
	var angle: float = .14 - .44 * _fold
	var hinge: float = smoothstep(12 + i * 4, 30 + i * 4, _shift)
	var snap: float = .21 * _flare
	rack[i].position = Vector3(
		side * (1.72 + .52 * hinge), 1.01 + .28 * _wind - .31 * hinge, -.62 - .24 * hinge
	)
	rack[i].rotation = Vector3(
		-.14 - .21 * _wind - .21 * hinge, side * -.14, side * lerpf(angle, 1.06 + snap, hinge)
	)
	if _crash == 3 + i * 4:
		_cargo.release_rack(rack[i], global_basis, side)


func _leg(i: int, side: float, d: DeliveryDuel) -> void:
	var gait: float = (
		sin(d.tick * .17) * side if d.move.id == &"drop" and d.left < -24 and not d.broken else 0.
	)
	var hip: Vector3 = hub.transform * Vector3(side * .56, -.94, 0)
	var knee: Vector3 = Vector3(
		side * (1.49 + .32 * _fold + .21 * _fall), _hips * .49, .69 + .42 * _wind
	)
	var toe: Vector3 = Vector3(
		side * (2.28 + .54 * _fall), maxf(0, gait) * .22 * (1. - _fall), -.23 + side * .37
	)
	foot[i].position = toe
	foot[i].rotation.y = side * (.34 + .63 * _fall)
	DeliveryKit.link(thigh[i], hip, knee)
	DeliveryKit.link(shin[i], knee, toe + Vector3.UP * .32)


func _lift(i: int, side: float, d: DeliveryDuel, slam: float) -> void:
	var rush: float = 0.0
	if d.move.id == &"rush" and d.left <= 0:
		rush = clampf((d.left + 30) * .095, 0, 1) * (1. - _fall)
	var raise: float = _wind if d.move.id == &"pulse" else 0.0
	var shoulder: Vector3 = hub.transform * Vector3(side * 1.04, .26, .13)
	var elbow: Vector3 = Vector3(
		side * (2.19 + .45 * raise + .45 * _flare), _hips - .49 + raise, .49 - _wind
	)
	var hand: Vector3 = Vector3(
		side * (3.23 - 1.29 * rush + .98 * _flare), 1.63 + sin(d.tick * .058 + i) * .16, 1.57
	)
	hand.y += 2.35 * raise - 1.48 * slam - _fold + 2.56 * _flare + .36 * _deploy
	hand.z += rush * 1.27 - _wind * .47
	hand = hand.lerp(Vector3(3.77 * side, .353, 1.98 + side * .34), _fall)
	var tilt: float = .54 + rush * .76 + .47 * _deploy * (1. - rush)
	tilt = lerpf(tilt, .12, maxf(_fall, slam))
	var axle: Basis = Basis(Vector3.BACK, -side * .27 * (1. - _fall)) * Basis(Vector3.RIGHT, tilt)
	# Support the rotating rim on the deck even during a pulse or stagger.
	hand.y = maxf(hand.y, 1.158 * sqrt(maxf(0., 1. - axle.y.y ** 2)) + .22 * axle.y.y)
	DeliveryKit.link(boom[i], shoulder, elbow)
	rotor[i].position = hand
	rotor[i].basis = axle * Basis(Vector3.UP, side * _spin)
	DeliveryKit.link(arm[i], elbow, hand - axle.y * .21)


func _drone(i: int, side: float, d: DeliveryDuel, t: float) -> void:
	if _crash:
		if _crash == 1:
			_cargo.release_drone(drones[i], global_basis, side)
		return
	var dock: Vector3 = hub.transform * rack[i].position
	var hover: Vector3 = Vector3(
		side * (5.1 + .68 * sin(t * 1.9)), 3.45 + .53 * sin(t * 3 + i), 2.3 + cos(t * 2)
	)
	var clear: float = smoothstep(1, 21, _shift) * (1. - smoothstep(38, 61, _shift))
	hover += Vector3(side * 1.74, 1.11, -.52) * clear
	var flight: float = smoothstep(48, 130, d.tick)
	var drone: MeshInstance3D = drones[i]
	drone.position = dock.lerp(hover, flight)
	drone.rotation = Vector3(.08 * sin(t), -side * .43, .21 * cos(t * 3 + i))
	if i == 0 and d.move.id == &"drop" and d.left > -30:
		var over: Vector3 = to_local(DeliveryKit.at(d.target, 5.6))
		drone.position = drone.position.lerp(
			over, (1. - smoothstep(34, 80, d.left)) * smoothstep(-30, 0, d.left)
		)


func _parcel(d: DeliveryDuel) -> void:
	parcel.visible = d.move.id == &"drop" and (d.left > 0 or d.returning > 0) and not _crash
	if not parcel.visible:
		return
	var forward: Vector2 = d.player.direction_to(d.boss)
	# The guarded arc meets the field beside the glove. Keep the lock point at the
	# far edge of the hazard so stepping out never drags the drop along with Rivet.
	var glove: Vector2 = forward * .61 - forward.orthogonal() * .82
	var offset: Vector2 = d.target - d.player
	var edge: float = smoothstep(.17, 1.28, offset.length())
	var guide: Vector2 = glove.slerp(offset.normalized(), edge)
	var contact: Vector2 = d.player + guide * maxf(1., offset.length())
	var catch: Vector3 = DeliveryKit.at(contact, lerpf(1.18, .52, edge) if not d.parry else 1.18)
	if d.returning:
		if d.returning == 23:
			_return_from = catch
		var f: float = 1. - d.returning / 23.
		var end: Vector3 = hub.to_global(Vector3(0, .45, 1.26))
		var arc: float = clampf(_return_from.distance_to(end) * .26, .67, 2.1)
		parcel.global_position = _return_from.lerp(end, f) + Vector3.UP * sin(f * PI) * arc
		parcel.rotation.x = PI + f * TAU
	else:
		var f: float = clampf(1. - d.left / 30., 0., 1.)
		var target: Vector3 = DeliveryKit.at(d.target, .52)
		target = target.lerp(catch, smoothstep(.44, .78, f))
		parcel.global_position = (drones[0].global_position - Vector3.UP * .42).lerp(target, f * f)
		parcel.rotation.x = f * PI
