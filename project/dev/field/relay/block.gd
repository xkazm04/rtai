class_name RelayBlock02
extends RelayPaint02
## Stacked route blocks and the low timing beam share their actual collision silhouettes.


func stacked(side: float) -> ArrayMesh:
	box(Vector3(0, 1.067, 0), Vector3(2.26, 2.104, .96), RUBBER, .12)
	for k: float in [-1., 1.]:
		var p := Vector3(k * 1.044, 1.078, 0)
		box(p, Vector3(.191, 2.15, 1.04), ORANGE, .037)
		box(p + Vector3.BACK * .526, Vector3(.057, 1.3, .034), LAMP, .01)
		for y: float in [-.883, .883]:
			hex_head(p + Vector3(0, y, .532), .065, FACE)
	box(Vector3(0, 1.066, .479), Vector3(1.86, 1.7, .132), Color("bf3b2b"), .09)
	box(Vector3(0, 1.066, .563), Vector3(1.66, 1.41, .112), NAVY, .09)
	for k: float in [-1., 1.]:
		for t: float in [-1., 1.]:
			var p := Vector3(k * .343, 1.066 + t * .226, .641)
			box(p, Vector3(.206, .777, .068), MINT, .024, Basis(Vector3.BACK, -t * side * .769))
	for i: int in 7:
		var p := Vector3(-.72 + i * .24, 1.999, .514)
		panel(p, Vector3.RIGHT * .119, Vector3(-.128, .175, 0), SHELL)
	return finish()


func timing_bar() -> ArrayMesh:
	box(Vector3(0, .325, 0), Vector3(4.21, .554, .611), RUBBER, .062)
	box(Vector3(0, .33, .31), Vector3(4.1, .4, .048), Color("cf2e20"), .02)
	box(Vector3(0, .59, 0), Vector3(4.231, .12, .49), ORANGE, .048)
	box(Vector3(0, .645, 0), Vector3(4.22, .039, .232), LAMP, .012)
	for i: int in 15:
		var p := Vector3(-1.81 + i * .26, .33, .337)
		panel(p, Vector3.RIGHT * .129, Vector3(-.203, .387, 0), SHELL)
	for k: float in [-1., 1.]:
		var p := Vector3(k * 1.921, .33, 0)
		box(p, Vector3(.269, .66, .732), YELLOW, .049)
		hex_head(p + Vector3.BACK * .374, .094, FACE)
	box(Vector3(0, .341, .351), Vector3(.966, .611, .169), NAVY, .087)
	for k: float in [-1., 1.]:
		var p := Vector3(.157 * k, .359, .441)
		box(p, Vector3(.126, .478, .064), MINT, .016, Basis(Vector3.BACK, k * .825))
	return finish()


func slat() -> ArrayMesh:
	box(Vector3.ZERO, Vector3(.369, .18, .132), ORANGE, .026)
	box(Vector3.BACK * .051, Vector3(.366, .147, .072), NAVY, .016)
	for s: float in [-1., 1.]:
		var p := Vector3(.027 * s, .0, .089)
		panel(p, Vector3.RIGHT * .034, Vector3(-.066, .142, 0), SHELL)
		hex_head(Vector3(.141 * s, 0, .091), .016, FACE)
	return finish()
