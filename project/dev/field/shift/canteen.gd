extends SumpKit01
## Bending at the waist brings the collar into view. The bottle and glasses
## stay vertical on a separate pivot between both hands.

const HAIR := Color("2c1923")
const LINEN := Color("ad9382")
const SKIN := Color("b66b4c")
const LIGHT := Color("e6956e")
const BOOT := Color("38222b")


func waiter() -> Mesh:
	var bend := Basis(Vector3.RIGHT, .202)
	oval(Vector3(0, .282, 0), Vector3(.273, .361, .166), LINEN, bend, 14)
	drum(Vector3(0, .077, 0), .176, .128, LEATHER)
	box(Vector3(0, .13, .164), Vector3(.312, .328, .038), SILK, .032)
	_neck()
	for s: float in [-1., 1.]:
		var shoulder := Vector3(s * .223, .46, .049)
		oval(shoulder, Vector3(.108, .118, .121), SILK)
		var elbow := Vector3(s * .296, .148, .179)
		tube(shoulder, elbow, .085, LINEN)
		tube(elbow, elbow + Vector3.UP * .084, .092, SILK)
		var palm := Vector3(s * .264, .204, .49)
		tube(elbow, palm, .059, SKIN)
		tube(palm.lerp(elbow, .17), palm.lerp(elbow, .31), .065, INLAY)
		oval(palm, Vector3(.052, .042, .093), LIGHT, bend)
		for j: int in 4:
			oval(palm + Vector3((j - 1.5) * .019, .025, .089), Vector3(.013, .014, .046), LIGHT)
	return finish()


func carafe() -> Mesh:
	var tray := Vector3.ZERO
	drum(tray, .37, .04, INLAY)
	drum(tray + Vector3.UP * .021, .348, .016, BRASS)
	var flask := Vector3(-.171, .174, -.036)
	oval(flask, Vector3(.133, .169, .133), HONEY)
	drum(flask + Vector3.UP * .15, .051, .23, INLAY)
	drum(flask + Vector3.UP * .261, .061, .048, GLINT)
	hoop(flask, .119, .012, INLAY, Basis.IDENTITY)
	hoop(flask + Vector3.UP * .097, .106, .009, GLINT, Basis.IDENTITY)
	for i: int in 10:
		var b := Basis(Vector3.UP, TAU * i / 10.)
		oval(flask + b.z * .126, Vector3(.009, .058, .009), LANTERN, b, 6)
	for i: int in 2:
		var pos := tray + Vector3(.133, .102, .131 - i * .272)
		drum(pos, .059, .143, PATINA)
		drum(pos + Vector3.UP * .079, .062, .032, LANTERN)
	return finish()


func _neck() -> void:
	var p := Vector3(0, .821, .213)
	var b := Basis(Vector3.RIGHT, .264)
	tube(Vector3(0, .451, .089), p, .09, SKIN)
	oval(p, Vector3(.136, .181, .142), LIGHT, b, 16)
	oval(p + Vector3(0, .062, -.064), Vector3(.166, .174, .159), HAIR, b, 16)
	oval(p + Vector3(0, .084, -.217), Vector3(.118, .106, .114), BOOT, b)
	hoop(p + Vector3(0, .083, -.183), .084, .013, INLAY)
	oval(p + b * Vector3(0, -.041, .133), Vector3(.026, .043, .039), SKIN, b)
	box(p + b * Vector3(0, -.092, .123), Vector3(.068, .013, .013), LEATHER, .003, b)
	for s: float in [-1., 1.]:
		oval(p + Vector3(.136 * s, -.02, .014), Vector3(.024, .043, .029), SKIN)
		oval(p + b * Vector3(.059 * s, .0, .129), Vector3(.029, .01, .012), HAIR, b)
		oval(p + b * Vector3(.118 * s, .042, .052), Vector3(.021, .116, .061), HAIR, b)
		box(Vector3(.066 * s, .401, .161), Vector3(.031, .271, .022), WOOD, .006)
		box(Vector3(.049 * s, .303, -.146), Vector3(.037, .193, .022), JET, .004)


func shoes() -> Mesh:
	oval(Vector3(0, .837, 0), Vector3(.23, .172, .177), LINEN)
	box(Vector3(0, .652, .118), Vector3(.413, .391, .163), SILK, .061)
	for side: float in [-1., 1.]:
		var foot := Vector3(.143 * side, .0, .141 * side)
		var knee := Vector3(.137 * side, .493, foot.z * .646 + .098)
		tube(Vector3(side * .113, .834, 0.), knee, .111, HAIR)
		tube(knee, foot + Vector3.UP * .135, .077, BOOT)
		oval(foot + Vector3(0, .068, .071), Vector3(.091, .081, .176), JET)
	return finish()


func collar() -> Mesh:
	drum(Vector3.ZERO, .15, .115, PLATE)
	drum(Vector3.ZERO, .154, .045, INLAY)
	drum(Vector3(0, 0, -.149), .061, .051, LANTERN, FACE)
	drum(Vector3(0, 0, -.176), .024, .012, OXBLOOD, FACE)
	return finish()


func irons() -> Mesh:
	for side: float in [-1., 1.]:
		var foot := Vector3(.143 * side, 0, .141 * side)
		drum(foot + Vector3.UP * .166, .103, .071, INLAY)
	arc(
		Vector3(-.143, .152, -.141),
		Vector3(.0, -.071, .119),
		Vector3(.143, .152, .141),
		.012,
		PLATE
	)
	return finish()


func recliner(tone: Color) -> Mesh:
	var tilt := Basis(Vector3.RIGHT, -.276)
	box(Vector3(0, .477, 0), Vector3(1.379, .911, 1.14), LEATHER, .191)
	box(Vector3(0, 1.042, -.438), Vector3(1.384, 1.597, .319), VELVET, .116, tilt)
	for side: float in [-1., 1.]:
		var arm := Vector3(.564 * side, 1., .125)
		box(arm, Vector3(.292, .571, 1.208), OXBLOOD, .121)
		spigot(arm + Vector3(0, .124, .608), .136, INLAY)
		var hand := Vector3(.519 * side, 1.359, .411)
		tube(Vector3(.41 * side, 1.464, 0.), hand, .131, tone)
		oval(hand, Vector3(.14, .113, .171), PATINA)
		var knee := Vector3(side * .244, .799, .976)
		tube(Vector3(side * .223, .947, .174), knee, .177, tone)
		tube(knee, knee + Vector3(.0, -.526, .386), .116, PLATE)
		box(knee + Vector3(0, -.64, .52), Vector3(.354, .218, .549), LEATHER)
	oval(Vector3(0, 1.327, .111), Vector3(.519, .552, .461), tone, tilt)
	arc(
		Vector3(-.33, 1.702, .371), Vector3(.0, .953, .874), Vector3(.339, 1.693, .342), .029, BRASS
	)
	oval(Vector3(0, 1.321, .59), Vector3(.068, .077, .047), INLAY)
	return finish()


func patron() -> Mesh:
	box(Vector3.ZERO, Vector3(.63, .537, .58), PATINA, .116)
	box(Vector3(0, .0, .239), Vector3(.612, .264, .216), JET)
	box(Vector3(0, .021, .35), Vector3(.419, .067, .028), LANTERN, .01)
	drum(Vector3(0, .213, 0), .472, .053, WOOD)
	drum(Vector3(0, .31, 0), .321, .202, OXBLOOD)
	drum(Vector3(0, .267, 0), .332, .042, BRASS)
	tube(Vector3(.181, -.154, .271), Vector3(.263, -.231, .615), .036, BRASS)
	drum(Vector3(.28, -.225, .657), .074, .159, PLATE)
	drum(Vector3(.28, -.149, .657), .06, .034, LILAC)
	return finish()


func pipe() -> Mesh:
	drum(Vector3(0, .164, 0), .263, .324, PLATE)
	oval(Vector3(0, .452, 0), Vector3(.242, .296, .242), LILAC)
	for i: int in 6:
		var d := Vector3.BACK.rotated(Vector3.UP, TAU * i / 6.)
		arc(
			d * .091 + Vector3.UP * .232,
			d * .451 + Vector3.UP * .491,
			d * .062 + Vector3.UP * .738,
			.021,
			INLAY
		)
	drum(Vector3(0, .818, 0), .072, .454, INLAY)
	drum(Vector3(0, 1.057, 0), .152, .136, LEATHER)
	drum(Vector3(0, 1.119, 0), .127, .042, LILAC)
	arc(Vector3(.0, .743, 0.), Vector3(.712, .792, .409), Vector3(.537, 1.294, .456), .037, JET)
	return finish()
