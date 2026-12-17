class_name RelayMagnet02
extends RelayPaint02
## Split induction fork. The inboard grip and the squeeze lever have their own
## camera-space mounts, so the pose and the machined parts share exactly the same axes.

const GIMBAL := Basis(Vector3.UP, -.894) * Basis(Vector3.RIGHT, -.362)
const CAP := Vector3(-.067, .053, .101)
const SCREEN := .761
const CENTER := Vector3(.364, -.191, -.573)
const PORT := Vector3(-.079, -.142, -.627)
const STARBOARD := Vector3(.129, -.216, -.603)
const HEART := Vector3(.0, .127, -.254)
const INK_BLUE := Color("102749")
const EXHAUST := Color("374c70")
const VERMILION := Color("ff4b22")
const SUN := Color("ffab0c")
const PORCELAIN := Color("fff3dc")


static func rest_pose() -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(.062, .548, -.19)), CENTER)


static func grip(side: float) -> Transform3D:
	var slot := PORT if side < .0 else STARBOARD
	var roll := .498 if side < 0 else -.191
	var axis := Basis.from_euler(Vector3(-.18, -.24 * side, roll))
	axis = axis * Basis.from_scale(Vector3(-side, 1., 1.))
	return Transform3D(axis, slot)


func shell() -> ArrayMesh:
	_frame()
	_saddle()
	_fin()
	_grip(-1.)
	_grip(1.)
	box(CAP - GIMBAL.z * .071, Vector3(.126, .096, .088), INK_BLUE, .012, GIMBAL * FACE)
	return finish()


func _frame() -> void:
	box(Vector3(0, -.013, -.092), Vector3(.174, .132, .376), INK_BLUE, .033)
	box(Vector3(0, -.033, -.126), Vector3(.183, .089, .294), EXHAUST, .025)
	box(Vector3(0, -.025, -.18), Vector3(.191, .116, .094), SUN, .019)
	box(Vector3(0, -.036, -.289), Vector3(.189, .097, .128), RUBBER, .023)
	box(Vector3(0, -.036, -.321), Vector3(.192, .084, .076), SLATE, .018)
	box(Vector3(0, -.022, -.341), Vector3(.128, .072, .089), SUN, .016)
	for x: float in [-1., 1.]:
		var a := Vector3(.089 * x, .0, -.199)
		drum(a, .061, .041, INK_BLUE, AXLE)
		drum(a, .052, .044, CHROME, AXLE)
		drum(a, .043, .049, EXHAUST, AXLE)
		drum(a, .026, .057, VERMILION, AXLE)
		hex_head(a + Vector3.RIGHT * x * .03, .014, AXLE)
		var pin := a + Vector3(0, .034, -.046)
		tube(pin, pin + Vector3(0, .0, -.088), .014, CHROME)
		tube(pin, pin + Vector3(0, .0, -.049), .019, NAVY)
	# Opposing stanchions leave a gap through which the charged bead is visible.
	drum(HEART + Vector3.DOWN * .074, .068, .072, INK_BLUE)
	drum(HEART + Vector3.DOWN * .045, .063, .019, ALLOY)


func _saddle() -> void:
	box(Vector3(0, .001, -.034), Vector3(.191, .149, .213), VERMILION, .032)
	box(Vector3(0, .006, -.035), Vector3(.199, .143, .186), SUN, .025)
	box(Vector3(0, .059, -.023), Vector3(.149, .067, .145), INK_BLUE, .019)
	box(Vector3(0, .073, -.032), Vector3(.141, .049, .156), SUN, .021)
	box(Vector3(0, .084, -.051), Vector3(.073, .037, .113), INK_BLUE, .012)
	box(Vector3(0, .098, -.091), Vector3(.116, .026, .144), INK_BLUE, .009)
	for side: float in [-1., 1.]:
		var p := Vector3(side * .081, .072, -.025)
		box(p, Vector3(.036, .054, .143), VERMILION, .009)
		box(p + Vector3.UP * .009, Vector3(.032, .05, .135), PORCELAIN, .009)
		for j: int in 2:
			hex_head(p + Vector3(0, .034, .044 - j * .084), .006)
		var lamp := Vector3(side * .066, .057, -.134)
		box(lamp, Vector3(.036, .074, .042), INK_BLUE, .008)
		box(lamp + Vector3.UP * .035, Vector3(.028, .017, .031), CHROME, .004)
		box(lamp + Vector3.UP * .041, Vector3(.022, .015, .022), MINT, .004)


func _fin() -> void:
	var p := Vector3(-.101, .004, -.055)
	box(p, Vector3(.011, .096, .137), INK_BLUE, .011)
	box(p + Vector3.LEFT * .009, Vector3(.023, .081, .114), SUN, .008)
	for i: int in 3:
		var root := p + Vector3(-.021, -.012, -.038 + .031 * i)
		box(root, Vector3(.006, .041, .016), INK_BLUE, .003, Basis(Vector3.RIGHT, -.39))
	for z: float in [-1., 1.]:
		hex_head(p + Vector3(-.021, .028, z * .039), .006, AXLE)
	box(p + Vector3(-.022, .023, 0), Vector3(.006, .011, .051), PORCELAIN, .003)


func display() -> ArrayMesh:
	var axis := GIMBAL * FACE
	box(CAP - GIMBAL.z * .046, Vector3(.154, .101, .117), INK_BLUE, .023, axis)
	box(CAP - GIMBAL.z * .019, Vector3(.162, .057, .118), SUN, .021, axis)
	box(CAP - GIMBAL.z * .006, Vector3(.166, .013, .123), VERMILION, .02, axis)
	box(CAP, Vector3(.173, .025, .129), EXHAUST, .023, axis)
	box(CAP + GIMBAL.z * .009, Vector3(.161, .016, .115), INK_BLUE, .019, axis)
	for x: float in [-1., 1.]:
		for y: float in [-1., 1.]:
			var p := CAP + GIMBAL * Vector3(x * .067, y * .045, .017)
			hex_head(p, .005, axis)
		var ear := CAP + GIMBAL * Vector3(x * .085, -.002, .0)
		box(ear, Vector3(.017, .044, .061), SUN, .004, axis)
	return finish()


func shutter() -> ArrayMesh:
	var edge := Vector3(0, .026, .0)
	box(edge, Vector3(.143, .064, .021), INK_BLUE, .009)
	box(edge + Vector3.UP * .021, Vector3(.137, .031, .023), VERMILION, .006)
	box(edge + Vector3.UP * .028, Vector3(.128, .017, .024), SUN, .005)
	box(edge + Vector3.BACK * .011, Vector3(.116, .011, .005), MINT, .002)
	for x: float in [-1., 1.]:
		var pin := Vector3(x * .069, 0, 0)
		drum(pin, .013, .024, EXHAUST, AXLE)
		hex_head(pin + Vector3.RIGHT * x * .012, .008, AXLE)
	return finish()


func _grip(side: float) -> void:
	var anchor := rest_pose().affine_inverse() * grip(side)
	var axis := anchor.basis
	if axis.determinant() < .0:
		axis.x = -axis.x
	var top := anchor * (Vector3.UP * .092)
	var end := Vector3(-.066, -.01, -.275 if side < 0 else -.111)
	var mid := top.lerp(end, .39) + Vector3.UP * .012
	if side > 0.:
		drum(anchor.origin, .034, .185, INK_BLUE, axis)
	for sign_y: float in [-1., 1.]:
		if side < 0. and sign_y < 0.:
			continue
		var p := anchor * (Vector3.UP * .086 * sign_y)
		drum(p, .041, .018, SLATE, axis)
		drum(p + axis.y * .006 * sign_y, .039, .014, SUN, axis)
	drum(top, .039, .029, INK_BLUE, axis * FACE)
	hex_head(top + axis.z * .019, .015, axis * FACE)
	tube(top, mid, .029, SUN)
	tube(mid, end, .033, EXHAUST)
	tube(mid.lerp(end, .33), end, .034, VERMILION)


func tine() -> ArrayMesh:
	# Rotation pivot is the bronze pin on each rail. Positive X is outboard.
	box(Vector3(0, .039, -.114), Vector3(.054, .075, .26), INK_BLUE, .018)
	box(Vector3(.009, .051, -.162), Vector3(.062, .066, .181), SUN, .017)
	box(Vector3(.011, .072, -.109), Vector3(.056, .038, .129), VERMILION, .012)
	box(Vector3(.01, .071, -.167), Vector3(.062, .042, .026), PORCELAIN, .006)
	box(Vector3(.01, .073, -.222), Vector3(.063, .061, .079), INK_BLUE, .016)
	var angle := Basis(Vector3.RIGHT, .592)
	box(Vector3(.009, .085, -.245), Vector3(.057, .061, .082), SUN, .015, angle)
	box(Vector3(.009, .099, -.273), Vector3(.045, .054, .041), EXHAUST, .009, angle)
	box(Vector3(.009, .113, -.276), Vector3(.034, .031, .048), MINT, .008, angle)
	for i: int in 3:
		var p := Vector3(.041, .045, -.111 - .022 * i)
		box(p, Vector3(.007, .036, .012), INK_BLUE, .004, Basis(Vector3.RIGHT, -.38))
	hex_head(Vector3(.041, .089, -.24), .012, AXLE)
	return finish()


func inductors() -> ArrayMesh:
	hoop(HEART + Vector3.DOWN * .037, .061, .009, MINT)
	hoop(HEART + Vector3.UP * .011, .074, .004, MINT)
	for x: float in [-1., 1.]:
		box(Vector3(x * .037, .015, -.333), Vector3(.023, .018, .119), MINT, .005)
	return finish()
