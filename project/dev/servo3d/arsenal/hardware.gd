class_name ServoHardware3D
extends "res://dev/boss3d/examples/kiln_mesh.gd"
## Rigid assemblies share the suit's vertex-paint shader. The grip is the
## origin. Local +Z points down the bore, Y towards the front sight.
const CREAM := Color("ffeac4")
const BLUE := Color("0784b8")
const SKY := Color("63fcfc")
const BRASS := Color("fb942c")
const LINER := Color("0f1524")
const CHROME := Color("a6c1ca")
const CHERRY := Color("fd3525")
const GAS := Color("00b1c8")
const PISTOL_TIP := Vector3(0, .204, .792)
const MG_TIP := Vector3(0, .18, 1.358)
const SIDE_GRIP := Vector3(.462, .024, .158)
const DRUM := Vector3(0, -.141, .387)
const CELL := Vector3(0, -.197, -.049)
const EDGE := Vector3(0, .099, 2.24)


func frame(id: StringName) -> ArrayMesh:
	if id == &"sword":
		return ServoBlade3D.new().finish_sword(false)
	_grip()
	if id == &"machine_gun":
		_gun()
	else:
		_pistol()
	return finish()


func moving(id: StringName) -> ArrayMesh:
	if id == &"machine_gun":
		_barrels()
	elif id == &"pistol":
		_slide()
	else:
		return ServoBlade3D.new().finish_sword(true)
	return finish()


func _grip() -> void:
	var rake := Basis(Vector3.RIGHT, .29)
	box(Vector3(0, -.021, 0), Vector3(.158, .56, .148), LINER, .024, rake)
	box(Vector3(0, -.284, -.081), Vector3(.195, .072, .191), CHROME, .016, rake)
	box(Vector3(0, .021, .194), Vector3(.093, .036, .298), DARK)
	tube(Vector3(0, .03, .325), Vector3(0, .137, .343), .027, IRON)
	for i: int in 5:
		box(
			Vector3(0, -.27 + .067 * i, -.079 + .019 * i),
			Vector3(.169, .026, .153),
			INK,
			.012,
			rake
		)


func _pistol() -> void:
	box(Vector3(0, .151, .208), Vector3(.18, .151, .636), INK, .036)
	box(Vector3(0, .09, .439), Vector3(.151, .111, .331), CHERRY, .026)
	drum(Vector3(0, .083, .614), .057, .07, LINER, FACE)
	drum(Vector3(0, .083, .651), .033, .013, SKY, FACE)
	drum(Vector3(0, .204, .563), .078, .459, IRON, FACE)
	for i: int in 3:
		var ring: Color = LINER if i != 1 else BRASS
		drum(Vector3(0, .204, .697 + .036 * i), .096, .036, ring, FACE)
	drum(PISTOL_TIP, .061, .012, LINER, FACE)
	for side: float in [-1., 1.]:
		var p := Vector3(side * .096, .134, -.036)
		drum(p, .082, .026, CHROME, AXLE)
		drum(p * Vector3(1.16, 1, 1), .061, .026, DARK, AXLE)
		drum(p * Vector3(1.37, 1, 1), .035, .012, GOLD, AXLE)


func _slide() -> void:
	box(Vector3(0, .267, .233), Vector3(.222, .189, .785), CHERRY, .055)
	box(Vector3(0, .36, .225), Vector3(.129, .025, .584), CREAM, .013)
	box(Vector3(0, .39, .518), Vector3(.026, .05, .066), GLOW, .009)
	box(Vector3(0, .376, -.093), Vector3(.178, .065, .067), LINER, .009)
	for side: float in [-1., 1.]:
		box(Vector3(side * .062, .401, -.131), Vector3(.022, .021, .014), SKY, .003)
		box(Vector3(side * .114, .254, .214), Vector3(.015, .133, .322), CREAM, .013)
		box(Vector3(side * .119, .248, .18), Vector3(.017, .077, .221), INK, .009)
		for i: int in 3:
			box(Vector3(side * .128, .249, .119 + i * .059), Vector3(.013, .05, .035), GOLD)
			var b := Basis(Vector3.RIGHT, -.41)
			box(
				Vector3(side * .111, .259, .419 + .058 * i),
				Vector3(.024, .135, .026),
				DARK,
				.003,
				b
			)


func _support() -> void:
	var p := SIDE_GRIP
	var top := p + Vector3.UP * .229
	box(top - Vector3.RIGHT * .16, Vector3(.442, .091, .164), BLUE, .035)
	box(top - Vector3.RIGHT * .144, Vector3(.22, .102, .093), DARK, .014)
	drum(top + Vector3.UP * .045, .059, .037, CHROME)
	drum(p, .066, .457, LINER)
	for i: int in 6:
		drum(p + Vector3.UP * (.067 * i - .168), .073, .021, INK)
	for side: float in [-1., 1.]:
		drum(p + Vector3.UP * .206 * side, .094, .046, GOLD)


func _gun() -> void:
	_support()
	box(Vector3(0, .174, .14), Vector3(.301, .284, .822), BLUE, .046)
	box(Vector3(0, .289, .199), Vector3(.265, .101, .603), LINER, .021)
	box(Vector3(0, .368, .099), Vector3(.173, .063, .389), IRON, .014)
	box(Vector3(0, .417, .135), Vector3(.12, .066, .23), DARK, .02)
	box(Vector3(0, .418, .016), Vector3(.073, .037, .014), SKY)
	drum(Vector3(0, .18, .52), .183, .163, CHROME, FACE)
	drum(Vector3(0, .18, .603), .164, .058, DARK, FACE)
	box(Vector3(0, .151, -.365), Vector3(.202, .177, .238), DARK, .032)
	box(Vector3(0, .102, -.508), Vector3(.192, .287, .149), CREAM, .035)
	for side: float in [-1., 1.]:
		box(Vector3(.15 * side, .181, .22), Vector3(.032, .175, .332), LINER)
		box(Vector3(.174 * side, .179, .214), Vector3(.016, .09, .244), GAS)
		for i: int in 6:
			var b := Basis(Vector3.RIGHT, .34)
			box(
				Vector3(.186 * side, .175, .101 + .047 * i),
				Vector3(.016, .142, .021),
				CHROME,
				.003,
				b
			)
		box(Vector3(.156 * side, .181, -.107), Vector3(.029, .188, .107), CREAM)
		drum(Vector3(.175 * side, .188, -.111), .046, .028, LINER, AXLE)
		drum(Vector3(.19 * side, .188, -.111), .026, .028, BRASS, AXLE)


func feed(id: StringName) -> ArrayMesh:
	if id == &"machine_gun":
		_drum()
	else:
		var b := Basis(Vector3.RIGHT, .29)
		box(Vector3.ZERO, Vector3(.158, .56, .14), LINER, .013, b)
		box(Vector3(0, -.151, -.045), Vector3(.189, .179, .172), CHERRY, .017, b)
		box(Vector3(0, -.252, -.075), Vector3(.196, .049, .172), CHROME, .007, b)
		for i: int in 4:
			var p := b * Vector3(0., -.032 + .068 * i, 0.)
			drum(p, .031, .2, BRASS, FACE)
	return finish()


func _drum() -> void:
	var p := Vector3.ZERO
	drum(p, .213, .392, LINER, AXLE)
	for side: float in [-1., 1.]:
		drum(p + Vector3.RIGHT * .201 * side, .216, .041, BRASS, AXLE)
		drum(p + Vector3.RIGHT * .226 * side, .163, .019, DARK, AXLE)
		drum(p + Vector3.RIGHT * .24 * side, .105, .023, BLUE, AXLE)
		drum(p + Vector3.RIGHT * .25 * side, .047, .029, GLOW, AXLE)
		var start := Vector3(side * .135, .107, .043)
		tube(start, start + Vector3(side * .12, .16, .12), .04, CHROME)
	for i: int in 8:
		var turn := Basis(Vector3.RIGHT, 1.72 + i * .32)
		var v: Vector3 = turn * Vector3.UP * .207
		box(p + v, Vector3(.372, .019, .042), IRON, .007, turn)


func _barrels() -> void:
	for i: int in 4:
		var p := Basis(Vector3.BACK, i * PI * .5) * Vector3.UP * .101
		drum(p + Vector3.BACK * .32, .05, .8, IRON, FACE)
		drum(p + Vector3.BACK * .669, .064, .125, LINER, FACE)
		drum(p + Vector3.BACK * .74, .053, .021, CHROME, FACE)
		drum(p + Vector3.BACK * .752, .036, .012, LINER, FACE)
	for z: float in [.19, .539]:
		drum(Vector3.BACK * z, .175, .127, DARK, FACE)
		drum(Vector3.BACK * (z + .028), .18, .047, BRASS, FACE)
	drum(Vector3(0, 0, .24), .064, .69, LINER, FACE)


func parcel() -> ArrayMesh:
	drum(Vector3.ZERO, .491, .168, LINER)
	drum(Vector3.ZERO, .517, .078, CHERRY)
	for side: float in [-1., 1.]:
		var p := Vector3.UP * .096 * side
		drum(p, .375, .047, BRASS)
		drum(p, .233, .061, LINER)
		drum(p, .121, .113, GLOW)
	for i: int in 8:
		var b := Basis(Vector3.UP, TAU * i / 8.)
		var p: Vector3 = b * Vector3.BACK * .487
		box(p, Vector3(.26, .16, .17), FIRE, .024, b)
		box(p * 1.173, Vector3(.183, .092, .032), GLOW, .014, b)
	return finish()
