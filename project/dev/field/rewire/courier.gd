class_name RewireCourier09
extends Node3D
## Rivet uses the existing Express kit with hand-posed links specific to these cards.
const STAGE = RewireClock09.Stage
const CARD = RewireShoe09.Card
var anchor: Vector3
var target: Vector3
var stride: float
var cannon := preload("res://dev/field/rewire/caster.gd").new()
var paint: ShaderMaterial
var coat: MeshInstance3D
var helmet: MeshInstance3D
var sleeves: Array[MeshInstance3D] = []
var gloves: Array[MeshInstance3D] = []
var thighs: Array[MeshInstance3D] = []
var boots: Array[MeshInstance3D] = []
var _aim: float
var _recoil: float
var _overhand: float
var _hum: float
var _load: float
var _hurt: float
var _guard: float
var _attack: float
var _reach: float
var _up: float
var _loss: float
var _swing: float
var _skip: float
var _closing: float
var _hop: float


func build(kit: DuelKit3D) -> void:
	paint = kit.armor[0]
	add_child(cannon)
	cannon.build(paint)
	coat = kit.part(self, &"Coat", 0)
	helmet = kit.part(self, &"Helmet", 0)
	RewireMetal09.new().coat_trim(coat, paint)
	for i: int in 2:
		sleeves.append(kit.part(self, &"Sleeve", 0))
		gloves.append(kit.part(self, &"Glove", 0))
		thighs.append(kit.part(self, &"Thigh", 0))
		boots.append(kit.part(self, &"Boot", 0))


func pose(d: RewireClock09) -> void:
	var t: float = d.age - d.contact
	if d.stage == STAGE.REPLY and t > 0:
		t -= mini(floori(t / d.AGAIN), d.HITS[d.index()] - 1) * d.AGAIN
	_hum = sin(d.tick * .057)
	_hurt = float(d.stage == STAGE.REPLY and d.change > 0 and not d.flipped)
	_hurt *= sin(PI * clampf(t / 25., 0., 1.))
	_up = float(d.stage == STAGE.END and d.hp > 0) * smoothstep(4., 31., d.age)
	_loss = float(d.stage == STAGE.END and d.hp <= 0) * smoothstep(0., 36., d.age)
	var play: float = float(d.stage == STAGE.PLAY)
	_load = play * smoothstep(-48., -28., t) * (1. - smoothstep(-25., -9., t))
	_swing = play * smoothstep(-24., -2., t) * (1. - smoothstep(6., 29., t))
	_attack = _swing * float(RewireShoe09.attacks(d.card))
	_closing = _attack * float(d.card != CARD.ROLL)
	_skip = _swing * float(d.card == CARD.DASH)
	_reach = _swing - _attack - _skip + float(d.card == CARD.ROLL) * _attack
	if d.stage == STAGE.TAKE and d.pledge.paid >= 0:
		_reach = 1. - smoothstep(13., 36., d.age)
		_hurt = sin(PI * smoothstep(8., 27., d.age))
	var raised: bool = d.stage == STAGE.REPLY and not d.flipped
	_guard = (
		float(raised)
		* smoothstep(8., d.contact - 14., d.age)
		* (1. - smoothstep(-26., -3., d.age - d.duration()))
	)
	_hop = sin(_closing * PI) * .36 + sin(_skip * PI) * .197
	_weapon(d, t, play)
	_root(d)
	for i: int in 2:
		var s: float = i * 2 - 1
		_leg(i, s)
		_arm(i, s, d)
	cannon.aim(fist(), target + Vector3.UP * 1.214, t if play and d.card == CARD.ROLL else 99.)
	paint.set_shader_parameter(&"powered", .56 * _reach + .29 * _guard + .48 * _up)
	paint.set_shader_parameter(&"flash", _hurt * .69)


func _weapon(d: RewireClock09, t: float, play: float) -> void:
	_aim = (
		play
		* float(d.card == CARD.ROLL)
		* smoothstep(-44., -24., t)
		* (1. - smoothstep(-4., 20., t))
	)
	_recoil = _aim * sin(PI * clampf((t + 20.) / 12., 0., 1.))
	_overhand = (
		play
		* float(d.card == CARD.BREAKER)
		* smoothstep(-35., -15., t)
		* (1. - smoothstep(-14., 3., t))
	)
	_hop += .61 * _overhand


func _root(d: RewireClock09) -> void:
	var ray: Vector3 = (target - anchor).normalized()
	var side: float = 1. if ray.x < 0. else -1.
	var strike := Vector3(side * maxf(absf(ray.x), .75), 0., -ray.z * .69).normalized()
	var approach: Vector3 = target + strike * 1.401
	position = (
		anchor.lerp(approach, _closing)
		+ ray * (.49 * _skip - .175 * _load - .301 * _hurt - .142 * _recoil)
	)
	position.y = _hop + .56 * _skip + .22 * sin(_up * PI) + .17 * absf(sin(stride * PI))
	var reach: Vector3 = (target - position).normalized()
	var face: float = atan2(reach.x, reach.z)
	var lean: float = clampf(ray.x * 1.19, -1., 1.) * (.6 + .157 * _guard)
	rotation.y = (
		lerp_angle(lean, face, maxf(_aim, _closing + .51 * _reach)) * (1. - _up) + TAU * _skip
	)
	if d.stage == STAGE.PLAY and d.card == CARD.KEY:
		rotation.y = lerp_angle(rotation.y, -1.19, _reach)
	coat.position = Vector3(.048 * _hum, 1.071 + .021 * _hum, .026)
	coat.position += Vector3(
		-.066 * _attack, -.142 * _load - .113 * _guard - .27 * _loss, .114 * _closing
	)
	coat.rotation = Vector3(
		.175 * _load - .44 * _hurt + .513 * _loss, .361 * _load - .438 * _attack, .081 * _hum
	)
	coat.rotation.z += .14 * _guard + .202 * _hurt + .121 * _loss
	coat.rotation.x += -.187 * _recoil - .32 * _overhand
	helmet.position = coat.transform * Vector3(0, .554, .034)
	var pitch: float = .079 + .031 * sin(.086 * d.tick) + .41 * _loss - .214 * _up
	helmet.rotation = Vector3(pitch, .264 + .143 * _hum - .17 * _guard, .046 * _hum - .139 * _hurt)


func _leg(i: int, s: float) -> void:
	var knee := Vector3(.343 * s, .445, .182 * s)
	var hip := Vector3(.179 * s, coat.position.y - .358, coat.position.z * .431)
	var toe: float = .212 * s
	knee.z += .26 * s * sin(stride * TAU)
	knee.y += .16 * maxf(0., s * sin(stride * TAU))
	knee.z += .151 * _load + .152 * s * _attack + .169 * _loss
	knee.y += _hop * (.21 + s * .41) + _skip * (.183 + .061 * s)
	knee.x += .057 * s * _guard + .122 * s * _loss
	boots[i].position = knee
	boots[i].rotation = Vector3((_hop + .62 * _skip) * s, toe, .049 * _loss)
	var dir: Vector3 = knee - hip
	thighs[i].position = hip
	thighs[i].basis = Basis(Quaternion(Vector3.DOWN, dir.normalized()))
	thighs[i].scale = Vector3(1., dir.length() / .31, 1.)


func _arm(i: int, s: float, d: RewireClock09) -> void:
	var shoulder: Vector3 = coat.transform * Vector3(.352 * s, .111, 0)
	var goal := Vector3(.627 * s, -.446 + .039 * _hum, .186)
	goal += Vector3(.114 * s, .209, -.393) * _load
	goal = goal.lerp(Vector3(.325 * s, .181, .638), _guard)
	goal = goal.lerp(Vector3(.514 * s, .735, .492), _up)
	goal = goal.lerp(Vector3(.737 * s, .167, -.184), _hurt)
	goal = goal.lerp(Vector3(.65 * s, -.595, .13), _loss)
	goal = goal.lerp(Vector3(.922 * s, .153, 0), _skip)
	goal.z -= .21 * s * sin(stride * TAU)
	var both: bool = d.card in [CARD.BREAKER, CARD.GUARD, CARD.PRISM, CARD.MAGNET]
	if i == 1 or both:
		goal = goal.lerp(Vector3(.274 * s, .271, 1.057), _closing)
		goal = goal.lerp(Vector3(.406 * s, .385, .779), _reach)
	else:
		goal = goal.lerp(Vector3(.479 * s, .279, .381), maxf(_closing, _reach))
	goal = goal.lerp(Vector3(.34 * s, .677, .597), _overhand)
	goal = goal.lerp(Vector3(.228 * s, .042 + .163 * _recoil, .827 - .185 * _recoil), _aim)
	_solve(i, s, shoulder, coat.position + goal - shoulder)


func _solve(i: int, s: float, shoulder: Vector3, ray: Vector3) -> void:
	var dir: Vector3 = ray.normalized()
	var dist: float = clampf(ray.length(), .27, .808)
	var length: float = (.32 * .32 - .49 * .49 + dist * dist) / (2. * dist)
	var bend: float = sqrt(maxf(0, .32 * .32 - length * length))
	var pole := Vector3(s * .631, -.88, -.43)
	var upper: Vector3 = dir * length + pole.slide(dir).normalized() * bend
	sleeves[i].position = shoulder
	sleeves[i].basis = Basis(Quaternion(Vector3.DOWN, upper.normalized()))
	gloves[i].position = shoulder + upper
	gloves[i].basis = Basis(Quaternion(Vector3.DOWN, (dir * dist - upper).normalized()))


func fist() -> Vector3:
	return gloves[1].to_global(Vector3(0, -.494, .064))
