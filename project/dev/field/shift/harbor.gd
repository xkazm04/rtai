extends SumpKit01
## The house band plays a pontoon that heaves on the reservoir outflow.


func stage() -> Mesh:
	box(Vector3(0, -.54, 0), Vector3(4.843, 1.064, 2.373), PATINA, .254)
	box(Vector3(0, -.149, 0), Vector3(4.898, .112, 2.426), INLAY, .246)
	box(Vector3(0, -.03, 0), Vector3(4.846, .064, 2.372), LEATHER, .25)
	box(Vector3(0, .016, 0), Vector3(4.391, .016, 1.858), VELVET)
	for i: int in 7:
		drum(Vector3(-2.01 + i * .668, -.273, 1.173), .248, .166, JET, FACE)
		drum(Vector3(-2.01 + i * .668, -.273, 1.244), .126, .076, INLAY, FACE)
	for side: int in [-1, 1]:
		for i: int in 4:
			lantern(Vector3(side * 2.29, .213, i * .596 - .914), .12)
		for j: int in 2:
			lantern(Vector3(side * (.776 + j * .78), .176, 1.091), .092)
	return finish()


func player(index: int) -> Mesh:
	var fabric: Color = [AUBERGINE, LEATHER, OXBLOOD][index]
	box(Vector3(0., .389, 0.), Vector3(.548, .763, .382), fabric, .085)
	drum(Vector3(0., .854, 0.), .127, .211, PLATE)
	box(Vector3(0., .969, .074), Vector3(.485, .386, .421), PATINA, .091)
	box(Vector3(0., .967, .266), Vector3(.485, .185, .126), JET)
	for side: float in [-1., 1.]:
		box(Vector3(.099 * side, .975, .338), Vector3(.121, .065, .028), LANTERN, .009)
		box(Vector3(.078 * side, .661, .209), Vector3(.114, .1, .041), INLAY, .024)
	drum(Vector3(0., 1.166, .048), .379, .052, JET)
	drum(Vector3(0., 1.277, .044), .24, .207, LEATHER)
	drum(Vector3(0., 1.218, .044), .246, .061, VELVET)
	tube(Vector3(.199, .673, .013), Vector3(.404, .293, .074), .096, fabric)
	tube(Vector3(-.2, .673, .01), Vector3(-.352, .331, .24), .094, fabric)
	return finish()


func legs() -> Mesh:
	for s: float in [-1., 1.]:
		tube(Vector3(.123 * s, .84, 0.), Vector3(.18 * s, .094, .069), .091, JET)
		box(Vector3(.18 * s, .069, .106), Vector3(.202, .134, .366), PLATE)
	return finish()


func drums() -> Mesh:
	var kick := Vector3(0, .468, .376)
	drum(kick, .477, .742, OXBLOOD, FACE)
	drum(kick + Vector3.BACK * .36, .48, .116, INLAY, FACE)
	drum(kick + Vector3.BACK * .423, .438, .026, SILK, FACE)
	hoop(kick + Vector3.BACK * .436, .353, .011, LEATHER)
	for i: int in 12:
		var rot := Basis(Vector3.BACK, i * TAU / 12.)
		drum(kick + rot.x * .389 + Vector3.BACK * .438, .019, .016, INLAY, FACE)
	spigot(kick + Vector3.BACK * .448, .123, PLATE)
	for s: float in [-1., 1.]:
		var place := Vector3(.563 * s, .009, .083)
		drum(place + Vector3.UP * .756, .026, 1.49, BRASS)
		drum(place + Vector3.UP * .84, .206, .246, VELVET)
		drum(place + Vector3.UP * .96, .217, .04, SILK)
		drum(place + Vector3.UP * (1.412 + .21 * s), .267, .046, BRASS)
	return finish()


func stick() -> Mesh:
	tube(Vector3.ZERO, Vector3(.087, -.216, .223), .048, PATINA)
	tube(Vector3(.087, -.216, .211), Vector3(.254, .016, .539), .021, SILK)
	return finish()


func trumpet() -> Mesh:
	var p := Vector3(0., .837, .271)
	drum(p + Vector3.BACK * .355, .047, .767, BRASS, FACE)
	drum(p + Vector3.BACK * .629, .116, .22, INLAY, FACE)
	drum(p + Vector3.BACK * .739, .172, .131, INLAY, FACE)
	drum(p + Vector3.BACK * .815, .244, .078, BRASS, FACE)
	drum(p + Vector3.BACK * .854, .215, .014, PLATE, FACE)
	drum(p + Vector3.BACK * .864, .127, .013, JET, FACE)
	hoop(p + Vector3.BACK * .854, .241, .021, BRASS)
	arc(
		p + Vector3(0, 0, .068),
		p + Vector3(0, -.416, -.327),
		p + Vector3(0, -.236, .467),
		.027,
		INLAY
	)
	arc(
		p + Vector3(0, -.236, .467),
		p + Vector3(0, -.153, .841),
		p + Vector3(0, 0, .536),
		.025,
		INLAY
	)
	for i: int in 3:
		drum(p + Vector3(0., -.083, .184 + i * .091), .04, .341, INLAY)
		drum(p + Vector3(0, .121, .184 + i * .091), .036, .046, BRASS)
	tube(Vector3(-.316, .337, .177), Vector3(0, .727, .54), .069, PATINA)
	tube(Vector3(.392, .316, .067), Vector3(0, .776, .694), .064, PATINA)
	return finish()


func pluck() -> Mesh:
	var hand := Vector3(-.263, .084, .359)
	tube(Vector3.ZERO, hand, .067, PATINA)
	oval(hand, Vector3(.099, .083, .086), PLATE)
	for j: int in 3:
		box(hand + Vector3((j - 1) * .056, -.014, .091), Vector3(.036, .054, .142), INLAY, .016)
	return finish()


func bass() -> Mesh:
	oval(Vector3(0, .579, 0.), Vector3(.418, .489, .194), WOOD)
	oval(Vector3(0, 1.097, 0.), Vector3(.303, .384, .146), OXBLOOD)
	box(Vector3(0, 1.668, 0.), Vector3(.103, 1.474, .136), LEATHER)
	oval(Vector3(0, 2.369, 0), Vector3(.123, .159, .119), INLAY)
	for s: float in [-1., 1.]:
		var f := Vector3(s * .176, .741, .177)
		arc(
			f + Vector3(0, .196, -.044),
			f + Vector3(-s * .076, 0, .036),
			f - Vector3.UP * .183,
			.023,
			JET
		)
		for j: int in 2:
			drum(Vector3(s * .123, 2.369 - j * .103, 0), .032, .126, PLATE, AXLE)
	for i: int in 3:
		var x := i * .037 - .036
		tube(Vector3(x, .227, .162), Vector3(x, 2.293, .123), .009, BRASS)
	return finish()
