class_name MailBlock
extends RefCounted
## One MultiMesh per family in each culled section. The rigid landmarks and
## their glass, rails and signage retain their own materials per surface.

const SIZE := 520.
var _bins: Dictionary[int, Bucket] = {}


func add(mesh: ArrayMesh, at: Vector3, scale: Vector3 = Vector3.ONE, yaw: float = .0) -> void:
	var district := maxi(0, floori(-at.z / SIZE))
	var id := mesh.get_instance_id() * 32 + district
	if not _bins.has(id):
		var fresh := Bucket.new()
		fresh.mesh = mesh
		fresh.center = Vector3(0., 0., -SIZE * (district + .5))
		_bins[id] = fresh
	var bin := _bins[id]
	var pose := Basis(Vector3.UP, yaw).scaled_local(scale)
	bin.transforms.append(Transform3D(pose, at - bin.center))


func mount(root: Node3D) -> void:
	for bin: Bucket in _bins.values():
		var copy := MultiMesh.new()
		copy.transform_format = MultiMesh.TRANSFORM_3D
		copy.mesh = bin.mesh
		copy.instance_count = bin.transforms.size()
		for i: int in bin.transforms.size():
			copy.set_instance_transform(i, bin.transforms[i])
		var node := MultiMeshInstance3D.new()
		node.position = bin.center
		node.multimesh = copy
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(node)
	_bins.clear()


static func layer(m: MailMetal, material: ShaderMaterial, model: ArrayMesh = null) -> ArrayMesh:
	var source := m.finish()
	if not model:
		source.surface_set_material(0, material)
		return source
	model.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, source.surface_get_arrays(0))
	model.surface_set_material(model.get_surface_count() - 1, material)
	return model


class Bucket:
	var mesh: ArrayMesh
	var center: Vector3
	var transforms: Array[Transform3D] = []
