extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Each method casts one reusable rigid part. The arm and leg links span local Y from 0 to 1.


func shell() -> ArrayMesh:
	box(Vector3(0, .18, 0), Vector3(2.65, 1.88, 1.94), RUST, .51)
	box(Vector3(0, 1.06, 0), Vector3(2.85, .21, 2.02), INK, .42)
	box(Vector3(0, 1.22, -.13), Vector3(2.37, .19, 1.62), IRON, .34)
	box(Vector3(0, -.68, 0), Vector3(2.8, .26, 1.92), DARK, .52)
	box(Vector3(0, -.95, 0), Vector3(2.26, .42, 1.61), IRON, .38)
	box(Vector3(0, -1.19, 0), Vector3(1.95, .21, 1.53), DARK, .31)
	box(Vector3(0, -.7, .94), Vector3(1.68, .64, .27), DARK, .13)
	for i: int in 7:
		var x: float = (i - 3) * .199
		box(Vector3(x + .093, -.7, 1.15), Vector3(.067, .51, .086), INK, .021)
	for s: float in [-1., 1.]:
		_flank(s)
		box(Vector3(s * .53, .34, -.99), Vector3(.84, .9, .13), DARK, .11)
		for j: int in 4:
			box(Vector3(s * .53, .01 + j * .18, -1.06), Vector3(.66, .079, .12), IRON)
	for i: int in 5:
		box(Vector3((i - 2) * .28, 1.33, .23), Vector3(.16, .073, .64), DARK)
	_port()
	return finish()


func grate() -> ArrayMesh:
	box(Vector3.ZERO, Vector3(1.4, .31, .06), FIRE)
	for i: int in 7:
		box(Vector3((i - 3) * .199, 0, .04), Vector3(.126, .18, .04), GLOW, .012)
	return finish()


func _flank(s: float) -> void:
	drum(Vector3(s * 1.25, .25, 0), .68, .56, INK, AXLE)
	drum(Vector3(s * 1.53, .25, 0), .51, .19, STEEL, AXLE)
	drum(Vector3(s * .81, 1.21, -.51), .52, .38, DARK)
	box(Vector3(s * 1.02, .16, .81), Vector3(.34, 1.49, .38), CLAY, .08)
	box(Vector3(s * .98, .59, .98), Vector3(.22, .38, .16), GOLD)
	for i: int in 3:
		drum(Vector3(s * 1.035, -.33 + i * .26, 1.), .064, .06, STEEL, FACE)
	tube(Vector3(s * 1.3, -.6, .41), Vector3(s * 1.5, -.35, .71), .107, IRON)
	tube(Vector3(s * 1.5, -.35, .71), Vector3(s * 1.5, .87, .71), .107, STEEL)
	tube(Vector3(s * 1.5, .87, .71), Vector3(s * 1.14, 1.18, .49), .107, IRON)
	box(Vector3(s * .58, .97, 1.), Vector3(1.11, .22, .38), FIRE, .06, Basis(Vector3.BACK, s * .19))


func _port() -> void:
	drum(Vector3(0, .26, .95), .83, .28, DARK, FACE)
	drum(Vector3(0, .26, 1.102), .74, .19, IRON, FACE)
	drum(Vector3(0, .26, 1.214), .594, .11, GOLD, FACE)
	drum(Vector3(0, .26, 1.27), .54, .114, DARK, FACE)
	for i: int in 10:
		var u: float = TAU * i / 10.
		drum(Vector3(sin(u) * .661, .26 + cos(u) * .661, 1.207), .043, .051, STEEL, FACE)


func iris() -> ArrayMesh:
	drum(Vector3.ZERO, .476, .105, FIRE, FACE)
	drum(Vector3(0, 0, .053), .393, .06, GLOW, FACE)
	drum(Vector3(0, 0, .096), .238, .066, RUST, FACE)
	drum(Vector3(0, 0, .124), .187, .082, DARK, FACE)
	drum(Vector3(0, 0, .176), .104, .043, GLOW, FACE)
	return finish()


func stack() -> ArrayMesh:
	drum(Vector3(0, -.49, 0), .317, 1.11, DARK)
	drum(Vector3(0, -.41, 0), .329, .729, FIRE)
	for i: int in 3:
		drum(Vector3(0, -.152 - .21 * i, 0), .335, .104, GLOW)
	for i: int in 6:
		var rib := Basis(Vector3.UP, i * TAU / 6.)
		box(rib * Vector3(0, -.441, .328), Vector3(.107, .89, .059), INK, .023, rib)
	drum(Vector3(0, .28, 0), .386, .79, INK)
	drum(Vector3(0, .04, 0), .438, .155, CLAY)
	drum(Vector3(0, .375, 0), .397, .124, GOLD)
	drum(Vector3(0, .662, 0), .462, .157, IRON)
	drum(Vector3(0, .739, 0), .36, .068, DARK)
	drum(Vector3(0, .78, 0), .241, .022, FIRE)
	for i: int in 8:
		var angle: float = i * PI * .25
		var b := Basis(Vector3.UP, angle)
		box(b * Vector3(0, .18, .385), Vector3(.09, .154, .026), GOLD, .009, b)
	return finish()


func sleeve() -> ArrayMesh:
	drum(Vector3(0, .5, 0), .244, 1., IRON)
	drum(Vector3(0, .27, 0), .268, .14, GOLD)
	drum(Vector3(0, .48, 0), .268, .13, INK)
	return finish()


func cap() -> ArrayMesh:
	box(Vector3.ZERO, Vector3(1.52, .84, 1.4), RUST, .32)
	box(Vector3(0, .396, 0), Vector3(1.58, .17, 1.44), FIRE, .29)
	box(Vector3(0, -.359, 0), Vector3(1.6, .214, 1.42), INK, .34)
	drum(Vector3(0, .466, 0), .48, .139, IRON)
	drum(Vector3(0, .538, 0), .34, .101, DARK)
	drum(Vector3(0, .591, 0), .26, .072, GOLD)
	drum(Vector3(0, .016, .68), .357, .148, DARK, FACE)
	drum(Vector3(0, .016, .768), .282, .108, STEEL, FACE)
	for i: int in 5:
		var hand := Basis(Vector3.BACK, (.5 - i * .25) * PI)
		var tint: Color = FIRE if i > 2 else INK
		box(hand * Vector3(0, .202, .826), Vector3(.043, .092, .032), tint, .008, hand)
	for s: float in [-1., 1.]:
		drum(Vector3(s * .395, -.56, 0), .218, .428, INK)
		drum(Vector3(s * .395, -.728, 0), .229, .115, IRON)
		box(Vector3(s * .59, .026, .55), Vector3(.121, .39, .273), GOLD)
	return finish()


func needle() -> ArrayMesh:
	box(Vector3(0, .082, 0), Vector3(.056, .297, .031), DARK, .01)
	drum(Vector3(0, 0, .03), .074, .054, DARK, FACE)
	drum(Vector3(0, 0, .058), .044, .031, GOLD, FACE)
	return finish()


func press() -> ArrayMesh:
	box(Vector3.ZERO, Vector3(1.56, 1.19, 1.58), CLAY, .244)
	box(Vector3(0, .513, 0), Vector3(1.69, .303, 1.68), INK, .293)
	box(Vector3(0, .673, 0), Vector3(1.37, .151, 1.38), IRON, .237)
	box(Vector3(0, -.558, 0), Vector3(1.59, .131, 1.59), GLOW, .151)
	box(Vector3(0, -.721, 0), Vector3(1.8, .28, 1.76), DARK, .203)
	box(Vector3(0, -.855, 0), Vector3(1.72, .068, 1.69), IRON, .162)
	for s: float in [-1., 1.]:
		box(Vector3(s * .787, 0, 0), Vector3(.173, .684, 1.16), FIRE, .072)
		drum(Vector3(s * .887, 0, 0), .266, .075, DARK, AXLE)
		drum(Vector3(s * .937, 0, 0), .183, .066, STEEL, AXLE)
		drum(Vector3(s * .383, .73, 0), .184, .20, INK)
		box(Vector3(0, .17, s * .792), Vector3(1.26, .39, .128), GOLD, .058)
		for j: int in 4:
			var x: float = (j - 1.5) * .303
			box(
				Vector3(x, .168, s * .862),
				Vector3(.139, .402, .036),
				DARK,
				.01,
				Basis(Vector3.BACK, .412)
			)
			box(Vector3(x, -.288, s * .758), Vector3(.262, .405, .293), RUST, .067)
			drum(Vector3(x, -.247, s * .912), .057, .05, IRON, FACE)
	return finish()


func piston() -> ArrayMesh:
	drum(Vector3(0, .48, 0), .242, .966, INK)
	drum(Vector3(0, .27, 0), .297, .41, CLAY)
	for s: float in [-1., 1.]:
		drum(Vector3(s * .395, .5, 0), .119, 1., STEEL)
		drum(Vector3(s * .395, .193, 0), .154, .302, DARK)
		drum(Vector3(s * .395, .33, 0), .174, .067, GOLD)
	return finish()


func link() -> ArrayMesh:
	box(Vector3(0, .5, 0), Vector3(.583, .975, .706), DARK, .11)
	box(Vector3(0, .46, .046), Vector3(.66, .591, .766), CLAY, .08)
	box(Vector3(0, .459, .418), Vector3(.509, .44, .126), RUST, .075)
	for s: float in [-1., 1.]:
		drum(Vector3(s * .216, .5, .402), .072, .933, STEEL)
		drum(Vector3(s * .216, .6, .402), .09, .34, INK)
		drum(Vector3(s * .216, .47, .402), .103, .073, GOLD)
	return finish()


func foot() -> ArrayMesh:
	box(Vector3(0, .13, .084), Vector3(1.095, .26, 1.33), DARK, .173)
	box(Vector3(0, .338, .043), Vector3(1., .276, 1.24), IRON, .142)
	drum(Vector3(0, .519, -.045), .383, .41, INK)
	for s: float in [-1., 1.]:
		box(Vector3(s * .252, .247, .626), Vector3(.421, .403, .72), CLAY, .092)
		box(
			Vector3(s * .252, .355, .726),
			Vector3(.416, .256, .61),
			GOLD,
			.105,
			Basis(Vector3.RIGHT, .29)
		)
		drum(Vector3(s * .428, .354, .074), .178, .229, STEEL, AXLE)
	return finish()


func knee() -> ArrayMesh:
	drum(Vector3.ZERO, .373, .65, INK, AXLE)
	box(Vector3(0, .019, .193), Vector3(.693, .65, .492), RUST, .127)
	drum(Vector3(0, .011, .447), .213, .073, IRON, FACE)
	drum(Vector3(0, .011, .488), .115, .083, DARK, FACE)
	return finish()
