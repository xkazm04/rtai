class_name RelayMagnet02
extends RelayPaint02
## Rivet's courier recall spool. Local +Z points towards the pressure lens.

const GIMBAL := Basis(Vector3.UP, -.625) * Basis(Vector3.RIGHT, -.351) * Basis(Vector3.BACK, .05)
const CAP := Vector3(-.019, .008, .037)
const CENTER := Vector3(.279, -.153, -.48)
const PORT := Vector3(-.033, -.127, -.539)
const STARBOARD := Vector3(.103, -.168, -.545)


static func rest_pose() -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(.19, .422, -.038)), CENTER)


func shell() -> ArrayMesh:
	_barrel()
	_cap()
	_guard()
	_hoist()
	return finish()


func _barrel() -> void:
	drum(Vector3(0, 0, -.153), .064, .300, RUBBER, FACE)
	drum(Vector3(0, 0, -.275), .101, .073, NAVY, FACE)
	drum(Vector3(0, 0, -.275), .106, .049, YELLOW, FACE)
	drum(Vector3(0, 0, -.262), .107, .009, SHELL, FACE)
	drum(Vector3(0, 0, -.325), .067, .048, SLATE, FACE)
	drum(Vector3(0, 0, -.346), .052, .036, TEAL, FACE)
	for z: float in [-.237, -.113]:
		drum(Vector3(0, 0, z), .086, .026, SLATE, FACE)
		drum(Vector3(0, 0, z), .088, .009, CHROME, FACE)
	drum(Vector3(0, 0, -.062), .099, .103, YELLOW, FACE)
	drum(Vector3(0, 0, -.098), .102, .017, CHROME, FACE)
	drum(Vector3(0, 0, -.047), .1005, .009, ORANGE, FACE)
	drum(Vector3(0, 0, -.018), .09, .043, YELLOW, FACE)
	drum(Vector3.ZERO, .073, .02, NAVY, FACE)
	drum(Vector3(0, 0, .009), .069, .016, RUBBER, FACE)
	for i: int in 8:
		var frame := Basis(Vector3.BACK, TAU * (i + .5) / 8.)
		hex_head(Vector3.BACK * .003 + frame.x * .081, .0052, FACE)
		hex_head(Vector3.FORWARD * .234 + frame.y * .093, .0067, FACE)


func _cap() -> void:
	var axis := GIMBAL * FACE
	drum(CAP - GIMBAL.z * .029, .061, .049, SLATE, axis)
	drum(CAP - GIMBAL.z * .016, .067, .025, RUBBER, axis)
	drum(CAP, .071, .016, YELLOW, axis)
	drum(CAP + GIMBAL.z * .007, .068, .011, SLATE, axis)
	hoop(CAP + GIMBAL.z * .013, .061, .004, CHROME, axis)
	for i: int in 6:
		var arm := Basis(Vector3.BACK, TAU * i / 6.)
		hex_head(CAP + GIMBAL * (Vector3.BACK * .013 + arm.x * .067), .0025, axis)
	for i: int in 4:
		var vent := Basis(Vector3.BACK, .08 * i - .158)
		box(vent * Vector3(-.099, 0, -.071), Vector3(.007, .005, .033), NAVY, .001, vent)


func _guard() -> void:
	for s: float in [-1., 1.]:
		var p := Vector3(s * .039, .098, -.055)
		box(p, Vector3(.034, .031, .047), RUBBER, .004)
		box(p + Vector3.UP * .012, Vector3(.023, .026, .023), SLATE, .003)
		hex_head(p + Vector3(.0, .011, .014), .006, FACE)
		tube(p + Vector3.UP * .019, p + Vector3(-s * .018, .026, 0), .009, YELLOW)
	box(Vector3(0, .124, -.055), Vector3(.048, .019, .02), YELLOW, .005)
	var frame := Basis(Vector3.BACK, -.6)
	var point := frame * Vector3(-.103, 0, -.06)
	box(point, Vector3(.017, .068, .069), RUBBER, .005, frame)
	box(point - frame.x * .003, Vector3(.014, .059, .059), SLATE, .004, frame)
	for s: float in [-1., 1.]:
		box(
			point + Vector3.BACK * .011 * s - frame.x * .012,
			Vector3(.009, .032, .009),
			NAVY,
			.002,
			frame
		)
		for y: float in [-1., 1.]:
			hex_head(
				point + frame.y * .024 * y + Vector3.BACK * .024 * s - frame.x * .013,
				.0028,
				frame * AXLE
			)


func _hoist() -> void:
	var local := rest_pose().affine_inverse()
	for anchor: Vector3 in [PORT, STARBOARD]:
		var grip := local * anchor
		var mount := local.basis * FACE
		var rear := grip - local.basis.z * .063
		var front := grip + local.basis.z * .031
		drum(grip - local.basis.z * .018, .024, .091, RUBBER, mount)
		drum(front, .026, .016, YELLOW, mount)
		drum(front + local.basis.z * .009, .019, .006, SLATE, mount)
		drum(front + local.basis.z * .013, .014, .006, TEAL, mount)
		hex_head(front + local.basis.z * .016, .008, mount)
		var fork := 1. if anchor == PORT else -1.
		var arch := rear + local.basis * Vector3(.058, .088 * fork, .0)
		var end := Vector3(-.044, .009 * fork, -.149)
		drum(rear, .035, .034, YELLOW, mount)
		tube(rear, arch, .021, YELLOW)
		tube(arch, end, .023, YELLOW)
		tube(arch.lerp(end, .23), arch.lerp(end, .64), .024, SLATE)
		drum(arch, .026, .043, RUBBER, mount)
		hex_head(arch + local.basis.z * .024, .011, mount)


func inductors() -> ArrayMesh:
	drum(Vector3(0, 0, -.177), .071, .117, TEAL, FACE)
	for j: int in 5:
		var p := Vector3(0, 0, -.22 + j * .022)
		hoop(p, .069, .009, MINT, FACE)
	hoop(Vector3(0, 0, -.343), .059, .007, MINT, FACE)
	var frame := Basis(Vector3.BACK, -.6)
	for s: float in [-1., 1.]:
		var point := frame * Vector3(-.12, 0, -.06 + .011 * s)
		box(point, Vector3(.004, .033, .007), MINT, .002, frame)
	return finish()
