class_name RelayExpress02
extends RelayPaint02
## Covered sorting bay, coastal truss bridge, a passenger express on the next track
## and the inter-island mail ferry. Each is one reusable vertex-painted surface.


func station() -> ArrayMesh:
	box(Vector3(0, 6.41, 0), Vector3(10.44, .418, 10.02), BLUE, .128)
	for side: float in [-1., 1.]:
		var x := 4.871 * side
		box(Vector3(x, 5.336, 0), Vector3(.376, 2.419, 12.), SLATE)
		box(Vector3(7.46 * side, 3., 0), Vector3(.32, 3.78, 12.), NAVY)
		box(Vector3(x, 1.1, 0), Vector3(.342, 2.13, 12.), BLUE)
		box(Vector3(x, .48, 0), Vector3(.368, .561, 12.), SHELL)
		box(Vector3(x, 1.771, 0), Vector3(.368, .195, 12.), YELLOW)
		box(
			Vector3(side * 3.68, 5.67, 0),
			Vector3(2.28, .361, 12.),
			CHROME,
			.08,
			Basis(Vector3.BACK, -side * .44)
		)
		box(Vector3(side * 1.93, 6.058, 0), Vector3(.381, .191, 12.), RUBBER)
		for j: int in 3:
			var z := j * 4. - 4.
			var p := Vector3(x, 3.185, z)
			_window(p, side, j)
			box(Vector3(side * 1.93, 5.887, z), Vector3(.347, .208, 3.33), SHELL)
			box(Vector3(side * 1.93, 5.761, z), Vector3(.194, .089, 3.12), MINT)
			box(Vector3(side * 2.88, 5.684, z), Vector3(.242, .349, 3.88), SLATE)
			box(Vector3(side * 2.88, 5.554, z), Vector3(.147, .191, 1.884), LAMP)
	for j: int in 7:
		var z := j * 1.714 - 5.144
		box(Vector3(0., 6.083, z), Vector3(3.43, .27, .15), SLATE)
		box(Vector3(0., 5.9, z), Vector3(.77, .15, .13), YELLOW)
	return finish()


func _window(p: Vector3, side: float, j: int) -> void:
	var out := Vector3.RIGHT * side
	var sill := p + Vector3.DOWN * .918
	var lintel := p + Vector3.UP * .924
	box(sill, Vector3(.734, .291, 4.), RUBBER, .047)
	box(lintel, Vector3(.734, .248, 4.), RUBBER, .047)
	box(sill - out * .396, Vector3(.066, .116, 3.69), YELLOW, .022)
	box(lintel - out * .399, Vector3(.096, .091, 3.359), MINT, .031)
	box(sill + out * 1.161, Vector3(2.64, .223, 4.), CHROME)
	box(lintel + out * 1.161, Vector3(2.64, .263, 4.), BLUE)
	var frame := p + Vector3.BACK * 1.811
	box(frame, Vector3(.592, 2.439, .673), RUBBER, .041)
	box(frame - out * .235, Vector3(.26, 2.518, .483), SLATE, .061)
	box(frame - out * .379, Vector3(.069, 1.667, .212), YELLOW, .029)
	var machine := p + out * 1.984 + Vector3.FORWARD * .81
	box(machine, Vector3(.921, 1.78, 1.83), SLATE, .104)
	box(machine - out * .443, Vector3(.168, 1.56, 1.547), RUBBER, .037)
	for i: int in 4:
		var drive := machine + Vector3(0, .537 - i * .355, 0) - out * .529
		box(drive, Vector3(.138, .254, 1.37), ALLOY, .022)
		box(drive - out * .079, Vector3(.058, .126, 1.221), NAVY, .016)
		box(drive - out * .127 + Vector3.BACK * .366, Vector3(.054, .081, .179), MINT)
	_dispatcher(p + out * (.722 if j != 2 else 1.03), side)


func _dispatcher(p: Vector3, side: float) -> void:
	var out := Vector3.RIGHT * side
	var head := p + Vector3.BACK * .544 + Vector3.UP * .179
	drum(head + Vector3.DOWN * .691, .289, .68, ORANGE)
	drum(head + Vector3.DOWN * .391, .176, .326, RUBBER)
	box(head, Vector3(.555, .523, .655), SHELL, .105)
	box(head - out * .272, Vector3(.115, .311, .553), NAVY, .056)
	drum(head + Vector3.UP * .318, .034, .241, RUBBER)
	drum(head + Vector3.UP * .449, .083, .092, YELLOW)
	for k: float in [-1., 1.]:
		var shoulder := head + Vector3(0, -.562, .219 * k)
		var wrist := shoulder - out * .393 + Vector3(.0, .039, .083 * k)
		tube(shoulder, wrist, .082, YELLOW)
		drum(wrist, .091, .168, RUBBER)
		drum(head + Vector3.BACK * .311 * k, .142, .16, SLATE, FACE)
		box(head + Vector3.BACK * .099 * k - out * .323, Vector3(.049, .12, .098), MINT, .009)
	var desk := p - out * .45 + Vector3.DOWN * .561
	box(desk, Vector3(.416, .357, 2.659), BLUE, .062)
	box(desk - out * .233, Vector3(.117, .147, 2.287), ALLOY, .031)
	box(desk + Vector3.FORWARD * .534, Vector3(.438, .681, .858), RUBBER, .06)
	box(desk + Vector3.FORWARD * .534 - out * .213, Vector3(.148, .531, .702), SLATE, .04)


func pier() -> ArrayMesh:
	box(Vector3(0, -2.16, 0), Vector3(5.31, 1.35, 15.98), CHROME, .062)
	box(Vector3(0, -1.74, 0), Vector3(5.48, .24, 16), SHELL)
	for s: float in [-1., 1.]:
		box(Vector3(s * 2.52, -1.12, 0), Vector3(.228, .158, 16), YELLOW)
		for j: int in 6:
			box(Vector3(s * 2.42, -1.41, 7. - j * 2.63), Vector3(.178, .626, .148), SLATE)
	box(Vector3(0, -8., 0), Vector3(4.5, 11.54, 2.4), ALLOY, .21)
	box(Vector3(0, -8.44, 0), Vector3(5.11, 1.26, 3.98), CHROME, .218)
	box(Vector3(0, -6.914, 0), Vector3(4.816, .369, 3.121), SLATE, .094)
	box(Vector3(0, -3.231, 0), Vector3(4.74, .921, 2.98), CHROME, .076)
	box(Vector3(0, -3.698, 0), Vector3(4.719, .194, 2.652), ALLOY, .057)
	box(Vector3(0, -2.617, 0), Vector3(5.382, .441, 15.98), ALLOY)
	for side: float in [-1., 1.]:
		for i: int in 10:
			var a := PI * i * .05
			var b := PI * (i + 1) * .05
			var near := Vector3(0, -8. + 5.22 * sin(a), side * (8. - 6.82 * cos(a)))
			var far := Vector3(0, -8. + 5.22 * sin(b), side * (8. - 6.82 * cos(b)))
			panel((near + far) * .5, Vector3.LEFT * 4.44 * side, far - near, ALLOY)
			_surface.set_color(CHROME.srgb_to_linear())
			var offset := Vector3.RIGHT * 2.22
			if side < 0.:
				offset = -offset
			_arch_wall(near + offset, far + offset)
			_arch_wall(far - offset, near - offset)
	return finish()


func _arch_wall(near: Vector3, far: Vector3) -> void:
	var upper := Vector3(near.x, -2.61, near.z)
	var back := Vector3(far.x, -2.61, far.z)
	_triangle(near, upper, back)
	_triangle(near, back, far)


func truss() -> ArrayMesh:
	box(Vector3(0, 10.69, 0), Vector3(12.58, 1.14, .91), RUST, .157)
	box(Vector3(0, 10.68, 0), Vector3(12.67, .54, .988), ORANGE, .128)
	for side: float in [-1., 1.]:
		var x := side * 5.61
		var p := Vector3(x, 4.914, 0)
		var bar := Basis(Vector3.RIGHT, side * .664)
		box(p, Vector3(.974, 13.21, 1.071), RUST, .167)
		box(p, Vector3(1.091, 13.18, .633), ORANGE, .134)
		box(p, Vector3(.677, 15.46, .651), ORANGE, .096, bar)
		box(Vector3(x, 10.52, 0), Vector3(1.09, .98, 9.), RUST, .12)
		box(Vector3(x, 10.81, 0), Vector3(1.131, .381, 9.), ORANGE, .079)
		for y: float in [1.01, 6.63, 9.78]:
			var plate := Vector3(x, y, 0)
			box(plate, Vector3(1.41, .84, 1.289), RUBBER, .091)
			box(plate, Vector3(1.476, .318, 1.351), ORANGE, .05)
			box(plate, Vector3(1.521, .115, 1.406), LAMP, .029)
		box(
			Vector3(3.35 * side, 9.01, 0),
			Vector3(.721, 5.32, .633),
			ORANGE,
			.096,
			Basis(Vector3.BACK, -side * .79)
		)
	return finish()


func coach() -> ArrayMesh:
	box(Vector3(0, 1.29, 0), Vector3(4.21, 4.34, 19.74), SHELL, .84)
	box(Vector3(0, 3.43, 0), Vector3(3.94, .76, 19.23), YELLOW, .67)
	box(Vector3(0, .27, 0), Vector3(4.264, .516, 19.46), BLUE, .387)
	box(Vector3(0, -.726, 0), Vector3(3.54, .497, 18.818), SLATE, .283)
	for s: float in [-1., 1.]:
		var x := 2.101 * s
		for i: int in 10:
			var p := Vector3(x, 1.882, 8.17 - i * 1.816)
			box(p, Vector3(.178, 1.461, 1.563), NAVY, .084)
			box(p, Vector3(.203, 1.259, 1.354), BLUE, .069)
			box(p + Vector3.UP * .488, Vector3(.226, .161, 1.266), CHROME, .041)
		var end := Vector3(0, 1.31, s * 9.926)
		box(end, Vector3(3.871, 3.48, .173), YELLOW, .113)
		box(end + Vector3.UP * .544, Vector3(3.322, 1.636, .312), SLATE, .14)
		box(end + Vector3.UP * .604, Vector3(3.134, 1.211, .386), NAVY, .11)
		for side: float in [-1., 1.]:
			box(end + Vector3(side * 1.22, -.91, 0), Vector3(.637, .273, .529), LAMP, .123)
	return finish()


func ferry() -> ArrayMesh:
	box(Vector3(0, -7.39, 0), Vector3(17.39, 6.71, 52.51), BLUE, 5.74)
	box(Vector3(0, -4.092, 0), Vector3(17.84, .928, 52.83), SHELL, 5.94)
	box(Vector3(0, -2.962, 0), Vector3(15.043, 2.791, 44.22), SHELL, 4.241)
	box(Vector3(0, -2.369, 0), Vector3(15.311, 1.071, 44.427), RUBBER, 4.382)
	box(Vector3(0, .799, 8.121), Vector3(12.44, 6.761, 17.114), SHELL, 2.061)
	box(Vector3(0, 2.751, 8.121), Vector3(13.661, 1.461, 18.284), BLUE, 2.561)
	box(Vector3(0, 4.021, 8.121), Vector3(14.057, .914, 18.682), YELLOW, 2.841)
	for s: float in [-1., 1.]:
		var p := Vector3(0, 1.889, s * 2.941 - 8.39)
		drum(p, 2.361, 7.833, ORANGE)
		drum(p + Vector3.UP * 2.94, 2.392, 1.85, RUBBER)
		tube(Vector3(0, 4., 8.061 + s * 4.), Vector3(0, 9., 8.061 + s * 4.), .171, ALLOY)
		for j: int in 10:
			box(Vector3(s * 7.58, -2.318, j * 3.91 - 17.62), Vector3(.351, 1.21, .291), SHELL)
	return finish()
