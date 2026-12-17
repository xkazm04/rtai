extends RefCounted
## A chequered finish. Fork markers match the launch ramp and the crown.
const MILK := Color("fbebcd")
const INK := Color("202244")
const BLUE := Color("194782")
const GOLD := Color("ffac1a")
const JADE := Color("3bffd1")


func sign(final: bool) -> Mesh:
	var a := ExitCast04.new()
	for side: int in [-1, 1]:
		var x: float = side * 8.404
		a.box(Vector3(x, 3.8, 0), Vector3(.658, 9.6, .855), INK, .083)
		a.box(Vector3(x, 1.77, 0), Vector3(1.047, 4.14, 1.327), GOLD, .129)
		a.box(Vector3(x, 5.13, .377), Vector3(.228, 2.1, .212), JADE)
		a.box(Vector3(x, 8.35, 0), Vector3(.879, 1.746, 1.492), GOLD, .153)
		a.tube(Vector3(x, 4.491, 0), Vector3(side * 6.264, 7., 0), .186, INK)
		a.drum(Vector3(x, 9.35, 0), .232, .451, JADE)
	a.box(Vector3(0, 7.63, 0), Vector3(16.571, 2.17, .837), BLUE, .128)
	a.box(Vector3(0, 8.837, 0), Vector3(16.12, .227, .768), MILK, .061)
	a.box(Vector3(0, 6.51, .123), Vector3(16.52, .243, .622), INK, .061)
	if final:
		_flag(a)
	else:
		_board(a)
	return a.finish()


func _flag(a: ExitCast04) -> void:
	for i: int in range(-11, 11):
		for j: int in 3:
			var p := Vector3((i + .5) * .705, 6.987 + j * .642, .455)
			var k: Color = MILK if (i + j) % 2 == 0 else INK
			a.box(p, Vector3(.717, .662, .163), k, .013)
	a.box(Vector3(0, 8.96, 0), Vector3(6.39, .264, .436), GOLD)
	for side: int in [-1, 1]:
		a.tube(Vector3(7.87 * side, 8.73, 0), Vector3(7.87 * side, 11.3, 0), .051, MILK)
		a.box(Vector3(6.92 * side, 10.64, 0), Vector3(1.936, 1.211, .117), GOLD, .026)


func _board(a: ExitCast04) -> void:
	a.box(Vector3(0, 7.639, .483), Vector3(.163, 1.583, .082), MILK)
	for side: int in [-1, 1]:
		var k: Color = GOLD if side == 1 else JADE
		var p := Vector3(5.123 * side, 7.58, .521)
		for j: int in 2:
			for arc: int in [-1, 1]:
				var hinge := Basis(Vector3.BACK, side * arc * .792)
				a.box(
					p + Vector3(j * 1.065 * side, arc * .32, 0),
					Vector3(.331, 1.138, .118),
					k,
					.069,
					hinge
				)
		a.box(Vector3(4.062 * side, 6.511, .484), Vector3(7.265, .221, .162), k)
	var crown := Vector3(2.63, 7.053, .528)
	a.box(crown, Vector3(2.23, .318, .214), GOLD, .043)
	for i: int in range(-1, 2):
		var prong := Basis(Vector3.BACK, -i * .318)
		var spike: Vector3 = crown + Vector3.RIGHT * i * .811 + prong.y * .486
		a.box(spike, Vector3(.433, 1.13, .223), GOLD, .064, prong)
		a.drum(spike + prong.y * .542, .193, .227, MILK, ExitCast04.FACE)
	var ramp := Vector3(-2.611, 7.292, .529)
	a.box(ramp, Vector3(2.268, .31, .213), JADE, .05, Basis(Vector3.BACK, -.314))
	a.box(ramp + Vector3.LEFT, Vector3(.22, .715, .188), JADE)
	for j: int in 5:
		var dot := Vector3(-3.887 + j * .361, 8.26 - j * j * .027, .561)
		a.drum(dot, .105, .229, MILK, ExitCast04.FACE)


func fork() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, .94, 0), Vector3(.414, 1.78, 1.204), INK)
	a.box(Vector3(0, 1.313, 0), Vector3(1.313, 1.295, .448), INK, .14, Basis(Vector3.BACK, PI / 4))
	for x: int in [-1, 1]:
		for j: int in 2:
			var p := Vector3(.272 * x, 1.364 - j * .417, .301)
			a.box(p, Vector3(.655, .189, .128), GOLD, .046, Basis(Vector3.BACK, -.804 * x))
	return a.finish()
