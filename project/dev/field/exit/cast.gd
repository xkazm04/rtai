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
