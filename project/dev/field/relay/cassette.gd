class_name RelayCassette02
extends RelayPaint02
## Symmetric reel seated in the left handle. Its broad end caps and ribs keep
## the rotation legible even when the light catches the glass from behind.

const BOLT := Color("d4deed")


func shell() -> ArrayMesh:
	drum(Vector3.ZERO, .024, .152, NAVY)
	for side: float in [-1., 1.]:
		var p := Vector3.UP * side * .051
		drum(p, .041, .015, SLATE)
		drum(p + Vector3.UP * .009 * side, .043, .018, YELLOW)
		drum(p + Vector3.UP * .015 * side, .044, .006, ORANGE)
		drum(p + Vector3.UP * .022 * side, .037, .011, RUBBER)
		drum(p + Vector3.UP * .027 * side, .026, .008, CHROME)
		drum(p + Vector3.UP * .029 * side, .019, .011, NAVY)
		drum(p + Vector3.UP * .035 * side, .012, .007, MINT)
		for index: int in 6:
			var rot := Basis(Vector3.UP, index * TAU / 6.)
			hex_head(p + rot * Vector3(0, .026 * side, .031), .004)
	for i: int in 4:
		var rot := Basis(Vector3.UP, i * TAU / 4. + PI * .25)
		var a := rot * Vector3.BACK * .034
		box(a, Vector3(.013, .106, .017), NAVY, .004, rot)
		box(a + rot.z * .007, Vector3(.009, .094, .008), BOLT, .003, rot)
	hoop(Vector3.ZERO, .034, .004, SLATE)
	return finish()


func rotor() -> ArrayMesh:
	drum(Vector3.ZERO, .029, .103, MINT)
	for x: float in [-1., 1.]:
		hoop(Vector3.UP * .026 * x, .029, .004, MINT)
	return finish()
