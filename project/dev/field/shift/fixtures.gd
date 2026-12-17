extends SumpKit01
## Low mooring rails keep the horizon visible over the conversations.


func rail(a: Vector3, b: Vector3, n: int) -> void:
	var last := a
	for i: int in range(n + 1):
		var p := a.lerp(b, float(i) / n)
		drum(p + Vector3.UP * .18, .144, .577, BOTTLE)
		drum(p + Vector3.UP * .44, .093, .439, PLATE)
		drum(p + Vector3.UP * .561, .138, .071, INLAY)
		drum(p + Vector3.UP * .111, .162, .064, INLAY)
		if i % 2 == 0:
			lantern(p + Vector3.UP * .811, .148)
		else:
			oval(p + Vector3.UP * .693, Vector3.ONE * .127, BRASS, Basis.IDENTITY, 8)
		if i:
			var mid := p.lerp(last, .5)
			arc(
				last + Vector3.UP * .531,
				mid + Vector3.UP * .017,
				p + Vector3.UP * .531,
				.035,
				INLAY
			)
		last = p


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
