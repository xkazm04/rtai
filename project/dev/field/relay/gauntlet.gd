class_name RelayGauntlet02
extends "glove.gd"
## A worn ecru cuff wrapped around a dark, three-knuckle service glove.
## Armour sits outside the joint path so each digit folds around the tool.

const IVORY := Color("efd6af")
const GASKET := Color("181929")
const GRIP := Color("292b40")
const PADDING := Color("3c3b4e")
const BONE := Color("ffead0")
const SHOULDER := .111
const SPAN := .064
const HOOK := .051
const WIDTH := .044
const CUFF := .066


func palm() -> ArrayMesh:
	# Round clinched knuckles form a single silhouette against the handle.
	glove(
		[
			Vector4(-.036, .004, .004, .0),
			Vector4(-.025, .049, .041, .0),
			Vector4(-.004, .058, .047, .0),
			Vector4(.039, .068, .051, .0),
			Vector4(.075, .073, .046, .003),
			Vector4(.107, .07, .037, .008),
			Vector4(.122, .06, .026, .008),
			Vector4(.13, .004, .004, .01),
		],
		GRIP,
		.679
	)
	for index: int in 3:
		var root := Vector3(SHOULDER, WIDTH * (index - 1), .004)
		box(root, Vector3(.051, .045, .067), GASKET, .014)
		box(root + Vector3.BACK * .009, Vector3(.049, .044, .058), GRIP, .015)
		box(root + Vector3(-.007, .0, .018), Vector3(.033, .04, .052), PADDING, .009)
	# Wrist gimbal and leather piping are nested under the cuff.
	spindle(Vector3(0, 0, -.002), .047, .031, GASKET, AXLE)
	spindle(Vector3(-.003, .0, 0), .049, .015, GRIP, AXLE)
	_guard()
	_pad()
	return finish()


func _pad() -> void:
	var p := Vector3(.048, .0, -.044)
	box(p, Vector3(.068, .013, .073), GASKET, .014, FACE)
	box(p + Vector3.FORWARD * .006, Vector3(.055, .013, .068), PADDING, .009, FACE)
	for i: int in 4:
		var feature := p + Vector3(.019 - .013 * i, .0, -.012)
		box(feature, Vector3(.007, .004, .052), GASKET, .001, FACE)


func _guard() -> void:
	glove(
		[
			Vector4(-.002, .023, .001, .042),
			Vector4(.001, .047, .009, .042),
			Vector4(.012, .057, .014, .042),
			Vector4(.056, .064, .017, .042),
			Vector4(.086, .064, .012, .042),
			Vector4(.095, .059, .008, .041),
			Vector4(.098, .017, .001, .039),
		],
		GASKET,
		.683
	)
	glove(
		[
			Vector4(.002, .023, .001, .047),
			Vector4(.004, .044, .009, .047),
			Vector4(.013, .054, .012, .047),
			Vector4(.056, .061, .016, .047),
			Vector4(.085, .061, .012, .047),
			Vector4(.092, .058, .009, .047),
			Vector4(.095, .035, .001, .043),
		],
		IVORY,
		.566
	)
	for side: float in [-1., 1.]:
		stud(Vector3(.019, .032 * side, .059), .006, FACE)
		stud(Vector3(.078, .041 * side, .059), .006, FACE)
	var root := Vector3(.054, -.051, -.02)
	var rot := Basis(Vector3.RIGHT, -.65)
	box(root, Vector3(.072, .065, .072), GASKET, .021, rot)
	box(root + Vector3(.0, -.004, .003), Vector3(.069, .064, .073), GRIP, .022, rot)


func segment(length: float, outer: bool) -> ArrayMesh:
	var h := .03 if outer else .027
	var d := .0 if outer else -.011
	glove(
		[
			Vector4(-.021, .002, .002, .002),
			Vector4(-.014, .021, .025, .001),
			Vector4(.005, .022, h, .0),
			Vector4(length * .51, .023, h + .001, .001),
			Vector4(length * .88, .022, h, d * .5),
			Vector4(length, .019, h * .924, d),
			Vector4(length + .01, .016, .022, d * 1.2),
			Vector4(length + .016, .002, .002, d * 1.3),
		],
		GRIP,
		.631
	)
	drum(Vector3.ZERO, h * .873, .045, GASKET)
	drum(Vector3.ZERO, h * .579, .046, PADDING)
	stud(Vector3.DOWN * .023, .0076, Basis(Vector3.RIGHT, PI))
	if not outer:
		var tip := Vector3(length, 0, -.012)
		var rot := Basis(Vector3.UP, .789)
		box(tip, Vector3(.042, .039, .047), GRIP, .014, rot)
	return finish()


func splint() -> ArrayMesh:
	glove(
		[
			Vector4(.003, .008, .001, .026),
			Vector4(.006, .018, .008, .027),
			Vector4(.016, .02, .009, .027),
			Vector4(.054, .02, .009, .027),
			Vector4(.063, .017, .008, .027),
			Vector4(.067, .009, .001, .026)
		],
		IVORY,
		.618
	)
	for x: float in [.014, .055]:
		stud(Vector3(x, 0, .036), .0045, FACE)
	return finish()


func forearm() -> ArrayMesh:
	spindle(Vector3.DOWN * .125, .041, .266, GRIP)
	spindle(Vector3.DOWN * .019, .058, .047, GASKET)
	spindle(Vector3.DOWN * .14, .064, .162, GASKET)
	spindle(Vector3.DOWN * .086, .073, .021, GRIP)
	spindle(Vector3.DOWN * .056, .079, .031, MINT)
	spindle(Vector3.DOWN * .034, .08, .019, IVORY)
	spindle(Vector3.DOWN * .025, .078, .005, BONE)
	spindle(Vector3.DOWN * .019, .061, .01, GRIP)
	spindle(Vector3.DOWN * .005, .057, .008, GRIP)
	spindle(Vector3.DOWN * .076, .08, .012, PEWTER)
	spindle(Vector3.DOWN * .113, .068, .048, GRIP)
	spindle(Vector3.DOWN * .149, .071, .052, PADDING)
	spindle(Vector3.DOWN * .183, .074, .1, GASKET)
	for i: int in 10:
		var rot := Basis(Vector3.UP, i * TAU / 10.)
		stud(rot * Vector3(0, -.033, .079), .0038, rot * FACE)
		var p := rot * Vector3(.0, -.153, .069)
		if i % 2:
			box(p, Vector3(.065, .119, .02), IVORY, .011, rot)
			box(p + rot.z * .005, Vector3(.061, .115, .017), BONE, .009, rot)
			stud(p + rot * Vector3(0, .043, .014), .006, rot * FACE)
	return finish()


func upper() -> ArrayMesh:
	drum(Vector3.DOWN * .174, .049, .35, GRIP)
	drum(Vector3.DOWN * .169, .061, .273, IVORY)
	drum(Vector3.ZERO, .066, .118, GASKET, AXLE)
	drum(Vector3.ZERO, .057, .127, IVORY, AXLE)
	return finish()
