class_name RivetShell3D
extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Rivet's p55 bust and dialogue portrait, built around the original +Z head pivot.
## The two eyes stay separate at gameplay scale. No texture atlas, one shaded surface.
const Press = preload("res://dev/boss3d/examples/kiln_mesh.gd")
const ENAMEL := Color("f6e2bf")
const SHADE := Color("be9c7d")
const CERAMIC := Color("fff0d3")
const SOOT := Color("130f1d")
const TRIM := Color("514957")
const RIM := Color("938180")
const SAFETY := Color("ff4516")
const EYES := Color("ffffcd")
const SIDES := 24


func helmet() -> ArrayMesh:
	# Several stamped sections taper into the chin and leave a lip around the crown.
	_shell()
	_lens()
	_hardware()
	_harness()
	return finish()


func _shell() -> void:
	var shape: Array[Vector3] = [
		Vector3(.149, -.208, .163),
		Vector3(.188, -.184, .185),
		Vector3(.229, -.042, .216),
		Vector3(.241, .135, .215),
		Vector3(.233, .192, .202),
		Vector3(.209, .241, .182),
		Vector3(.151, .283, .139),
		Vector3(.079, .303, .079)
	]
	for row: int in range(1, shape.size()):
		_ring(shape[row - 1], shape[row], row)
	drum(Vector3(0, .304, 0), .086, .022, TRIM)
	box(Vector3(0, .318, -.02), Vector3(.136, .047, .157), SOOT, .019)
	box(Vector3(0, .341, -.022), Vector3(.129, .039, .153), ENAMEL, .016)
	for s: float in [-1., 1.]:
		drum(Vector3(.043 * s, .364, -.055), .01, .008, SHADE)
	drum(Vector3(0, -.19, 0), .159, .052, SOOT)
	# Riveted seam follows the plating even on the side the player sees most.
	for s: float in [-1., 1.]:
		for i: int in range(1, shape.size()):
			var p := Vector3(0, shape[i - 1].y, s * shape[i - 1].z)
			var q := Vector3(0, shape[i].y, s * shape[i].z)
			tube(p, q, .005, TRIM)
		for y: float in [-.09, .168, .225]:
			drum(Vector3(0, y, s * (.21 if y < .2 else .194)), .013, .013, INK, FACE)


func _ring(low: Vector3, high: Vector3, row: int) -> void:
	for i: int in SIDES:
		var tint := ENAMEL
		if row == 1 or (i in [5, 6, 17, 18] and row < 6):
			tint = SHADE
		elif row > 5:
			tint = CERAMIC
		_surface.set_color(tint.srgb_to_linear())
		var a := _point(low, i)
		var b := _point(low, i + 1)
		var c := _point(high, i + 1)
		var d := _point(high, i)
		_triangle(a, b, c)
		_triangle(a, c, d)


func _point(radius: Vector3, i: int) -> Vector3:
	var t: float = i * TAU / SIDES
	return Vector3(radius.x * sin(t), radius.y, radius.z * cos(t))


func _lens() -> void:
	var p := Vector3(0, .06, .171)
	box(p, Vector3(.456, .17, .135), TRIM, .045)
	box(p + Vector3.BACK * .042, Vector3(.434, .152, .097), SHADE, .024)
	box(p + Vector3.BACK * .067, Vector3(.412, .138, .081), SOOT, .025)
	for s: float in [-1., 1.]:
		var aim := Basis(Vector3.BACK, .096 * s)
		box(Vector3(.087 * s, .059, .28), Vector3(.129, .034, .012), EYES, .005, aim)
		box(Vector3(.14 * s, .151, .18), Vector3(.108, .014, .048), CERAMIC, .005)
		drum(Vector3(.189 * s, .115, .267), .009, .011, RIM, FACE)
		drum(Vector3(.164 * s, -.121, .122), .014, .016, TRIM, FACE)
	# A paint chip on the visor lip, large enough to hold together in a close shot.
	box(Vector3(.151, -.016, .26), Vector3(.04, .009, .008), RUST, .002)


func _hardware() -> void:
	for s: float in [-1., 1.]:
		for spec: Vector3 in [
			Vector3(.222, .14, .059),
			Vector3(.251, .118, .044),
			Vector3(.273, .092, .03),
			Vector3(.292, .064, .027)
		]:
			var tone := SOOT if spec.x < .25 else (RIM if spec.x < .26 else TRIM)
			drum(Vector3(spec.x * s, .038, -.027), spec.y, spec.z, tone, AXLE)
		drum(Vector3(.304 * s, .038, -.027), .043, .014, INK, AXLE)
		drum(Vector3(.318 * s, .038, -.027), .019, .018, STEEL, AXLE)
		for i: int in 4:
			var turn := Basis(Vector3.RIGHT, i * PI * .5 + .55)
			var stud := turn * Vector3(0, .101, 0)
			drum(stud + Vector3(.273 * s, .038, -.027), .01, .012, STEEL, AXLE)


func _harness() -> void:
	# Hoses curve from the ear sockets to the service block, never a suitcase handle.
	for s: float in [-1., 1.]:
		var a := Vector3(.259 * s, .043, -.121)
		var b := Vector3(.329 * s, .316, -.316)
		var c := Vector3(.074 * s, .414, -.22)
		var d := Vector3(.065 * s, .316, -.039)
		var p := a
		for i: int in 9:
			var q := a.bezier_interpolate(b, c, d, (i + 1.) / 9.)
			var dir := p.direction_to(q)
			tube(p - dir * .0035, q + dir * .0035, .017, SOOT)
			if i in [1, 7]:
				tube(q - dir * .013, q, .021, RIM)
			p = q
	# Back plate breaks up the long centre seam beneath the hoses.
	box(Vector3(0, -.021, -.201), Vector3(.179, .079, .043), TRIM, .011)
	for i: int in 3:
		box(Vector3(0, .001 - i * .022, -.223), Vector3(.112, .01, .009), SOOT, .003)


static func collar(press: Press, center: Vector3, r: float) -> void:
	press.drum(center, r * .98, r * .416, SOOT)
	for i: int in 24:
		var t: float = i * TAU / 24.
		var turn := Basis(Vector3.UP, t)
		var b := turn * Basis(Vector3.BACK, -.442)
		var shade := SAFETY if i % 2 else SOOT
		press.box(center + turn * Vector3.BACK * r, Vector3(.247, .432, .076) * r, shade, .005, b)


static func badge(press: Press, at: Vector3, size: float) -> void:
	for side: int in [-1, 1]:
		press.tube(at + Vector3(.171 * side, .131, -.011) * size, at, .013 * size, SOOT)
	press.box(at, Vector3(.043, .079, .047) * size, TRIM, .006)
	var p := at + Vector3(0, -.093, .008) * size
	press.box(p, Vector3(.173, .157, .046) * size, SOOT, .009)
	press.box(p + Vector3.BACK * .024 * size, Vector3(.15, .128, .018) * size, CERAMIC, .005)
	press.box(p + Vector3.BACK * .036 * size, Vector3(.121, .073, .012) * size, TRIM, .004)
	press.box(p + Vector3(-.036, .016, .047) * size, Vector3(.03, .031, .011) * size, ENAMEL, .005)
	for i: int in 3:
		press.box(
			p + Vector3(.023, .018 - i * .015, .045) * size,
			Vector3(.046, .006, .007) * size,
			RIM,
			.002
		)
