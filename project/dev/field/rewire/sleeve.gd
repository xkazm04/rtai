class_name RewireSleeve09
extends RewireMetal09
## The dealer keeps its deck in one gripper and raises its next play with the other.


func upper() -> RewireSleeve09:
	axle(Vector3(0, -.177, 0), Vector3.UP * .397, .112, INK)
	axle(Vector3(0, -.18, 0), Vector3.UP * .159, .128, STEEL)
	axle(Vector3(0, -.176, 0), Vector3.UP * .044, .134, DARK)
	return self


func lower() -> RewireSleeve09:
	axle(Vector3.ZERO, Vector3.BACK * .235, .133, INK)
	axle(Vector3(0, 0, .127), Vector3.BACK * .046, .083, ALLOY)
	axle(Vector3(0, 0, .155), Vector3.BACK * .021, .035, DARK, 8)
	axle(Vector3(0, -.253, 0), Vector3.UP * .446, .112, DARK)
	axle(Vector3(0, -.174, 0), Vector3.UP * .143, .138, GOLD)
	box(Vector3(0, -.296, 0), Vector3(.269, .217, .279), HEAT, .033)
	axle(Vector3(0, -.405, 0), Vector3.UP * .047, .162, INK, 12)
	axle(Vector3(0, -.456, 0), Vector3.UP * .052, .131, ALLOY)
	return self


func palm(s: float) -> RewireSleeve09:
	box(Vector3(0, .058, 0), Vector3(.322, .247, .211), INK, .038)
	box(Vector3(.021 * s, .035, .075), Vector3(.274, .197, .128), PALE, .017)
	for j: int in 3:
		var x: float = .118 * (j - 1)
		var rot := Basis(Vector3.BACK, x * 2. + s * .335)
		var length: float = .257 if j == 1 else .185
		var point := Vector3(x, .108, .122)
		box(point, Vector3(.117, .139, .128), INK, .023)
		box(point + rot.y * length * .53, Vector3(.111, length, .088), CREAM, .017, rot)
		var tip: Vector3 = point + rot.y * length
		box(tip, Vector3(.093, .066, .094), PALE, .016, rot)
	box(
		Vector3(-.175 * s, .115, .045),
		Vector3(.104, .221, .112),
		CREAM,
		.02,
		Basis(Vector3.BACK, -s * .59)
	)
	return self


func ticket(front: bool) -> RewireSleeve09:
	var yellow: Color = LAMP if front else HEAT
	box(Vector3.ZERO, Vector3(.313, .445, .024), DARK, .012)
	box(Vector3(0, 0, .014), Vector3(.289, .424, .012), GOLD if front else CREAM, .009)
	box(Vector3(0, 0, .025), Vector3(.268, .399, .013), Color("151e40"), .007)
	for s: float in [-1., 1.]:
		axle(Vector3(.111 * s, .173, .035), Vector3.BACK * .009, .013, yellow, 4)
		axle(Vector3(.111 * s, -.173, .035), Vector3.BACK * .009, .013, yellow, 4)
	var size: float = 1.2 if front else .86
	var angle := Basis(Vector3.BACK, -.473)
	for i: float in [-1., 1.]:
		box(
			Vector3(.006 * i, .057 * size * i, .038),
			Vector3(.038, .136, .013) * size,
			yellow,
			.004,
			angle
		)
	box(
		Vector3(0, 0, .04),
		Vector3(.119, .032, .013) * size,
		yellow,
		.004,
		Basis(Vector3.BACK, .123)
	)
	return self
