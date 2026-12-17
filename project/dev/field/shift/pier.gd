extends Node3D
## A balance weight under each palm keeps its metal fronds moving.
var _palms: Array[MeshInstance3D] = []


func build(paint: Material) -> void:
	const Kit = preload("res://dev/field/shift/fixtures.gd")
	@warning_ignore("return_value_discarded")
	ShiftKit01.mount(self, Kit.new().outer(), paint)
	const Palm = preload("res://dev/field/shift/palms.gd")
	const Pool = preload("res://dev/field/shift/pool.gd")
	var trees: Array[Mesh] = [Palm.new().palm(.164), Palm.new().palm(2.39)]
	for at: Vector2 in [
		Vector2(-5.472, 5.504),
		Vector2(4.861, 5.581),
		Vector2(-4.537, -12.756),
		Vector2(-9.854, -5.58),
		Vector2(-17.134, -16.986),
		Vector2(5.83, -18.46),
		Vector2(-20.924, -11.743)
	]:
		var place := Vector3(at.x, 0., at.y)
		var index := _palms.size()
		var palm := ShiftKit01.mount(self, trees[index % 2], paint, place)
		Pool.cast(self, Vector2(1.59, 1.581), at)
		palm.scale.y = .939 + .138 * sin(at.y)
		palm.rotation.y = at.x * 2.317
		_palms.append(palm)


func sync(tick: int) -> void:
	for i: int in _palms.size():
		_palms[i].rotation.z = .012 * sin(i * 2.26 + tick * .024)
