class_name RelayExpress02
extends RelayPaint02
## Covered sorting bay, coastal truss bridge, a passenger express on the next track
## and the inter-island mail ferry. Each is one reusable vertex-painted surface.


func station() -> ArrayMesh:
	box(Vector3(0, 6.41, 0), Vector3(10.44, .418, 10.02), BLUE, .128)
	for side: float in [-1., 1.]:
		var x := 4.871 * side
		box(Vector3(x, 3.98, 0), Vector3(.279, 5.19, 12.), SLATE)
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
			box(p, Vector3(.568, 2.379, 3.876), RUBBER, .061)
			box(p, Vector3(.612, 1.999, 3.256), BLUE, .149)
			box(p, Vector3(.642, 1.735, 3.052), NAVY, .078)
			box(p + Vector3.UP * .716, Vector3(.676, .11, 2.814), MINT, .031)
			box(p + Vector3.DOWN * .721, Vector3(.677, .068, 2.623), YELLOW, .02)
			box(Vector3(side * 1.93, 5.887, z), Vector3(.347, .208, 3.33), SHELL)
			box(Vector3(side * 1.93, 5.761, z), Vector3(.194, .089, 3.12), MINT)
			box(Vector3(side * 2.88, 5.684, z), Vector3(.242, .349, 3.88), SLATE)
			box(Vector3(side * 2.88, 5.554, z), Vector3(.147, .191, 1.884), LAMP)
	for j: int in 7:
		var z := j * 1.714 - 5.144
		box(Vector3(0., 6.083, z), Vector3(3.43, .27, .15), SLATE)
		box(Vector3(0., 5.9, z), Vector3(.77, .15, .13), YELLOW)
	return finish()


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
