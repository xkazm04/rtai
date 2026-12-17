extends RefCounted
## Two-bone reach in the server's moving local frame. Both hands follow the
## underside of the tray even as the body bows and the liquid stays level.
const Rack = preload("res://dev/field/shift/uniform.gd")
var _shoulder: Vector3
var _elbow: Vector3
var _palm: Vector3
var _upper: MeshInstance3D
var _lower: MeshInstance3D
var _side: float
var _arm: float
var _forearm: float


func build(server: Node3D, rack: Rack, paint: Material, index: int) -> void:
	_side = index * 2. - 1.
	_shoulder = Vector3(.231 * _side, .445, .053)
	_elbow = Vector3(.302 * _side, .159, .124)
	_palm = Vector3(.294 * _side, .222, .474)
	_arm = _shoulder.distance_to(_elbow)
	_forearm = _elbow.distance_to(_palm)
	_upper = ShiftKit01.mount(server, rack.upper[index], paint)
	_lower = ShiftKit01.mount(server, rack.lower[index], paint)


func place(tray: Transform3D, touch: float, t: float) -> void:
	var hold := tray * Vector3(_side * .278, -.052, -.057)
	if _side > 0.:
		var collar := Vector3(.123, .607 + .012 * sin(t * 4.74), .165)
		hold = hold.lerp(collar, touch) + Vector3(.149, .039, -.167) * sin(PI * touch)
	var direction := _shoulder.direction_to(hold)
	var span := clampf(_shoulder.distance_to(hold), .107, _arm + _forearm - .002)
	var along := (_arm * _arm - _forearm * _forearm + span * span) / (2. * span)
	var offset := sqrt(maxf(.0, _arm * _arm - along * along))
	var pole := Vector3(.729 * _side, -1., .769)
	var elbow := _shoulder + direction * along + pole.slide(direction).normalized() * offset
	var upper := Basis(Quaternion(_shoulder.direction_to(_elbow), _shoulder.direction_to(elbow)))
	var lower := Basis(Quaternion(_elbow.direction_to(_palm), elbow.direction_to(hold)))
	_upper.transform = Transform3D(upper, _shoulder - upper * _shoulder)
	_lower.transform = Transform3D(lower, elbow - lower * _elbow)
