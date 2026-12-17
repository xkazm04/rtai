class_name RelayMagnet02
extends "lathe.gd"
## An axial magnetic launcher. The camera, rear cap, spool and muzzle share
## one tilted optical axis. Both grasp frames travel with the handle.

const CENTER := Vector3(.346, -.249, -.623)
const PORT := Vector3(-.058, -.251, -.681)
const STARBOARD := Vector3(.178, -.331, -.657)
const HEART := Vector3(0, .146, -.449)
const GRIP := .083


static func rest_pose() -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(.104, .329, -.084)), CENTER)


static func grip(side: float) -> Transform3D:
	# X wrist to knuckles, negative Y to thumb and positive Z through the
	# curved dorsal plate. The two palms turn in toward the trigger together.
	var slot := PORT if side < .0 else STARBOARD
	var direction := Vector3(.326, .516, -.812)
	if side > .0:
		direction = Vector3(.373, .345, -.866)
	direction = direction.normalized()
	var dorsal := Vector3(-.554, .73, .469)
	if side > .0:
		dorsal = Vector3(-.521, .755, .439)
	var across := dorsal.cross(direction).normalized()
	var basis := Basis(direction, across, direction.cross(across))
	return Transform3D(Basis.from_scale(Vector3(-side, 1, 1)) * basis, slot)


func shell() -> ArrayMesh:
	_barrel()
	_bail()
	_charge()
	_frame()
	return finish()


func _barrel() -> void:
	# Rear bezel sitting proud of a three-part gold casing. The glass sits
	# on the spindle and the steel rims separate it from the fresh paint.
	_ring(-.087, .108, .141, CHARCOAL)
	_ring(-.145, .114, .021, SILVER)
	_ring(-.128, .116, .017, PEWTER)
	_ring(-.085, .113, .073, HONEY)
	_ring(-.067, .1135, .094, SAFFRON)
	_ring(-.018, .112, .039, SAFFRON)
	_ring(.002, .103, .012, CHARCOAL)
	_ring(.009, .098, .015, SILVER)
	_ring(.013, .094, .014, NAVY)
	# Expanding bell at the front keeps a distinct gold ring visible even
	# with the cap nearest the eye and the muzzle furthest from it.
	_ring(-.338, .151, .034, CHARCOAL)
	_ring(-.357, .157, .018, SILVER)
	_ring(-.397, .163, .067, SAFFRON)
	_ring(-.432, .156, .023, HONEY)
	_ring(-.452, .143, .035, CHARCOAL)
	_ring(-.471, .12, .026, PEWTER)
	_ring(-.483, .091, .019, MINT)
	_ring(-.492, .084, .019, CHARCOAL)
	for i: int in 10:
		var rot := Basis(Vector3.BACK, i * TAU / 10.)
		stud(rot * Vector3(.099, 0, -.002), .004, FACE)
		stud(rot * Vector3(.139, 0, -.314), .006, FACE)


func _ring(z: float, radius: float, h: float, tone: Color) -> void:
	spindle(Vector3(0, 0, z), radius, h, tone, FACE)


func _bail() -> void:
	# A built-in carrying strap curves over the drum, pinned to two saddles.
	var rot := Basis(Vector3.BACK, .12) * Basis(Vector3.UP, .79)
	for sign_z: float in [-1., 1.]:
		var a := rot * Vector3(0, .112, .066 * sign_z) + Vector3.FORWARD * .067
		box(a, Vector3(.046, .016, .038), CHARCOAL, .005, rot)
		drum(a + rot.y * .009, .019, .042, PEWTER, rot * AXLE)
		var pin := a + rot.y * .009 - rot.x * .022
		drum(pin, .0123, .0034, SILVER, rot * AXLE)
		stud(pin - rot.x * .0031, .01, rot * Basis(Vector3.BACK, PI * .5))
	var handle := PackedVector3Array()
	for i: int in 9:
		var theta := i * PI / 8.
		var point := Vector3(.0, .119 + .032 * sin(theta), .066 * cos(theta))
		@warning_ignore("return_value_discarded")
		handle.append(rot * point + Vector3.FORWARD * .067)
	bend(handle, .0105, .47, SAFFRON)


func _charge() -> void:
	var rot := Basis(Vector3.BACK, 1.04)
	var p := rot * Vector3(0, .112, -.075)
	box(p, Vector3(.066, .014, .07), CHARCOAL, .009, rot)
	box(p + rot.y * .007, Vector3(.056, .008, .062), PEWTER, .006, rot)
	box(p + rot.y * .01, Vector3(.047, .007, .053), NAVY, .006, rot)
	for hand: float in [-1., 1.]:
		var q := p + rot * Vector3(.0, .014, .012 * hand)
		box(q, Vector3(.035, .006, .01), MINT, .003, rot)
		stud(p + rot * Vector3(.026 * hand, .011, .024 * hand), .003, rot)


func _frame() -> void:
	var tool := rest_pose().affine_inverse()
	var left := tool * grip(-1.)
	var right := tool * grip(1.)
	var start := left * (Vector3.DOWN * GRIP)
	var end := tool * Vector3(.154, -.284, -.633)
	var path := PackedVector3Array(
		[
			start,
			tool * Vector3(.014, -.191, -.63),
			tool * Vector3(.033, -.181, -.629),
			tool * Vector3(.049, -.176, -.628),
			tool * Vector3(.121, -.168, -.625),
			tool * Vector3(.133, -.172, -.624),
			tool * Vector3(.145, -.18, -.623),
			tool * Vector3(.157, -.198, -.622),
			tool * Vector3(.158, -.238, -.625),
			end,
		]
	)
	bend(path, .022, .36, SAFFRON)
	tube(path[3], path[4], .027, CHARCOAL)
	tube(path[3].lerp(path[4], .05), path[4].lerp(path[3], .05), .028, PEWTER)
	var lock := right * (Vector3.UP * .061)
	var collar := Basis(Quaternion(Vector3.UP, right.basis.y))
	tube(lock, Vector3(0, -.082, -.085), .046, HONEY)
	spindle((right.origin + lock) * .5, .033, .115, CHARCOAL, collar)
	spindle(lock, .039, .017, SAFFRON, collar)
	tube(path[8], end, .026, CHARCOAL)
	drum(start, .032, .027, CHARCOAL, left.basis)
	drum(start + left.basis.y * .012, .032, .016, SAFFRON, left.basis)
	var toe := tool * Vector3(.166, -.392, -.654)
	var axis := Basis(Quaternion(Vector3.UP, toe.direction_to(end)))
	spindle((end + toe) * .5, .033, end.distance_to(toe) + .032, CHARCOAL, axis)
	spindle(toe, .039, .026, SAFFRON, axis)


func shutter() -> ArrayMesh:
	# Rear-facing cooling vanes tilt apart on the first frame of extraction.
	box(Vector3(0, .023, 0), Vector3(.04, .051, .012), CHARCOAL, .003)
	box(Vector3(0, .028, 0), Vector3(.037, .04, .014), SAFFRON, .003)
	box(Vector3(0, .035, .007), Vector3(.026, .005, .003), MINT, .001)
	return finish()


func tine() -> ArrayMesh:
	# One half of the throat. The other is mirrored across the spindle.
	box(Vector3(0, .109, -.229), Vector3(.042, .043, .103), CHARCOAL, .014)
	box(Vector3(0, .122, -.226), Vector3(.036, .032, .082), PEWTER, .011)
	box(Vector3(0, .128, -.215), Vector3(.035, .024, .061), SAFFRON, .007)
	box(Vector3(0, .141, -.258), Vector3(.03, .023, .044), CHARCOAL, .006)
	box(Vector3(0, .149, -.277), Vector3(.024, .018, .027), MINT, .006)
	return finish()


func inductors() -> ArrayMesh:
	_ring(-.238, .098, .208, MINT)
	for i: int in 7:
		var u := i / 6.
		var radius := .103 + .017 * u
		var p := Vector3(0, 0, -.158 - .155 * u)
		var path := PackedVector2Array()
		for j: int in 13:
			var a := j * TAU / 12.
			@warning_ignore("return_value_discarded")
			path.append(Vector2(radius + .009 * sin(a), .014 * -cos(a)))
		lathe(Transform3D(FACE, p), path, MINT)
	return finish()
