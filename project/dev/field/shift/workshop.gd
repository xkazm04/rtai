extends SumpKit01
## The three rooms trade in bodies, bullion and blackmail.


func clinic() -> Mesh:
	box(Vector3(0, .141, 0), Vector3(3.086, .278, 1.607), LEATHER, .051)
	box(Vector3(0, .763, 0), Vector3(2.889, 1.116, 1.543), BOTTLE, .088)
	box(Vector3(0, 1.327, 0), Vector3(3.017, .137, 1.688), PATINA, .066)
	box(Vector3(0, 1.402, .23), Vector3(2.57, .023, .997), SILK, .009)
	for d: int in [-1, 1]:
		var x: float = d * 1.331
		drum(Vector3(x, 1.494, -.46), .077, 2.972, INLAY)
		lantern(Vector3(x, 2.786, -.46), .164, MINT)
		box(Vector3(x, .759, .647), Vector3(.195, 1.267, .32), PLATE, .02)
		for j: int in 3:
			var p := Vector3(x * .469, .428 + j * .31, .783)
			box(p, Vector3(1.116, .247, .063), PATINA, .024)
			box(p + Vector3.BACK * .056, Vector3(.417, .073, .082), INLAY, .018)
	var top := Vector3(0, 2.999, -.465)
	arc(
		top + Vector3.LEFT * 1.35, top + Vector3.UP * 1.081, top + Vector3.RIGHT * 1.35, .067, BRASS
	)
	drum(top, .578, .172, BOTTLE, FACE)
	hoop(top + Vector3.BACK * .082, .53, .033, INLAY)
	for i: int in 2:
		box(
			top + Vector3.BACK * .121,
			Vector3(.642, .216, .056),
			MINT,
			.02,
			Basis(Vector3.BACK, i * PI * .5)
		)
	oval(Vector3(-.732, 1.423, .338), Vector3(.504, .014, .392), OXBLOOD)
	hoop(Vector3(-.809, 1.511, .366), .249, .097, JET, Basis.IDENTITY)
	box(Vector3(-.819, 1.55, .659), Vector3(.28, .164, .162), INLAY, .027)
	drum(Vector3(-.803, 1.568, .749), .053, .032, CLAY, FACE)
	for i: int in 3:
		decanter(
			Vector3(.909 + .241 * (i % 2), 1.416, -.062 + i * .226), OXBLOOD if i == 1 else JADE
		)
	return finish()


func monitor() -> Mesh:
	box(Vector3.ZERO, Vector3(1.423, .958, .321), PLATE, .075)
	box(Vector3(0, 0, .137), Vector3(1.286, .854, .179), INLAY, .052)
	box(Vector3(0, 0, .224), Vector3(1.162, .738, .092), BOTTLE, .041)
	for i: int in range(-3, 4):
		box(Vector3(i * .16, 0, .271), Vector3(.007, .668, .012), PINE, .003)
	var wave: Array[float] = [0., 0., .041, -.052, .228, -.157, .034, 0., .0]
	for i: int in 8:
		var a := Vector3(-.531 + i * .127, wave[i], .281)
		var b := Vector3(-.531 + (i + 1) * .127, wave[i + 1], .281)
		tube(a, b, .017, MINT)
	return finish()


func scales() -> Mesh:
	box(Vector3(0, .121, 0), Vector3(3.656, .244, 1.641), WOOD, .075)
	for d: int in [-1, 1]:
		var x: float = 1.596 * d
		drum(Vector3(x, 1.814, -.358), .141, 3.513, INLAY)
		drum(Vector3(x, .419, -.358), .263, .769, LEATHER)
		lantern(Vector3(x, 3.523, -.358), .232)
		bar(Vector3(x, 2.694, -.379), Vector3(x * .603, 3.453, -.379), Vector2(.14, .211), INLAY)
		drum(Vector3(1.227 * d, 1.861, -.378), .028, 3.396, JET)
	box(Vector3(0, 3.415, -.32), Vector3(3.416, .322, .436), PLATE, .054)
	var p := Vector3(0, 3.372, -.109)
	drum(p, .596, .349, LANTERN, FACE)
	hoop(p + Vector3.BACK * .17, .589, .063, BRASS)
	for i: int in range(-5, 6):
		var b := Basis(Vector3.BACK, i * .354)
		box(p + b * Vector3(0, .485, .18), Vector3(.039, .109, .029), LEATHER, .006, b)
	tube(p + Vector3.BACK * .2, p + Vector3(.261, .316, .2), .026, CLAY)
	drum(p + Vector3.BACK * .21, .086, .073, JET, FACE)
	return finish()


func tray() -> Mesh:
	box(Vector3.ZERO, Vector3(2.811, .235, 1.249), LEATHER, .031)
	box(Vector3(0, .157, 0), Vector3(2.938, .076, 1.312), INLAY, .028)
	for tier: int in 4:
		for col: int in 4 - tier:
			for row: int in 2:
				var p := Vector3(
					-1.123 + .322 * col + .161 * tier, .299 + tier * .194, row * .529 - .268
				)
				box(p, Vector3(.319, .194, .509), YELLOW if row == 1 else HONEY, .037)
				box(p + Vector3.UP * .096, Vector3(.127, .01, .177), INLAY, .004)
	for i: int in 2:
		var p := Vector3(.421 + i * .576, .618, -.152 + i * .284)
		oval(p, Vector3(.378, .481, .471), SHADE)
		oval(p + Vector3.UP * .456, Vector3(.147, .22, .172), IVORY)
		drum(p + Vector3.UP * .401, .189, .115, LEATHER)
		drum(p + Vector3.BACK * .428, .122, .082, OXBLOOD, FACE)
	return finish()


func clock() -> Mesh:
	box(Vector3(0, .161, 0), Vector3(2.941, .315, 1.488), LEATHER, .115)
	box(Vector3(0, 1.722, 0), Vector3(2.881, 3.081, 1.024), WOOD, .121)
	box(Vector3(0, 1.721, .49), Vector3(2.694, 2.865, .163), INLAY, .071)
	box(Vector3(0, 1.771, .56), Vector3(2.551, 2.65, .103), JET, .057)
	for i: int in range(-1, 2):
		var p := Vector3(.782 * i, 1.413, .624)
		box(p, Vector3(.688, .418, .071), PLATE, .04)
		box(p + Vector3.BACK * .041, Vector3(.579, .28, .035), LANTERN, .027)
		tube(p + Vector3(.004, -.126, .077), p + Vector3(i * .107, .089, .077), .017, LEATHER)
		spigot(Vector3(.776 * i, .858, .629), .202, INLAY)
	for side: int in [-1, 1]:
		var p := Vector3(.641 * side, 2.411, .614)
		drum(p, .536, .163, LEATHER, FACE)
		drum(p, .457, .185, OXBLOOD, FACE)
		tube(p + Vector3(side * .439, 0, .063), p + Vector3(side * .298, -.592, .063), .022, PLATE)
		lantern(Vector3(1.195 * side, 3.41, 0), .157, LILAC)
	box(Vector3(0, 1.815, .659), Vector3(1.963, .107, .136), INLAY, .03)
	return finish()


func spool() -> Mesh:
	hoop(Vector3.ZERO, .518, .037, HONEY)
	drum(Vector3.ZERO, .209, .081, INLAY, FACE)
	drum(Vector3.BACK * .06, .102, .093, GLINT, FACE)
	for i: int in 3:
		var b := Basis(Vector3.BACK, TAU * i / 3.)
		box(b * Vector3(0, .334, 0), Vector3(.161, .402, .066), INLAY, .022, b)
		drum(b * Vector3(0, .367, .037), .048, .033, JET, FACE)
	return finish()
