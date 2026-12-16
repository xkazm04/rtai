class_name DeliveryKit
extends RefCounted

var armor: Array[ShaderMaterial] = []
var _parts: Dictionary[StringName, Mesh] = {}


func _init() -> void:
	var scene: Node = preload("res://dev/servo3d/kit.glb").instantiate()
	for obj: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		_parts[obj.name] = obj.mesh
	scene.free()
	for i: int in 3:
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = preload("res://dev/servo3d/ink.gdshader")
		var outline: ShaderMaterial = ShaderMaterial.new()
		outline.shader = preload("res://dev/servo3d/outline.gdshader")
		mat.next_pass = outline
		armor.append(mat)


func part(
	parent: Node3D, id: StringName, material: int, pos: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var obj: MeshInstance3D = MeshInstance3D.new()
	obj.mesh = _parts[id]
	obj.material_override = armor[material]
	parent.add_child(obj)
	obj.add_to_group(id)
	obj.position = pos
	return obj


static func at(v: Vector2, height: float = 0.0) -> Vector3:
	return Vector3(v.x, height, v.y)


static func link(node: Node3D, a: Vector3, b: Vector3) -> void:
	var y: Vector3 = (a - b).normalized()
	var z: Vector3 = Vector3.RIGHT.cross(y).normalized()
	node.transform = Transform3D(Basis(y.cross(z), a - b, z), a)
