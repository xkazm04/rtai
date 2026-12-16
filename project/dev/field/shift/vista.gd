extends Node3D
## A quarter-circle viaduct takes the freight tram from behind the outer pier
## to the passenger terminal. The boat, track and cars all keep real depth.
var _cars: Array[MeshInstance3D] = []
var _ship: MeshInstance3D
var _material: Material


func build(material: Material) -> void:
	const Kit = preload("res://dev/field/shift/harbor.gd")
	_material = material
	var rail: Mesh = Kit.new().track()
	var support: Mesh = Kit.new().pillar()
	for i: int in range(-27, 56):
		var t: Transform3D = _rail(float(i))
		var beam: MeshInstance3D = _put(rail, t.origin)
		beam.basis = t.basis
		if i % 6 == 0:
			_put(support, t.origin).basis = t.basis
	var car: Mesh = Kit.new().tram()
	for i: int in 7:
		_cars.append(_put(car, Vector3.ZERO))
	_ship = _put(Kit.new().ferry(), Vector3(-37., -3.13, -59.))
	_ship.rotation.y = .32
	_ship.scale = Vector3.ONE * .864
	var far: MeshInstance3D = _put(Kit.new().ferry(), Vector3(-7., -3.12, -106.))
	far.rotation.y = -.264
	var hall: MeshInstance3D = _put(Kit.new().terminal(), Vector3(17.46, 0., -23.767))
	hall.rotation.y = -.265
	var crane: Mesh = Kit.new().crane()
	for i: int in 6:
		var arm: MeshInstance3D = _put(crane, Vector3(-15 - i * 16., -2., -81. + 6. * i))
		arm.rotation.y = .742 + i * .133
		arm.scale *= .742
	_patch()


func _patch() -> void:
	var art := ShiftKit01.new()
	art.box(Vector3(-56., -3.13, -68.), Vector3(99., 3.04, 7.137), art.ZINC)
	art.box(Vector3(-58., -1.583, -68.), Vector3(99., .273, 7.52), art.IVORY)
	for i: int in 42:
		var pos := Vector3(-10 - i * 2.157, -1.012, -66.)
		var color: Color = art.BRASS if i % 3 else art.SKY
		art.box(pos, Vector3(2.071, 1.231, 1.851), color)
		if i % 2:
			art.box(pos + Vector3.UP * 1.25, Vector3(2.071, 1.231, 1.851), art.CLAY)
	@warning_ignore("return_value_discarded")
	_put(art.finish(), Vector3.ZERO)


func _put(mesh: Mesh, p: Vector3) -> MeshInstance3D:
	var part: MeshInstance3D = ShiftKit01.mount(self, mesh, _material, p)
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return part


func _rail(s: float) -> Transform3D:
	var a: float = clampf(s / 16., 0., PI * .5)
	var at := Vector3(6. - cos(a) * 16., 0., -41. + sin(a) * 16.)
	at += Vector3(maxf(0., s - 8. * PI), 0., minf(0., s))
	return Transform3D(Basis(Vector3.UP, a), at)


func sync(tick: int) -> void:
	var seconds: float = tick / 60.
	_ship.position.x = -28. + 4.6 * sin(seconds * .091)
	_ship.position.y = -3.13 + .097 * cos(seconds * 1.723)
	for i: int in _cars.size():
		var s: float = fposmod(seconds * 4.35 + 72., 102.) - 42. - i * 4.714
		_cars[i].transform = _rail(s)
