class_name RelayArmature02
extends Node3D
## Hinges are parented to the palm. The elbow is the intersection of two
## length constraints, biased toward an outboard pole.

const HAND := .151
const FOREARM := .267
const UPPER := .35

var _side: float
var _palm: MeshInstance3D
var _forearm: MeshInstance3D
var _upper: MeshInstance3D
var _jaws: Array[MeshInstance3D] = []


func build(side: float, surface: Material) -> void:
	_side = side
	_palm = RelayPaint02.mount(self, RelayGauntlet02.new().palm(), surface)
	_forearm = RelayPaint02.mount(self, RelayGauntlet02.new().forearm(), surface)
	_upper = RelayPaint02.mount(self, RelayGauntlet02.new().upper(), surface)
	var tooth := RelayGauntlet02.new().jaw()
	for i: int in 2:
		var obj := RelayPaint02.mount(_palm, tooth, surface)
		obj.position = Vector3(.087, .023 if not i else -.023, 0)
		_jaws.append(obj)
	for piece: MeshInstance3D in [_forearm, _upper, _palm, _jaws[0], _jaws[1]]:
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func pose(
	slot: Transform3D,
	open: float,
	flex: float,
	parcel: Vector3 = Vector3.ZERO,
	dock: Vector2 = Vector2.ZERO
) -> void:
	var angle := (.62 - .336 * open if _side < 0 else 2.38) - _side * flex
	var grip := slot.basis * Basis(Vector3.BACK, angle)
	var wrist := slot.origin - grip.x * (HAND + open * .104) + grip.y * open * .033
	if open > 0.:
		var outer := Vector3(-.267, -.224, -.476)
		var arc := Vector3(-.041, .041, .046) * sin(open * PI)
		wrist = wrist.lerp(outer, open) + arc
	var anchor := Vector3(.301 * _side, -.331, -.143)
	if dock.x > .0:
		var target := parcel - grip.x * HAND
		wrist = wrist.lerp(target, dock.x)
		wrist = anchor + (wrist - anchor).limit_length(UPPER + FOREARM - .002)
	_palm.transform = Transform3D(grip, wrist)
	var gap := .042 + .56 * lerpf(open, dock.y, dock.x)
	_jaws[0].rotation.z = gap
	_jaws[1].basis = Basis(Vector3.BACK, -gap) * Basis.from_scale(Vector3(1., -1., 1.))
	var pole := Vector3(.45 * _side, -1., -.47)
	var joint := elbow(anchor, wrist, pole)
	_align(_forearm, wrist, joint)
	_align(_upper, joint, anchor)


static func elbow(anchor: Vector3, wrist: Vector3, pole: Vector3) -> Vector3:
	var d := anchor.distance_to(wrist)
	var axis := anchor.direction_to(wrist)
	var out := pole.slide(axis).normalized()
	var along := (d * d + UPPER * UPPER - FOREARM * FOREARM) / (2. * maxf(d, .0001))
	var arc := sqrt(maxf(0., UPPER * UPPER - along * along))
	return anchor + axis * along + out * arc


static func _align(part: MeshInstance3D, base: Vector3, end: Vector3) -> void:
	var y := end.direction_to(base)
	var x := y.cross(Vector3.BACK).normalized()
	part.transform = Transform3D(Basis(x, y, x.cross(y)), base)
