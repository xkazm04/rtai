class_name MailPassenger
extends Node3D
## Passenger boards from the right and grips the wing until the stamp
## punch. Evaluate poses from the event age, independent of render rate.

const SEAT := Vector3(1.47, .552, .019)
const RELEASE := 74
var _head: MeshInstance3D
var _eyes: MeshInstance3D
var _broken: MeshInstance3D
var _body: MeshInstance3D
var _arms: Array[MeshInstance3D] = []
var _boots: Array[MeshInstance3D] = []
var _wings: Array[MeshInstance3D] = []
var _loot: Array[MeshInstance3D] = []
var _paint := MailMetal.enamel(true)
var _spin_time := 0


func _ready() -> void:
	_paint.set_shader_parameter(&"grit", 24.)
	_body = MailMetal.mount(self, MailRider.new().shell(), _paint)
	_head = MailMetal.mount(self, MailRider.new().head(), _paint)
	_eyes = MailMetal.mount(_head, MailRider.new().lamps(false), _paint)
	_broken = MailMetal.mount(_head, MailRider.new().lamps(true), _paint)
	var boot := MailRider.new().boot()
	for side: float in [-1., 1.]:
		_arms.append(MailMetal.mount(self, MailRider.new().arm(side), _paint))
		_boots.append(MailMetal.mount(self, boot, _paint))
		var hinge := Vector3(.116 * side, .019, -.176)
		_wings.append(MailMetal.mount(self, MailRider.new().glider(side), _paint, hinge))
	var paper := MailRider.new().ticket()
	var spring := MailRider.new().spring()
	for i: int in 14:
		_loot.append(MailMetal.mount(self, paper if i % 2 else spring, _paint))
	visible = false


func advance(f: MailFlight, ride: MailRide, calm: bool) -> void:
	var ticket := f.parcel
	var age := f.tick - ticket.stamp
	var spill := ticket.event == &"spill"
	if age == 0:
		_spin_time = 0
		if not calm and ticket.event == &"arrive":
			_spin_time = maxi(0, f.roll.DURATION - f.roll.age)
	var fly := maxi(0, age - _spin_time) if ticket.event == &"arrive" else 0
	visible = (
		ticket.aboard or (spill and age < RELEASE) or (ticket.event == &"arrive" and fly < RELEASE)
	)
	if not visible:
		return
	var quiet := .31 if calm else 1.
	var air := smoothstep(.0, 68., fly)
	var drop := age / float(RELEASE) if spill else .0
	var entry := 1. - smoothstep(.0, 18., age) if ticket.aboard else .0
	var step := sin(f.tick * .173) + sin(f.tick * .147) * .43
	var jolt := sin(age * .36) * exp(-age * .082) if ticket.aboard else .0
	var offset := Vector3(
		.32 * entry + air * 1.41, .016 * step + entry * 1.81 + air * 2.9, -entry * .643 - air * 4.1
	)
	position = SEAT + offset * quiet
	rotation = Vector3(.213 * entry, .221 - .134 * ride.force.x, .084 * step - .51 * entry) * quiet
	var life := minf(1. - smoothstep(41., 74., fly), 1. - smoothstep(.66, 1., drop))
	scale = Vector3.ONE * maxf(.001, life * (1. - entry * .79))
	_paint.set_shader_parameter(&"pulse", .218 * air + .67 * entry)
	_rattle(f, ride, quiet, jolt, fly)
	_scatter(drop, fly, quiet)


func _rattle(f: MailFlight, ride: MailRide, quiet: float, jolt: float, fly: int) -> void:
	var hold := f.roll.strength()
	var t := f.tick / 60.
	var look := sin(t * 3.) * .126 + ride.peek * -.673
	var brace := Vector3(.0, -.106 * hold - .076 * jolt, .055 * hold) * quiet
	_body.position = brace
	_body.rotation = Vector3(.176 * jolt, .0, .186 * ride.force.x) * quiet
	_head.position = Vector3(0, .419, .01) + brace
	_head.rotation = (
		Vector3(.106 - .214 * ride.force.y + .19 * jolt, look, .226 * ride.force.x) * quiet
	)
	var blink := absf(sin(t * 1.72 + .438))
	_eyes.scale.y = lerpf(.17, 1., smoothstep(.0, .11, blink))
	for i: int in 2:
		var s := 2. * i - 1.
		_arms[i].position = Vector3(.234 * s, .093, .0) + brace
		var jump := 1. - smoothstep(17., 62., f.tick - f.parcel.taken_at)
		var wave := maxf(jump, smoothstep(.0, 16., fly))
		var hand := .14 + wave * (1.71 + sin(t * 13. + i) * .47) + hold * 1.583
		_arms[i].rotation = Vector3(.24, .0, hand * s * quiet)
		_boots[i].position = Vector3(.136 * s, -.141, 0) + brace * .497
		_boots[i].rotation = Vector3(-.278 * hold, .162 * s, .0)
		_wings[i].visible = fly > 0
		if fly > 0:
			var open := smoothstep(.0, 13., fly)
			var pitch := .15 + sin(fly * .278) * quiet * .127
			_wings[i].rotation.z = s * (pitch + .71 * (1. - open))
			_wings[i].scale.x = maxf(.001, open)


func _scatter(drop: float, fly: int, quiet: float) -> void:
	_broken.visible = drop > .0
	_eyes.visible = not _broken.visible
	if drop > 0.:
		var t := drop * quiet
		_head.position += Vector3(t * 1.57, t * (6.55 - 7. * drop), t * 2.9)
		_head.rotation += Vector3(-.618, .568, -1.867) * t
		_body.position += Vector3(.57 * t, t * (1.7 - 7. * drop), t * 3.)
		_body.rotation += Vector3(.56, -2., 4.) * t
		for i: int in 2:
			var s := i * 2. - 1.
			_arms[i].position += Vector3(s * 2.2, 3.8 - 8. * drop + s, 2.1) * t
			_arms[i].rotation.x += t * 16. * s
			_boots[i].position += Vector3(s * 1.59, 1.58 - 7. * drop + s, 3.2) * t
			_boots[i].rotation.z += t * 9. * s
	for i: int in _loot.size():
		var part := _loot[i]
		var success := fly > 0 and i % 2 == 1
		part.visible = success or drop > 0.
		if not part.visible:
			continue
		var t: float = (float(fly) / RELEASE if success else drop) * quiet
		var u := i * .377
		var wind := Vector3(
			sin(u * 8.6) * 2.22, cos(u * 3.4) * 2.6 + 3.1 - 9. * t, 2.5 + cos(u * 4.)
		)
		part.position = wind * t
		part.rotation = Vector3(i * 1.57, u * .73, u * 6.) * t
		part.scale = Vector3.ONE * maxf(.001, 1. - smoothstep(.45, .84, t))
