class_name RewirePayout09
extends Node3D
## The parts deposited at the house stay on the bench until the bill comes due.
## Every loose item follows an analytic flight at fixed ticks. No persistent physics.
const STAGE = RewireClock09.Stage
var _fingers: Array[MeshInstance3D] = []
var _parts: Array[MeshInstance3D] = []
var _dead: Array[MeshInstance3D] = []
var _spill: MeshInstance3D
var _calm: bool
var _start := Vector3.ZERO
var _head := Vector3.ZERO
var _turned: bool
var _side: float
var _origins: Array[Vector3] = []


func build(house: RewireDealer09, calm: bool) -> void:
	_calm = calm
	for j: int in 4:
		var finger: RewireMetal09 = _knuckle()
		_fingers.append(finger.mount(self, house.paint))
	for j: int in 16:
		var part := RewireMetal09.new()
		if j % 3 == 0:
			part.axle(Vector3.ZERO, Vector3.BACK * .078, .093, part.GOLD, 8)
			part.axle(Vector3.ZERO, Vector3.BACK * .096, .041, part.DARK, 8)
		elif j % 3 == 1:
			part.box(Vector3.ZERO, Vector3(.157, .08, .097), part.RED)
			part.box(Vector3(.0, .0, .049), Vector3(.093, .032, .027), part.CREAM)
		else:
			part.axle(Vector3.ZERO, Vector3.RIGHT * .151, .058, part.STEEL, 6)
			part.axle(Vector3(.06, 0., 0.), Vector3.RIGHT * .076, .081, part.CREAM, 6)
		_parts.append(part.mount(self, house.paint))
	for side: int in [-1, 1]:
		var cross := RewireMetal09.new()
		for sign_side: int in [-1, 1]:
			var tilt := Basis(Vector3.BACK, .777 * sign_side)
			cross.box(Vector3.ZERO, Vector3(.223, .05, .033), cross.LAMP, .008, tilt)
		_dead.append(cross.mount(house.visor, house.paint, Vector3(side * .19, -.029, .421)))
	_spill = _pool().mount(self, house.paint)


func _knuckle() -> RewireMetal09:
	var link := RewireMetal09.new()
	link.box(Vector3.ZERO, Vector3(.146, .283, .143), link.INK, .028)
	link.box(Vector3(0., .177, 0.), Vector3(.158, .183, .157), link.CREAM, .03)
	link.axle(Vector3.ZERO, Vector3.BACK * .167, .067, link.GOLD)
	link.axle(Vector3.ZERO, Vector3.BACK * .187, .039, link.INK, 7)
	link.box(Vector3(.0, -.113, .0), Vector3(.132, .107, .137), link.STEEL)
	for j: int in [-1, 1]:
		var p := Vector3(j * .03, -.137, 0.)
		var q := Vector3(j * .074, -.238, .02)
		link.wire(p, q, .017, link.RED if j == 1 else link.SPARK)
	return link


func _pool() -> RewireMetal09:
	var stain := RewireMetal09.new()
	var ink := Color("381023")
	stain.axle(Vector3.ZERO, Vector3.UP * .016, .72, ink, 28)
	for i: int in 13:
		var p := Vector3(sin(2.4 * i), .0, cos(2.4 * i)) * (.56 + .118 * (i % 5))
		stain.axle(p, Vector3.UP * (.013 + .001 * i), .071 + .025 * (i % 5), ink, 12)
	return stain


func pose(d: RewireClock09, courier: RewireCourier09, house: RewireDealer09) -> void:
	var wreck: bool = d.stage == STAGE.END and d.dealer == 0 and d.hp > 0 and d.vault < 3
	var split: bool = wreck and d.age >= 8
	for cross: MeshInstance3D in _dead:
		cross.visible = split
	for piece: MeshInstance3D in _parts:
		piece.visible = split
	for i: int in _fingers.size():
		var seen: bool = i < d.pledge.bought_at.size()
		_fingers[i].visible = seen
		if seen:
			_sale(_fingers[i], i, d.tick - d.pledge.bought_at[i], courier)
	_spill.visible = split and d.age >= 41
	if not split:
		return
	if not _turned:
		_turned = true
		_head = house.visor.global_position
		_side = 1. if courier.anchor.x <= house.position.x else -1.
		_spill.position = house.position + Vector3(_side * 1.151, .015, 1.064)
		for ticket: MeshInstance3D in house.fan:
			_origins.append(ticket.global_position)
	for eye: MeshInstance3D in house.eyes:
		eye.visible = false
	var t: int = 88 if _calm else d.age - 8
	_bounce(house, t)
	_scatter(house, t)


func _sale(piece: MeshInstance3D, i: int, t: int, courier: RewireCourier09) -> void:
	if t < 10:
		_start = courier.fist()
		piece.visible = false
		return
	var f: float = 1. if _calm else clampf((t - 10.) / 33., 0., 1.)
	var spot := Vector3(6.76 + i * .34, .148, 4.712 + .13 * (i % 2))
	piece.position = _start.lerp(spot, f)
	piece.position.y += 1.813 * 4. * f * (1. - f)
	piece.rotation = Vector3(0., 0., (TAU * 2. + 1.315) * f)
	piece.scale = Vector3.ONE * (1. + sin(f * PI) * .627)


func _bounce(house: RewireDealer09, t: int) -> void:
	var h: float = clampf(t / 34., 0., 1.)
	var hop: float = clampf((t - 34.) / 19., 0., 1.)
	var rest: float = smoothstep(53., 66., t)
	var p: Vector3 = _head.lerp(_spill.position + Vector3(-_side * .383, .398, 0.), h)
	p.x += _side * (.387 * hop + .179 * rest)
	p.y += (4.72 * h) * (1. - h) + 1.286 * hop * (1. - hop)
	house.visor.global_position = p
	house.visor.global_rotation = Vector3(
		.081 + .417 * sin(h * PI), -.187, TAU * h + .19 - .392 * hop
	)
	_spill.scale = Vector3(1.32, 1., .719) * (.02 + smoothstep(32., 67., t))


func _scatter(house: RewireDealer09, t: int) -> void:
	for i: int in _parts.size():
		var f: float = minf(1., float(t) / (33 + (i % 6) * 5))
		var p: Vector3 = (
			house.position
			+ Vector3(_side * (-2.47 + (i * 13 % 16) * .334), .092, .73 + .197 * (i % 6))
		)
		var bit: MeshInstance3D = _parts[i]
		var up: float = f * (1. - f) * (2.062 + .669 * (i % 7))
		bit.position = _head.lerp(p, f) + Vector3.UP * up
		bit.rotation = Vector3(3.21 * f, f, f * (TAU + i))
	for i: int in house.fan.size():
		var card: MeshInstance3D = house.fan[i]
		var u: float = minf(1., float(t) / (46 + i * 5))
		var q: Vector3 = (
			house.position + Vector3(_side * (-2.431 + 1.012 * i), .06, .46 * (i % 3) - .59)
		)
		card.global_position = _origins[i].lerp(q, u)
		card.global_position.y += u * (1. - u) * (4.94 + i * .392)
		card.global_rotation = Vector3(-1.571 * u, i * .354, u * (TAU + .431 * i))
