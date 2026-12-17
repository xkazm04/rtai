extends DuelRig3D
## Hydraulic links stretch between hinges. Both feet stay on the deck during the wind-up.
const Plant = preload("res://dev/boss3d/duel_plant_3d.gd")
const SERVO: String = "res://features/bosses/servo/art/"
const RACK: Texture2D = preload(SERVO + "rack3.png")
const PAD: Texture2D = preload(SERVO + "pad_hazard.png")
const CRATE: Texture2D = preload(SERVO + "crate.png")
const ARM: Texture2D = preload(SERVO + "arm.png")
const TORSO: Texture2D = preload(SERVO + "torso.png")
const HEAD: Texture2D = preload(SERVO + "head.png")

var boom: Array[MeshInstance3D] = []
var thigh: Array[MeshInstance3D] = []
var shin: Array[MeshInstance3D] = []
var _clock: int = -999
var _plant := Plant.new()
var _hips: float = 0
var _wind: float = 0
var _fold: float = 0
var _shift: int = 0
var _crash: int = 0
var _fall: float = 0
var _deploy: float = 0
var _flare: float = 0
var _spin: float = 0
var _cargo: DeliveryCargo = DeliveryCargo.new()
var _guard := ServoGuard3D.new()
var _motion: DeliveryMotion = DeliveryMotion.new()
var _couriers: DeliverySort = DeliverySort.new()
var _wake: DeliveryWake = DeliveryWake.new()


func setup(kit: DuelKit3D) -> void:
	body = kit.part(self, &"Hub", 1)
	for i: int in 2:
		vents.append(kit.part(body, &"Rack", 1))
		_cargo.load_rack(kit, vents[i])
		boom.append(kit.part(self, &"Boom", 1))
		rotor_links.append(kit.part(self, &"Strut", 1))
		rotors.append(kit.part(self, &"Rotor", 1))
		thigh.append(kit.part(self, &"Strut", 1))
		shin.append(kit.part(self, &"Shin", 1))
		feet.append(kit.part(self, &"Claw", 1))
		drones.append(kit.part(self, &"Drone", 2))
	projectile = kit.part(self, &"Parcel", 2)
	eye_offset = Vector3(0, .49, 1.17)
	impacts = rotors
	_couriers.setup(kit, self)
	_wake.mount(self)
	_guard.kit = kit


func animate(d: DuelState3D) -> void:
	var now: int = d.tick - d.approach
	if _crash > 110 or (_clock == now and d.hull > 0):
		return
	_clock = now
	position = DuelKit3D.at(d.boss)
	rotation.y = Plant.bearing(d, rotation.y)
	var t: float = d.tick * SimClock.TICK_DT
	var load_up: bool = d.left > 0 and d.tick >= d.INTRO and d.hull > 0
	_wind = lerpf(_wind, 1.0 - float(d.left) / d.duration if load_up else 0.0, .22)
	_fold = lerpf(_fold, 1.0 if d.broken else 0.0, .14)
	_shift = mini(80, _shift + 1) if d.phase == 2 else 0
	_crash = _crash + 1 if d.hull <= 0 else 0
	_fall = smoothstep(7, 33, _crash)
	_deploy = smoothstep(12, 31, _shift)
	_flare = smoothstep(11, 28, _shift) * (1. - smoothstep(30, 52, _shift)) * (1. - _fall)
	var spin: float = (.19 + _wind * .31 + .1 * _deploy) * (1. - .82 * _fold)
	if d.freeze == 0 or _crash:
		_spin = fmod(_spin + spin * (1. - _fall), TAU)
	_body(t)
	_motion.pose(d, self)
	_guard.animate(d, self)
	react(d)
	_plant.place(d, self, _motion.stance(-1.), _motion.stance(1.))
	body.position.x += _plant.sway
	body.rotation.z -= _plant.sway * .35
	for i: int in 2:
		var side: float = i * 2 - 1
		_wing(i, side)
		_leg(i, side)
		_lift(i, side, d)
		if _crash == 1:
			_cargo.release_drone(drones[i], global_basis, side)
	var clear: float = smoothstep(1, 21, _shift) * (1. - smoothstep(38, 61, _shift))
	_couriers.dispatch(d, self, maxf(clear, _motion.sweep))
	_cargo.fly(d, self)
	_wake.draw_trails(d, _couriers.parcels, self)
	_cargo.unload(d.returns, global_basis, _shift, _crash)
	_cargo.advance()


func _body(t: float) -> void:
	var buckle: float = smoothstep(2, 9, _shift) * (1. - smoothstep(10, 23, _shift))
	var kick: float = smoothstep(0, 8, _crash) * (1. - smoothstep(8, 24, _crash))
	var bounce: float = smoothstep(33, 38, _crash) * (1. - smoothstep(38, 45, _crash))
	_hips = 3.28 + sin(t * 3) * .075 - .8 * _fold - .25 * _wind
	_hips += .86 * _flare - .36 * buckle + .26 * kick
	_hips = lerpf(_hips, 1.37, _fall) + .14 * bounce
	var lean: float = .13 * _wind + .52 * _fold - .66 * _flare
	var z: float = .44 * _wind - .53 * kick
	body.position = Vector3(.26 * _fall, _hips, lerpf(z, -.16, _fall))
	body.rotation = Vector3(
		lerpf(lean - .37 * kick, .41, _fall), .07 * sin(t * 2), -.46 * _fall + .12 * bounce
	)


func _wing(i: int, side: float) -> void:
	if vents[i].top_level:
		return
	var angle: float = .14 - .44 * _fold
	var hinge: float = smoothstep(12 + i * 4, 30 + i * 4, _shift)
	var snap: float = .21 * _flare
	vents[i].position = Vector3(
		side * (1.72 + .52 * hinge), 1.01 + .28 * _wind - .31 * hinge, -.62 - .24 * hinge
	)
	vents[i].rotation = Vector3(
		-.14 - .21 * _wind - .21 * hinge, side * -.14, side * lerpf(angle, 1.06 + snap, hinge)
	)
	_motion.rack(vents[i], side)
	if _crash == 3 + i * 4:
		_cargo.release_rack(vents[i], global_basis, side)


func _leg(i: int, side: float) -> void:
	var hip: Vector3 = body.transform * Vector3(side * .56, -.94, 0)
	var toe: Vector3 = _plant.ankle(i, self)
	var knee: Vector3 = Vector3(
		side * (1.49 + .32 * _fold + .21 * _fall), _hips * .49, .69 + .42 * _wind
	)
	knee += (toe - Vector3(side * 2.28, 0, -.23 + side * .37)) * .51
	knee.y += (body.position.y - _hips) * .53
	knee.z -= _motion.sweep * .58
	toe += Vector3.RIGHT * side * .54 * _fall
	feet[i].position = toe
	feet[i].rotation.y = side * (.34 + .63 * _fall) + _plant.turn(i, self)
	DuelKit3D.link(thigh[i], hip, knee)
	DuelKit3D.link(shin[i], knee, toe + Vector3.UP * .32)


func _lift(i: int, side: float, d: DuelState3D) -> void:
	var shoulder: Vector3 = body.transform * Vector3(side * 1.04, .26, .13)
	var elbow: Vector3 = Vector3(side * (2.19 + .45 * _flare), _hips - .49, .49 - _wind)
	var hand: Vector3 = Vector3(
		side * (3.23 + .98 * _flare), 1.63 + sin(d.tick * .058 + i) * .16, 1.57
	)
	hand.y += -_fold + 2.56 * _flare + .36 * _deploy
	hand.z -= _wind * .47
	hand = hand.lerp(Vector3(3.77 * side, .353, 1.98 + side * .34), _fall)
	var tilt: float = lerpf(.54 + .47 * _deploy, .12, _fall)
	var axle: Basis = Basis(Vector3.BACK, -side * .27 * (1. - _fall)) * Basis(Vector3.RIGHT, tilt)
	var blade: Transform3D = _motion.blade(side, Transform3D(axle, hand))
	blade = _guard.blade(side, blade)
	hand = blade.origin
	axle = blade.basis
	# Support the rotating rim on the deck even during a stagger.
	hand.y = maxf(hand.y, 1.158 * sqrt(maxf(0., 1. - axle.y.y ** 2)) + .22 * axle.y.y)
	elbow = _guard.elbow(side, _motion.elbow(side, elbow, shoulder, hand))
	DuelKit3D.link(boom[i], shoulder, elbow)
	rotors[i].position = hand
	rotors[i].basis = axle * Basis(Vector3.UP, side * _spin)
	DuelKit3D.link(rotor_links[i], elbow, hand + axle.y * _motion.socket(side))


func draw_overhead(canvas: Node2D, p: Vector2, px: float, rot: float) -> void:
	var view: DuelIntro3D = canvas as DuelIntro3D
	var d: DuelState3D = view.state
	var side: Vector2 = Vector2.RIGHT.rotated(rot)
	view.draw_circle(view.project(d.boss, 0), px * 1.65, Color(.06, .03, .1, .33))
	for s: float in [-1., 1.]:
		var hand: Vector2 = d.boss + d.facing * 1.56 + side * s * 3.1
		var disc: Vector2 = view.project(hand, 1.58)
		var elbow: Vector2 = p + side * s * .74 * px
		view.piece(
			ARM,
			elbow.lerp(disc, .5),
			elbow.direction_to(disc).angle() - PI * .5,
			Vector2(.6 * px, elbow.distance_to(disc))
		)
		view.piece(PAD, disc, (d.tick - d.approach) * .087 * s, Vector2.ONE * 1.88 * px)
		var wing: Vector2 = view.project(d.boss + side * s * 1.65 - d.facing * .63, 4.)
		view.piece(RACK, wing, rot, Vector2(2.94, 2.38) * px)
	view.piece(TORSO, p, rot, Vector2(1.84, 1.76) * px)
	view.piece(HEAD, p + d.facing * px * .78, rot, Vector2(1.17, 1.35) * px)


func draw_token(canvas: Node2D, point: Vector2, angle: float, size: float) -> void:
	var view: DuelIntro3D = canvas as DuelIntro3D
	view.piece(CRATE, point, angle, Vector2.ONE * size)
