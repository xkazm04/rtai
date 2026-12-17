extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Elevated rail, arches and a red double deck tram packed with ticket holders.
const RED := Color("bd1c34")
const GLASS := Color("301e3b")
const LAMP := Color("ffc44f")
const PINK := Color("ff0755")
const BLUE := Color("1bc0c6")


func viaduct() -> Mesh:
	box(Vector3(0, 8.34, 0), Vector3(32., 1.24, 4.21), DARK, .127)
	box(Vector3(0, 7.764, 0), Vector3(32., .136, 4.37), IRON)
	for i: int in range(-9, 10):
		var rot := Basis(Vector3.BACK, .947 if i % 2 else -.947)
		box(Vector3(i * 1.6, 8.293, 2.117), Vector3(.191, 1.94, .274), INK, .048, rot)
		drum(Vector3(i * 1.6, 8.293, 2.294), .097, .122, LAMP, FACE)
	for side: int in [-1, 1]:
		var x: float = side * 9.41
		box(Vector3(x, 3.54, 0), Vector3(1.122, 8.97, 2.762), IRON, .13)
		box(Vector3(x, 3.54, 0), Vector3(.917, 8.97, 3.091), GLASS, .09)
		tube(Vector3(x, 4.27, 0), Vector3(5.71 * side, 7.86, 0), .44, GLASS)
		for y: float in [1.73, 5.74]:
			box(Vector3(x, y, 0), Vector3(1.22, .263, 3.18), GOLD)
			box(Vector3(x, y, 1.626), Vector3(.833, .191, .125), GLOW)
		box(Vector3(0, 8.96, side * 2.08), Vector3(32., .227, .254), PINK)
		box(Vector3(0, 9.21, side * 1.121), Vector3(32., .186, .16), STEEL)
		for i: int in range(-6, 7):
			var bulb := Vector3(i * 1.441, 7.63, side * 1.41)
			box(bulb, Vector3(.724, .172, .181), GLOW)
	return finish()


func car() -> Mesh:
	box(Vector3(0, 2.311, 0), Vector3(12.4, 3.82, 2.89), RED, .167)
	box(Vector3(0, 4.242, 0), Vector3(12.542, .217, 3.041), INK, .141)
	box(Vector3(0, 2.371, 0), Vector3(12.53, .1, 3.003), GOLD)
	box(Vector3(0, .442, 0), Vector3(12.416, .227, 3.074), IRON)
	for j: int in 2:
		var y: float = 1.49 + 1.79 * j
		box(Vector3(0, y, 1.457), Vector3(12.173, 1.36, .196), GLASS, .079)
		for i: int in range(-4, 5):
			var x: float = i * 1.298
			var tone: Color = LAMP if (i + j) % 3 else GOLD
			box(Vector3(x, y, 1.547), Vector3(1.119, 1.074, .136), tone, .066)
			var pos := Vector3(x + .137 * sin(i * 7.), y - .27, 1.644)
			box(pos, Vector3(.456, .522, .16), GLASS)
			drum(pos + Vector3.UP * .352, .176, .215, GLASS, FACE)
			if (i + j) % 3 == 0:
				tube(pos, pos + Vector3(.481, .594, 0), .078, GLASS)
	for side: int in [-1, 1]:
		var x: float = 5.38 * side
		for j: int in 2:
			drum(Vector3(x - j * 1.13 * side, .354, 1.143), .396, .452, DARK, FACE)
			drum(Vector3(x - j * 1.13 * side, .354, 1.388), .24, .138, IRON, FACE)
		box(Vector3(side * 6.166, 1.011, 1.223), Vector3(.194, .326, .168), GLOW)
		tube(Vector3(side * 1.397, 4.29, 0), Vector3(0, 5.76, 0), .083, IRON)
	box(Vector3(0, 5.82, 0), Vector3(1.6, .104, .141), GOLD)
	return finish()


func truss() -> Mesh:
	box(Vector3(0, 0, 0), Vector3(1.413, 1.2, 15.947), DARK)
	box(Vector3(0, -.478, 0), Vector3(1.592, .188, 15.974), IRON)
	box(Vector3(0, .42, 0), Vector3(1.618, .173, 15.974), PINK)
	for j: int in range(-4, 5):
		var pos := Vector3(.802, 0, j * 1.684)
		box(pos, Vector3(.156, 1.87, .213), INK, .017, Basis(Vector3.RIGHT, 1.1 if j % 2 else -1.1))
		drum(pos + Vector3.RIGHT * .11, .091, .126, LAMP, AXLE)
	return finish()


func support() -> Mesh:
	var center := Vector3(0, -10., 0)
	box(center, Vector3(2.42, 19.36, 2.423), INK, .147)
	box(center, Vector3(2.11, 19.36, 2.76), IRON, .147)
	for i: int in 5:
		box(Vector3(0, -1. - i * 4.44, 0), Vector3(2.6, .382, 2.84), GLASS)
		box(Vector3(0, -1. - i * 4.44, 0), Vector3(2.63, .143, 2.97), BLUE)
	box(Vector3(0, -1.23, 0), Vector3(13.71, .721, 2.64), DARK)
	for side: int in [-1, 1]:
		tube(Vector3(0, -6., 0), Vector3(side * 5.87, -1.42, 0), .427, IRON)
	return finish()


func gondola() -> Mesh:
	var center := Vector3(0, -4.17, 0)
	box(center, Vector3(3.96, .91, 1.31), GLASS, .17)
	box(center + Vector3.DOWN * .4, Vector3(3.66, .16, 1.39), GOLD, .043)
	for i: int in range(-3, 4):
		var window: Vector3 = center + Vector3(i * .529, .04, .642)
		box(window, Vector3(.382, .423, .127), LAMP, .054)
		drum(window + Vector3.DOWN * .73, .072, .134, GLOW)
	for side: int in [-1, 1]:
		var origin := center + Vector3(1.71 * side, .39, .44)
		tube(origin, Vector3(4.17 * side, -1.7, 1.98), .056, IRON)
		tube(origin, Vector3(2.42 * side, -1.93, 2.77), .047, IRON)
		drum(Vector3(8.494 * side, 0, 0), .36, .282, GOLD, AXLE)
		drum(Vector3(8.78 * side, 0, 0), .161, .43, PINK, AXLE)
	for fin: int in 3:
		var rot := Basis(Vector3.RIGHT, TAU * fin / 3.)
		box(Vector3(7.7, 0, 0) + rot.y * 1.78, Vector3(1.96, 2.68, .176), RED, .149, rot)
		box(Vector3(7.84, 0, 0) + rot.y * 3.1, Vector3(2.07, .15, .317), GOLD, .073, rot)
		drum(Vector3(8.74, 0, 0) + rot.y * 3.1, .143, .157, GLOW, AXLE)
	return finish()
