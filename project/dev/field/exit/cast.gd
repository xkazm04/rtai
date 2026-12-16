class_name ExitCast04
extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Batch one mesh for each suspended or rotating assembly.
const SHELL := Color("ffe6ae")
const ENAMEL := Color("ffedcf")
const ORANGE := Color("ff6a13")
const SLATE := Color("424863")
const NAVY := Color("223153")
const TYRE := Color("292638")
const TREAD := Color("413e51")
const MINT := Color("51ffcf")
const AZURE := Color("2578bf")
const RED := Color("fa3823")
const WHITE := Color("eee3cf")


static func mount(host: Node3D, model: Mesh, paint: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = model
	part.material_override = paint
	host.add_child(part)
	return part


func cabin() -> ArrayMesh:
	# Belly, sill and roll cage.
	box(Vector3(0, .63, .03), Vector3(1.46, .57, 2.52), DARK, .14)
	box(Vector3(0, .78, -.03), Vector3(1.58, .44, 2.46), SHELL, .13)
	box(Vector3(0, .99, -.21), Vector3(1.12, .43, 1.14), NAVY, .12)
	box(Vector3(0, 1.14, -.43), Vector3(.92, .24, .63), DARK)
	box(Vector3(0, 1.02, -1.03), Vector3(1.18, .36, 1.1), ORANGE, .18)
	box(Vector3(0, .62, -1.62), Vector3(1.88, .18, .13), SLATE)
	box(Vector3(0, .965, 1.05), Vector3(1.79, .23, .49), ENAMEL, .076)
	box(Vector3(0, .801, 1.349), Vector3(1.52, .245, .21), DARK, .03)
	for i: int in range(-2, 3):
		box(
			Vector3(i * .268, .798, 1.46),
			Vector3(.129, .265, .022),
			ORANGE,
			.009,
			Basis(Vector3.BACK, -.57)
		)
	tube(Vector3(-.564, 1.48, .481), Vector3(.564, 1.48, .481), .055, DARK)
	for sign_x: float in [-1., 1.]:
		_fender(sign_x)
		_exhaust(sign_x)
		_rear_lamp(sign_x)
		_suspension(sign_x)
		tube(Vector3(.56 * sign_x, 1.48, .48), Vector3(.56 * sign_x, .919, .61), .065, INK)
		tube(Vector3(.56 * sign_x, 1.45, .49), Vector3(.612 * sign_x, 1.32, -.84), .038, DARK)
		tube(Vector3(.612 * sign_x, 1.32, -.84), Vector3(.611 * sign_x, .87, -.86), .046, FIRE)
		_axle_detail(sign_x)
	_travel_case()
	return finish()


func wheel() -> ArrayMesh:
	drum(Vector3.ZERO, .523, .55, TYRE, AXLE)
	for sign_x: float in [-1., 1.]:
		drum(Vector3(.241 * sign_x, 0, 0), .48, .091, TREAD, AXLE)
		drum(Vector3(.282 * sign_x, 0, 0), .346, .038, DARK, AXLE)
		drum(Vector3(.299 * sign_x, 0, 0), .321, .037, GOLD, AXLE)
		drum(Vector3(.316 * sign_x, 0, 0), .263, .03, SLATE, AXLE)
		drum(Vector3(.328 * sign_x, 0, 0), .156, .045, INK, AXLE)
		drum(Vector3(.35 * sign_x, 0, 0), .084, .044, STEEL, AXLE)
		drum(Vector3(.371 * sign_x, 0, 0), .064, .022, SLATE, AXLE)
		for j: int in 8:
			var spoke := Basis(Vector3.RIGHT, TAU * j / 8.)
			box(spoke * Vector3(.32 * sign_x, .203, 0), Vector3(.042, .114, .037), INK, .01, spoke)
		for j: int in 6:
			var spin := Basis(Vector3.RIGHT, TAU * j / 6.)
			drum(spin * Vector3(.346 * sign_x, 0, .123), .021, .028, IRON, AXLE)
	for i: int in 22:
		var axle := Basis(Vector3.RIGHT, TAU * i / 22.)
		for sx: float in [-1., 1.]:
			var grip: Basis = axle * Basis(Vector3.UP, sx * .131)
			box(axle * Vector3(sx * .134, .522, 0), Vector3(.258, .028, .133), TREAD, .014, grip)
	return finish()


func _fender(a: float) -> void:
	var along := Basis(Vector3.RIGHT, .29)
	box(Vector3(.856 * a, .969, .918), Vector3(.355, .204, .917), SHELL, .053)
	box(Vector3(1.019 * a, .821, .809), Vector3(.084, .316, .933), INK, .027)
	box(Vector3(.856 * a, .978, 1.27), Vector3(.36, .134, .303), ENAMEL, .023, along)
	box(Vector3(.878 * a, 1.09, .812), Vector3(.185, .085, .199), SLATE)
	drum(Vector3(.878 * a, 1.14, .812), .046, .029, STEEL)
	for dir: float in [-1., 1.]:
		drum(Vector3((.854 + .112 * dir) * a, 1.061, 1.214), .022, .028, SLATE)
		drum(Vector3((.854 + .112 * dir) * a, 1.063, .521), .019, .028, INK)
		box(Vector3(1.043 * a, .953, .834 + dir * .127), Vector3(.023, .055, .137), SLATE, .014)
	for j: int in 3:
		drum(Vector3(.965 * a, 1.07, .59 + j * .202), .021, .028, IRON)
	box(Vector3(.834 * a, .869, -.96), Vector3(.21, .341, .648), GOLD, .036)
	box(Vector3(.849 * a, .911, -.96), Vector3(.242, .208, .593), ENAMEL, .036)


func _exhaust(a: float) -> void:
	box(Vector3(.196 * a, .377, 1.238), Vector3(.405, .357, .516), SLATE, .048)
	drum(Vector3(.194 * a, .369, 1.486), .159, .088, INK, FACE)
	drum(Vector3(.194 * a, .369, 1.532), .123, .062, IRON, FACE)
	drum(Vector3(.194 * a, .369, 1.564), .098, .042, DARK, FACE)
	drum(Vector3(.194 * a, .369, 1.591), .073, .028, MINT, FACE)
	drum(Vector3(.335 * a, .5, 1.507), .021, .027, STEEL, FACE)


func _rear_lamp(a: float) -> void:
	box(Vector3(.697 * a, .819, 1.355), Vector3(.461, .334, .193), SHELL, .056)
	box(Vector3(.698 * a, .827, 1.453), Vector3(.342, .226, .069), RUST, .034)
	box(Vector3(.698 * a, .831, 1.49), Vector3(.268, .174, .059), GOLD, .047)
	box(Vector3(.698 * a, .833, 1.522), Vector3(.213, .112, .037), GLOW, .032)
	tube(Vector3(.711 * a, .661, 1.282), Vector3(.711 * a, .535, 1.322), .06, INK)
	drum(Vector3(.711 * a, .522, 1.323), .085, .087, ORANGE, FACE)
	drum(Vector3(.711 * a, .522, 1.355), .05, .043, DARK, FACE)


func _travel_case() -> void:
	box(Vector3(0, 1.242, .936), Vector3(1.144, .352, .58), SLATE, .055)
	box(Vector3(0, 1.256, .936), Vector3(1.162, .071, .602), DARK, .024)
	box(Vector3(0, 1.347, .942), Vector3(1.14, .112, .567), Color("6d7085"), .025)
	box(Vector3(0, 1.419, .925), Vector3(.332, .018, .188), WHITE, .01)
	for a: float in [-1., 1.]:
		box(Vector3(.344 * a, 1.239, .932), Vector3(.118, .387, .639), ORANGE, .023)
		box(Vector3(.344 * a, 1.206, 1.261), Vector3(.164, .133, .067), GOLD, .013)
		box(Vector3(.344 * a, 1.207, 1.298), Vector3(.099, .072, .022), CLAY, .01)
		for z: float in [.697, 1.186]:
			box(Vector3(.54 * a, 1.237, z), Vector3(.111, .337, .139), INK, .016)
			drum(Vector3(.54 * a, 1.229, z + .071), .02, .024, IRON, FACE)


func _suspension(a: float) -> void:
	for z: float in [-1.02, 1.02]:
		tube(Vector3(.56 * a, .53, z), Vector3(1.187 * a, .55, z), .106, INK)
		tube(Vector3(.85 * a, .417, z), Vector3(1.147 * a, .427, z), .06, SLATE)
		drum(Vector3(.974 * a, .555, z), .161, .17, SLATE, AXLE)
		for j: int in 4:
			drum(Vector3(a * (.886 + j * .049), .554, z), .147, .019, INK, AXLE)


func _axle_detail(side: float) -> void:
	var p := Vector3(side * .964, .611, 1.203)
	var tilt := Basis(Vector3.BACK, -side * .367)
	for i: int in 6:
		var col: Color = IRON if i % 2 else DARK
		drum(p + tilt * Vector3.UP * (i * .053 - .13), .086, .052, col, tilt)
	for y: float in [.796, .96]:
		var f := Vector3(.84 * side, y, 1.456)
		drum(f, .025, .038, SLATE, FACE)
	drum(Vector3(.712 * side, .437, 1.325), .067, .073, GOLD, FACE)
	drum(Vector3(.712 * side, .437, 1.356), .042, .05, INK, FACE)
	for j: int in 2:
		var bolt := Vector3(side * (.508 + .27 * j), 1.099, 1.243)
		drum(bolt, .019, .017, SLATE)
