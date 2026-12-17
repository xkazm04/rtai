extends ShiftKit01
## The actual exit runs east. The boom swings clear when the stamp lands.


func post(side: int = 0) -> Mesh:
	for d: int in [-1, 1]:
		if side != 0 and d != side:
			continue
		var p := Vector3(0, 1.321, d * 1.781)
		box(p, Vector3(.659, 2.781, .512), BRASS, .078)
		box(p - Vector3.UP * .891, Vector3(.801, 1.046, .591), ASH, .078)
		box(p + Vector3.UP * 1.41, Vector3(.723, .284, .563), NAVY, .061)
		box(p + Vector3.UP * 1.615, Vector3(.505, .239, .458), GLINT, .06)
		drum(p + Vector3.LEFT * .351, .189, .063, COAL, AXLE)
		drum(p + Vector3.LEFT * .404, .108, .059, BOLT, AXLE)
	return finish()


func boom() -> Mesh:
	box(Vector3(0, 0, 1.726), Vector3(.21, .291, 3.456), PAPER, .047)
	for i: int in 8:
		box(
			Vector3(0, 0, i * .421 + .213),
			Vector3(.238, .293, .191),
			CLAY,
			.013,
			Basis(Vector3.RIGHT, .32)
		)
	box(Vector3(-.133, 0, 1.726), Vector3(.101, .644, .698), NAVY, .041)
	drum(Vector3(-.216, 0, 1.726), .24, .076, CLAY, AXLE)
	box(Vector3(-.277, 0, 1.726), Vector3(.025, .083, .381), PAPER, .01)
	return finish()


func zigzag() -> Mesh:
	for i: int in 4:
		for d: int in [-1, 1]:
			var p := Vector3(4.01 + i * 1.863, .022, -6.11 + d * .317)
			var b := Basis(Vector3.UP, -d * .553)
			box(p, Vector3(.174, .019, .814), YELLOW, .009, b)
	return finish()
