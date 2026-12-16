class_name SilentArt06
extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Die-pressed alloy parts. Colours stay below the lamp threshold unless lit.
const COAL := Color("131531")
const RUBBER := Color("23243d")
const NAVY := Color("343e62")
const ASH := Color("526083")
const CLIP := Color("7483a3")
const BOLT := Color("a7b3c9")
const HULL := Color("c4c6cf")
const EGG := Color("eee6d4")
const BONE := Color("dad5ca")
const GLASS := Color("22668d")
const SKY := Color("2a6aba")
const DEEP := Color("264788")
const OCEAN := Color("214d8a")
const SAFETY := Color("ffb01c")
const LEMON := Color("ffcf35")
const TANGERINE := Color("fd8119")
const ORANGE := Color("ee5913")
const BRASS := Color("b56b22")
const SHINE := Color("fffb8b")
const AQUA := Color("46ffed")
const LAZER := Color("60f9ff")


static func mount(
	owner_node: Node, shape: Mesh, paint: Material, at: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = shape
	piece.material_override = paint
	owner_node.add_child(piece)
	piece.position = at
	return piece


static func world(p: Vector2, h: float = .0) -> Vector3:
	return Vector3(p.x, h, p.y)


func studs(at: Vector3, span: Vector2, tone: Color, r: float = .037) -> void:
	for u: int in [-1, 1]:
		for v: int in [-1, 1]:
			drum(at + Vector3(span.x * u, span.y * v, 0.), r, .036, tone, FACE)


func stripe(at: Vector3, n: int, spacing: float, h: float, tone: Color = COAL) -> void:
	for i: int in n:
		var offset := Vector3((i - (n - 1) * .5) * spacing, 0., 0.)
		box(at + offset, Vector3(spacing * .455, h, .023), tone, .008, Basis(Vector3.BACK, -.742))
