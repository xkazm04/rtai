extends SumpKit01
## Low mooring rails keep the horizon visible over the conversations.


func rail(a: Vector3, b: Vector3, n: int) -> void:
	var last := a
	for i: int in range(n + 1):
		var p := a.lerp(b, float(i) / n)
		if a.z > 9.5 and b.z > 9.5 and i in [4, 5]:
			p.x -= .296
		drum(p + Vector3.UP * .18, .144, .577, BOTTLE)
		drum(p + Vector3.UP * .44, .093, .439, PLATE)
		drum(p + Vector3.UP * .561, .138, .071, INLAY)
		drum(p + Vector3.UP * .111, .162, .064, INLAY)
		if i % 2 == 0:
			lantern(p + Vector3.UP * .811, .148)
		else:
			oval(p + Vector3.UP * .693, Vector3.ONE * .127, BRASS, Basis.IDENTITY, 8)
		if i and p.z >= 5.204 and last.z >= 5.204:
			_braid(last, p)
		elif i:
			var mid := p.lerp(last, .5)
			arc(
				last + Vector3.UP * .531,
				mid + Vector3.UP * .017,
				p + Vector3.UP * .531,
				.035,
				INLAY
			)
		last = p


func _braid(a: Vector3, b: Vector3) -> void:
	var side := a.direction_to(b).cross(Vector3.UP)
	for index: int in 3:
		var path := PackedVector3Array()
		for i: int in 49:
			var t := i / 48.
			var swing := TAU * (4.88 * t + index / 3.)
			var cord := (side * sin(swing) + Vector3.UP * cos(swing)) * .019
			var p := a.lerp(b, t) + Vector3.UP * (.509 - 1.144 * t * (1. - t)) + cord
			@warning_ignore("return_value_discarded")
			path.append(p)
		_strand(path, side, Color("be9560") if index != 2 else Color("8c6538"))
	for k: int in 3:
		hoop(a + Vector3.UP * (.311 + .044 * k), .117, .02, Color("b68349"), Basis.IDENTITY)


func _strand(path: PackedVector3Array, side: Vector3, tone: Color) -> void:
	var last := Basis.IDENTITY
	_surface.set_color(tone.srgb_to_linear())
	for i: int in path.size():
		var along := path[maxi(i - 1, 0)].direction_to(path[mini(i + 1, path.size() - 1)])
		var z := side.cross(along).normalized()
		var b := Basis(along.cross(z), along, z)
		if i > 0:
			for j: int in 6:
				var a0 := Vector3.BACK.rotated(Vector3.UP, j * TAU / 6.)
				var a1 := Vector3.BACK.rotated(Vector3.UP, (j + 1) * TAU / 6.)
				var n: Array[Vector3] = [last * a0, last * a1, b * a1, b * a0]
				quad(
					path[i - 1] + n[0] * .021,
					path[i - 1] + n[1] * .021,
					path[i] + n[2] * .021,
					path[i] + n[3] * .021,
					n
				)
		last = b


func outer() -> Mesh:
	rail(Vector3(-5.84, 0, 9.68), Vector3(-5.84, 0, 5.301), 4)
	rail(Vector3(-5.84, 0, 9.68), Vector3(5.2, 0, 9.68), 7)
	rail(Vector3(5.2, 0, 9.68), Vector3(5.2, 0, 5.338), 3)
	rail(Vector3(-4.613, 0, 5.153), Vector3(-4.613, 0, -3.263), 5)
	rail(Vector3(-1.651, 0, 5.153), Vector3(-1.651, 0, -3.263), 5)
	rail(Vector3(-1.369, 0, 5.391), Vector3(5.193, 0, 5.391), 4)
	rail(Vector3(-21.638, 0, -5.231), Vector3(-15.114, 0, -5.231), 4)
	rail(Vector3(-11.86, 0, -5.231), Vector3(-6.145, 0, -5.231), 3)
	rail(Vector3(-21.638, 0, -5.231), Vector3(-21.638, 0, -17.11), 7)
	rail(Vector3(-21.638, 0, -17.31), Vector3(-6.03, 0, -17.31), 10)
	rail(Vector3(-5.84, 0, -19.684), Vector3(6.553, 0, -19.684), 8)
	rail(Vector3(6.553, 0, -19.684), Vector3(6.553, 0, -8.001), 6)
	rail(Vector3(1.047, 0, -3.536), Vector3(6.436, 0, -3.536), 3)
	rail(Vector3(7.005, 0, -7.652), Vector3(10.24, 0, -7.652), 2)
	rail(Vector3(7.005, 0, -4.577), Vector3(10.24, 0, -4.577), 2)
	return finish()
