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
	return preload("res://dev/field/exit/tyre.gd").new().wheel() as ArrayMesh
