class_name MailGrip
extends Node3D
## Two-link arm. The shoulder rides the torso, the fixed-width hand grip
## rides the steering bar. A pole outside the torso resolves each elbow.

const UPPER := .261
const LOWER := .273
var _upper: MeshInstance3D
var _lower: MeshInstance3D
var _claw: MeshInstance3D
var _side: float


func setup(side: float, paint: Material) -> void:
	_side = side
	_upper = MailMetal.mount(self, _cap(), paint)
	_lower = MailMetal.mount(self, _cuff(), paint)
	_claw = MailMetal.mount(self, _fingers(), paint)


func place(ride: MailRide) -> void:
	var a := ride.body * Vector3(.392 * _side, .102, 0)
	var b := ride.wrist(_side)
	var reach := a.distance_to(b)
	var line := a.direction_to(b)
	var pole := Vector3(.664 * _side, -.453 + ride.brace * .468, .67)
	if _side > 0.:
		pole = pole.lerp(Vector3(1., -.093, .42), ride.salute)
	var across := line.cross(pole).cross(line).normalized()
	var along := (reach * reach + UPPER * UPPER - LOWER * LOWER) / (2. * maxf(reach, .001))
	var height := sqrt(maxf(.0, UPPER * UPPER - along * along))
	var elbow := a + line * along + across * height
	_joint(_upper, a, elbow, UPPER)
	_joint(_lower, elbow, b, LOWER)
	_claw.position = b
	_claw.rotation = Vector3(-.185 + ride.brake * .49, _side * .128, -.275 * ride.force.x)
	if _side > 0.:
		_claw.rotation = _claw.rotation.lerp(Vector3(1.57, -1.57, -ride.wave_at * .47), ride.salute)


func _joint(obj: MeshInstance3D, a: Vector3, b: Vector3, span: float) -> void:
	obj.position = a
	var axis := Basis(Quaternion(Vector3.UP, a.direction_to(b)))
	obj.basis = axis.scaled_local(Vector3(1., a.distance_to(b) / span, 1.))


func _cap() -> ArrayMesh:
	var m := MailMetal.new()
	m.drum(Vector3.UP * .083, .119, .149, MailRivet.CREAM)
	m.drum(Vector3.UP * .168, .113, .029, m.TIRES)
	m.drum(Vector3.UP * .209, .079, .084, m.SLATE)
	m.drum(Vector3.UP * .077, .131, .034, m.HONEY)
	return m.finish()


func _cuff() -> ArrayMesh:
	var m := MailMetal.new()
	m.ellipse(Vector3.ZERO, Vector3.ONE * .121, m.TIRES, 12)
	m.drum(Vector3.UP * .121, .097, .155, MailRivet.CREAM)
	m.drum(Vector3.UP * .143, .102, .056, m.TIN)
	m.drum(Vector3.UP * .213, .067, .103, m.CARBON)
	return m.finish()


func _fingers() -> ArrayMesh:
	var m := MailMetal.new()
	m.drum(Vector3.ZERO, .073, .197, m.TIRES, m.AXLE)
	for s: float in [-1., 1.]:
		var a := Vector3(0, s * .081, .024)
		var b := Vector3(0, s * .061, -.093)
		m.tube(a, b, .042, MailRivet.CREAM)
		m.tube(b, Vector3(0, s * .042, -.122), .036, m.SLATE)
		m.bolt(a + Vector3.BACK * .034, .024)
	return m.finish()
