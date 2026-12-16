class_name MailSpoilers
extends Node3D
## Slotted outboard dive brakes. Losing hull tears away a fairing and
## exposes its drive. Restoring a point seats one fresh panel.

const MOUNT := Vector3(2.874, .119, -.24)
var _base: Array[MeshInstance3D] = []
var _covers: Array[MeshInstance3D] = []
var _spark: Array[MeshInstance3D] = []
var _rod: Array[MeshInstance3D] = []
var _loss := 0
var _side := 0
var _event: StringName
var _age := 0
var _damage: Array[int] = [0, 0]
var _paint := MailMetal.enamel(true)


func _ready() -> void:
	var box := _box()
	var shutter := _panel()
	var rod := _shaft()
	_paint.set_shader_parameter(&"grit", 24.)
	for s: float in [-1., 1.]:
		var origin := MOUNT * Vector3(s, 1., 1.)
		_base.append(MailMetal.mount(self, box, _paint, origin))
		_covers.append(MailMetal.mount(self, shutter, _paint, origin))
		_rod.append(MailMetal.mount(self, rod, _paint, origin))
	var fragment := MailRider.new().spring()
	for i: int in 9:
		_spark.append(MailMetal.mount(self, fragment, _paint))


func advance(f: MailFlight, ride: MailRide, calm: bool) -> void:
	_age += 1
	var lost := f.MAX_HULL - f.hull
	if _loss != lost:
		var side := 1 if f.bank.x > .0 else 0
		_side = side if _damage[side] == 0 else 1 - side
		_event = &"hit" if _loss < lost else &"repair"
		if _event == &"hit":
			if _damage[_side] > 0:
				_event = &"dent"
			_damage[_side] += 1
		else:
			if _damage[_side] == 0:
				_side = 1 - _side
			_damage[_side] = maxi(0, _damage[_side] - 1)
		_age = 0
		_loss = lost
	for i: int in 2:
		var s := 2. * i - 1.
		var near := i == _side
		var amount := ride.brake * .97 + ride.thrust * .073
		var turn := maxf(.0, ride.force.x * s) * .422
		var p := MOUNT * Vector3(s, 1, 1)
		_actuate(i, p, amount + turn, near and not calm)
	_burst(calm)


func _actuate(i: int, p: Vector3, angle: float, near: bool) -> void:
	var plate := _covers[i]
	var stay := _rod[i]
	var ripped := _damage[i] > 0
	var s := 2. * i - 1.
	plate.position = p
	plate.rotation = Vector3(-angle, .0, .0)
	plate.scale = Vector3.ONE
	if near and ripped and _event == &"hit" and _age < 39:
		var u := _age / 39.
		plate.position += Vector3(s * u * 1.72, u * (4.4 - 5.7 * u), u * 2.7)
		plate.rotation += Vector3(8. * u, -4. * s * u, 5. * s * u)
		plate.scale = Vector3.ONE * maxf(.001, 1. - smoothstep(.48, .97, u))
		plate.visible = true
	else:
		plate.visible = not ripped
		if near and _event == &"repair":
			var ease := 1. - smoothstep(.0, 24., _age)
			plate.position += Vector3(s * .23, .49, .38) * ease
			plate.rotation.x -= ease * .87
	var a := p + Vector3(s * .108, .013, .15)
	var b := p + Basis(Vector3.RIGHT, -angle) * Vector3(s * .108, .084, .359)
	stay.position = a
	var axis := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	stay.basis = axis.scaled_local(Vector3(1., a.distance_to(b) / .227, 1.))


func _burst(calm: bool) -> void:
	var s := _side * 2. - 1.
	var origin := MOUNT * Vector3(s, 1, 1)
	for i: int in _spark.size():
		var part := _spark[i]
		var show := _event in [&"hit", &"dent"] and _age < 40 and not calm
		part.visible = show
		if not show:
			continue
		var u := float(_age) / (28. + sin(i) * 10.)
		var arc := Vector3(
			s * cos(i * 2.746) * .92, 1.68 + sin(i * 3.81) * 1.3, 1.89 + sin(i * 2.46)
		)
		part.position = origin + arc * u + Vector3.DOWN * u * u * 2.1
		part.rotation = Vector3(i * u * .89, 3. * u, u * i)
		part.scale = Vector3.ONE * maxf(.001, 1. - smoothstep(.33, 1., u))


func _box() -> ArrayMesh:
	var m := MailMetal.new()
	m.box(Vector3.BACK * .193, Vector3(.279, .086, .557), m.TIRES, .053)
	m.drum(Vector3.UP * .058, .049, .317, m.TIRES, m.AXLE)
	for i: int in 3:
		m.box(Vector3(0, .044, .127 + i * .104), Vector3(.187, .028, .05), m.PEACH, .007)
	return m.finish()


func _panel() -> ArrayMesh:
	var m := MailMetal.new()
	var at := Vector3(0, .089, .211)
	m.box(at, Vector3(.316, .066, .452), m.IVORY, .041)
	m.box(at + Vector3.UP * .03, Vector3(.292, .032, .365), m.HONEY, .028)
	m.box(Vector3(0, .097, .424), Vector3(.295, .083, .045), m.CARBON, .016)
	m.box(Vector3(0, .108, .445), Vector3(.197, .037, .023), m.LEMON, .015)
	for x: float in [-.112, .112]:
		m.bolt(at + Vector3(x, .049, .133), .017, Basis.IDENTITY)
	return m.finish()


func _shaft() -> ArrayMesh:
	var m := MailMetal.new()
	m.drum(Vector3.UP * .083, .028, .165, m.TIRES)
	m.drum(Vector3.UP * .183, .018, .088, m.TIN)
	return m.finish()
