extends Node3D
## A balance weight under each palm keeps its metal fronds moving.
var _palms: Array[MeshInstance3D] = []


func build(paint: Material) -> void:
	const Kit = preload("res://dev/field/shift/fixtures.gd")
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, Kit.new().outer(), paint)
	var tree: Mesh = Kit.new().palm()
	for at: Vector2 in [
		Vector2(-5.472, 5.504),
		Vector2(4.861, 5.581),
		Vector2(-4.537, -12.756),
		Vector2(-9.021, -5.73),
		Vector2(-16.426, -16.764),
		Vector2(5.83, -18.46),
		Vector2(-20.924, -11.743)
	]:
		var place := Vector3(at.x, 0., at.y)
		var palm := ShiftKit01.mount(self, tree, paint, place)
		palm.rotation.y = at.x * 2.317
		_palms.append(palm)


func sync(tick: int) -> void:
	for i: int in _palms.size():
		_palms[i].rotation.z = .027 * sin(i * 2.26 + tick * .034)
