extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Stamped armour, louvres and inset brake lenses on a wide rear axle.
const BLACK := Color("17101d")
const RED := Color("ff2609")
const PLATE := Color("dac5a0")
const TRIM := Color("898091")


func body(hull: Color = PLATE, player: bool = true) -> Mesh:
	box(Vector3(0, .54, 0), Vector3(2.62, .59, 4.52), BLACK, .21)
	box(Vector3(0, .875, 0), Vector3(2.85, .545, 4.68), hull, .21)
	box(Vector3(0, 1.132, -.377), Vector3(2.38, .481, 2.45), BLACK, .26)
	box(Vector3(0, 1.461, -.349), Vector3(2.07, .5, 1.997), Color("362440"), .21)
	box(Vector3(0, 1.763, -.416), Vector3(2.12, .13, 1.91), hull, .15)
	box(Vector3(0, .871, 2.303), Vector3(2.774, .54, .176), BLACK, .065)
	box(Vector3(0, .463, 2.323), Vector3(2.93, .201, .229), TRIM, .07)
	box(Vector3(0, 1.154, 1.689), Vector3(2.771, .135, 1.24), hull, .063)
	for i: int in 5:
		box(Vector3(0, 1.284 + .108 * i, 1.107 - .119 * i), Vector3(2.113, .069, .256), DARK)
	for sign_x: float in [-1., 1.]:
		_plates(sign_x, hull, player)
		_tail(sign_x)
	if player:
		_hook()
		_guard()
	else:
		_fangs()
	return finish()


func _plates(side: float, hue: Color, player: bool) -> void:
	var p := Vector3(1.256 * side, 1.178, 1.47)
	box(p, Vector3(.546, .211, 1.57), hue, .094)
	for j: int in 6:
		drum(p + Vector3(.194 * side, .112, j * .243 - .596), .025, .019, TRIM)
	for j: int in 3:
		drum(p + Vector3(.278 * side, -.032, .26 * j - .27), .081, .018, BLACK, AXLE)
	box(Vector3(1.369 * side, .447, 0), Vector3(.219, .185, 1.5), IRON)
	box(Vector3(1.447 * side, .822, 0), Vector3(.112, .563, 1.42), GOLD if player else BLACK)
	for j: int in 3:
		var rot := Basis(Vector3.RIGHT, -.54)
		box(Vector3(1.504 * side, .82, j * .422 - .417), Vector3(.019, .633, .212), BLACK, .01, rot)
	var bar := Vector3(.786 * side, 1.791, .487)
	tube(bar, Vector3(.95 * side, 1.192, 1.162), .043, TRIM)
	tube(bar, Vector3(.22 * side, 1.196, 1.213), .044, TRIM)
	box(Vector3(1.017 * side, 1.487, -.383), Vector3(.057, .346, 1.532), Color("103375"))
	box(Vector3(1.045 * side, 1.464, .066), Vector3(.069, .457, .087), TRIM)
	box(Vector3(1.407 * side, 1.31, -.931), Vector3(.373, .185, .24), hue, .073)
	for j: int in 2:
		var pos := Vector3(side * (.337 + j * .32), 1.229, 1.74)
		box(pos, Vector3(.241, .019, 1.173), BLACK, .003)
		box(Vector3(pos.x, 1.835, -.415), Vector3(.237, .019, 1.738), BLACK, .003)
	box(Vector3(1.13 * side, .884, -2.323), Vector3(.449, .229, .104), GLOW, .047)


func _tail(side: float) -> void:
	var origin := Vector3(.878 * side, .862, 2.411)
	box(origin, Vector3(.966, .415, .088), TRIM, .054)
	box(origin, Vector3(.925, .37, .09), BLACK, .054)
	for j: int in 5:
		var p := origin + Vector3(.166 * j - .333, 0, .045)
		box(p, Vector3(.138, .254, .032), RED, .014)
		box(p + Vector3.BACK * .019, Vector3(.12, .054, .021), GOLD, .009)
	for i: int in [-1, 1]:
		var bar := origin + Vector3(0, i * .104, .074)
		box(bar, Vector3(.993, .027, .049), IRON, .009)
		box(bar + Vector3(side * .451, -i * .104, .0), Vector3(.037, .323, .037), TRIM)
	var vent := Vector3(.894 * side, .302, 2.352)
	drum(vent, .164, .41, TRIM, FACE)
	drum(vent + Vector3.BACK * .205, .132, .034, BLACK, FACE)
	drum(vent + Vector3.BACK * .227, .079, .026, RED, FACE)
	box(Vector3(1.232 * side, .39, 2.418), Vector3(.092, .329, .123), DARK)
	tube(Vector3(.916 * side, .51, 2.437), Vector3(.916 * side, .394, 2.445), .041, STEEL)


func _hook() -> void:
	box(Vector3(0, .866, 2.403), Vector3(.687, .273, .058), GOLD, .021)
	for i: int in 6:
		var angle := Basis(Vector3.BACK, .521)
		box(Vector3(i * .095 - .23, .866, 2.441), Vector3(.041, .15, .021), BLACK, .007, angle)
	for i: int in 18:
		var x: float = i * .08 - .68
		var p := Vector3(x, .253 + x * x * .51, 2.517)
		var rot := Basis(Vector3.BACK, x) * Basis(Vector3.RIGHT, PI * .5 * (i % 2))
		drum(p, .057, .032, IRON, rot)
		drum(p, .027, .039, DARK, rot)


func _fangs() -> void:
	box(Vector3(0, .224, 0), Vector3(.34, .162, 3.35), DARK)
	for z: float in [-1.4, 1.4]:
		tube(Vector3(-1.32, .219, z), Vector3(1.32, .219, z), .083, IRON)
		box(Vector3(0, .202, z), Vector3(.634, .21, .546), TRIM, .105)
	for side: int in [-1, 1]:
		var pipe := Vector3(side * .843, .18, 2.073)
		tube(pipe, Vector3(.637 * side, .193, -1.13), .068, TRIM)
		box(Vector3(side * .718, .172, .34), Vector3(.294, .179, .92), IRON, .074)
	for i: int in range(-4, 5):
		var x: float = i * .181
		var pos := Vector3(x, .49 + x * x * .22, 2.51)
		box(pos, Vector3(.146, .233, .097), PLATE, .028, Basis(Vector3.BACK, x * .47))
	for side: int in [-1, 1]:
		box(Vector3(1.16 * side, 1.346, 1.672), Vector3(.115, .516, .422), IRON)
	box(Vector3(0, 1.604, 1.76), Vector3(3.21, .12, .559), BLACK, .047)


func racer(hue: Color) -> Mesh:
	for side: int in [-1, 1]:
		for z: float in [-1.4, 1.4]:
			var p := Vector3(1.28 * side, .526, z)
			drum(p, .53, .484, BLACK, AXLE)
			drum(p + Vector3.RIGHT * .247 * side, .36, .065, hue, AXLE)
			drum(p + Vector3.RIGHT * .29 * side, .226, .069, IRON, AXLE)
	return body(hue, false)


func _guard() -> void:
	for side: int in [-1, 1]:
		var a := Vector3(side * .57, 1.869, .527)
		var b := Vector3(side * .816, 1.22, 1.224)
		tube(a, b, .052, IRON)
		for j: int in 5:
			var p := a.lerp(b, j * .231) + Vector3(0, .026, .062)
			drum(p, .023, .012, PLATE, FACE)
		var latch := Vector3(side * .977, 1.232, 2.117)
		box(latch, Vector3(.094, .026, .169), IRON)
		drum(latch + Vector3.UP * .021, .027, .038, TRIM)
		box(Vector3(side * 1.229, .418, 2.504), Vector3(.135, .243, .047), TRIM, .014)
	tube(Vector3(-1.43, .485, 2.547), Vector3(1.43, .485, 2.547), .052, STEEL)
