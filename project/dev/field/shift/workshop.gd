extends ShiftKit01
## The three instruments use distinct silhouettes, colours and moving parts.


func clinic() -> Mesh:
	box(Vector3(0, .141, 0), Vector3(3.086, .278, 1.607), PINE, .051)
	box(Vector3(0, .763, 0), Vector3(2.889, 1.116, 1.543), FROST, .088)
	box(Vector3(0, 1.327, 0), Vector3(3.017, .137, 1.688), WHITE, .066)
	box(Vector3(.513, .767, .786), Vector3(1.261, .865, .127), WHITE, .035)
	box(Vector3(.491, .7, .872), Vector3(.158, .586, .04), PINE, .017)
	box(Vector3(.491, .7, .872), Vector3(.583, .158, .039), PINE, .017)
	for d: int in [-1, 1]:
		var x: float = d * 1.346
		drum(Vector3(x, 1.494, -.46), .077, 2.952, PINE)
		drum(Vector3(x, 2.794, -.46), .141, .267, BOLT)
		box(Vector3(x, .759, .647), Vector3(.195, 1.267, .32), PINE, .02)
		for j: int in 5:
			box(Vector3(-.689, .43 + j * .161, .788), Vector3(.651, .073, .04), PINE, .008)
	for i: int in range(-4, 5):
		var b := Basis(Vector3.RIGHT, .148)
		var enamel: Color = WHITE if i % 2 else FROST
		box(Vector3(i * .377, 2.906, -.06), Vector3(.374, .184, 1.729), enamel, .063, b)
		box(Vector3(i * .377, 2.714, .778), Vector3(.373, .203, .091), enamel, .035)
	for i: int in 3:
		var p := Vector3(-1.073 + .268 * i, 1.564, .32)
		drum(p, .115, .327, JADE)
		drum(p + Vector3.UP * .192, .094, .069, WHITE)
		drum(p + Vector3.UP * .016, .117, .086, IVORY)
	return finish()


func monitor() -> Mesh:
	box(Vector3.ZERO, Vector3(1.423, .958, .321), PINE, .075)
	box(Vector3(0, 0, .137), Vector3(1.286, .854, .179), FROST, .052)
	box(Vector3(0, 0, .224), Vector3(1.162, .738, .092), COAL, .041)
	for i: int in range(-3, 4):
		box(Vector3(i * .16, 0, .271), Vector3(.007, .668, .012), PINE, .003)
	var wave: Array[float] = [0., 0., .041, -.052, .228, -.157, .034, 0., .0]
	for i: int in 8:
		var a := Vector3(-.531 + i * .127, wave[i], .281)
		var b := Vector3(-.531 + (i + 1) * .127, wave[i + 1], .281)
		tube(a, b, .017, MINT)
	return finish()


func scales() -> Mesh:
	box(Vector3(0, .121, 0), Vector3(3.656, .244, 1.641), ZINC, .075)
	for d: int in [-1, 1]:
		var x: float = 1.596 * d
		box(Vector3(x, 1.814, -.358), Vector3(.268, 3.513, .438), BRASS, .047)
		box(Vector3(x, .419, -.358), Vector3(.425, .769, .628), COAL, .07)
		box(Vector3(x, 1.979, -.076), Vector3(.122, 2.871, .284), NAVY, .02)
		bar(Vector3(x, 2.694, -.379), Vector3(x * .603, 3.453, -.379), Vector2(.14, .211), HONEY)
	box(Vector3(0, 3.615, -.32), Vector3(3.724, .422, .683), BRASS, .054)
	warning(Vector3(0, 3.605, .021), Vector2(3.145, .233), 11)
	box(Vector3(0, 3.597, -.106), Vector3(.906, .574, .705), OCEAN, .023)
	cog(Vector3(0, 3.604, .265), .215, BRASS, NAVY)
	return finish()


func tray() -> Mesh:
	box(Vector3.ZERO, Vector3(2.811, .235, 1.249), NAVY, .031)
	box(Vector3(0, .157, 0), Vector3(2.938, .076, 1.312), BRASS, .028)
	for i: int in [-1, 1]:
		var p := Vector3(.69 * i, .717, 0)
		var color: Color = CITRUS if i == 1 else SLAB
		box(p, Vector3(1.24, 1.049, 1.057), color, .054)
		for d: int in [-1, 1]:
			box(p + Vector3(d * .348, 0, 0), Vector3(.096, 1.108, 1.089), ASH, .011)
			box(p + Vector3(d * .345, .148, .544), Vector3(.134, .164, .062), BOLT, .015)
		box(p + Vector3(0, -.093, .527), Vector3(.41, .186, .027), WHITE, .007)
		cog(p + Vector3(0, .17, .546), .126, CLAY, PAPER)
	return finish()


func clock() -> Mesh:
	box(Vector3(0, .177, 0), Vector3(2.66, .35, 1.23), NAVY, .173)
	box(Vector3(0, 1.032, 0), Vector3(2.31, 1.483, .743), OCEAN, .093)
	box(Vector3(0, 1.571, .08), Vector3(2.443, .583, .792), ZINC, .058)
	for i: int in range(-1, 2):
		var p := Vector3(.711 * i, 1.516, .455)
		box(p, Vector3(.63, .441, .098), NAVY, .042)
		drum(p + Vector3.BACK * .077, .147, .079, BOLT, FACE)
		drum(p + Vector3.BACK * .121, .097, .04, GLINT, FACE)
		box(Vector3(i * .716, .886, .387), Vector3(.328, .206, .11), BRASS, .033)
	for i: int in [-1, 1]:
		box(Vector3(.948 * i, 2.644, 0), Vector3(.155, 2.04, .332), BRASS)
		bar(Vector3(.939 * i, 2.88, 0), Vector3(.27 * i, 3.579, 0), Vector2(.132, .129), HONEY)
	var p := Vector3(0, 2.746, .038)
	drum(p, .933, .505, NAVY, FACE)
	drum(p + Vector3.BACK * .221, .866, .156, BRASS, FACE)
	drum(p + Vector3.BACK * .31, .762, .058, PAPER, FACE)
	for i: int in 12:
		var b := Basis(Vector3.BACK, i * PI / 6.)
		box(p + b * Vector3(0, .656, .358), Vector3(.056, .136, .021), NAVY, .009, b)
	bar(p + Vector3.BACK * .38, p + Vector3(-.39, -.051, .38), Vector2(.082, .045), COAL)
	bar(p + Vector3.BACK * .408, p + Vector3(-.569, -.186, .408), Vector2(.052, .031), CLAY)
	drum(p + Vector3.BACK * .436, .098, .067, BOLT, FACE)
	return finish()
