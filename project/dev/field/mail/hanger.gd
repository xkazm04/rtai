class_name MailHanger
extends RefCounted
## A suspended customs hatch. The violet lamp rail and winged mailmark
## distinguish this route in silhouette as well as color.

const PLUM := Color("642cad")
const LILAC := Color("f399ff")
const LAMP := Color("ffdef7")
var m := MailMetal.new()


func build() -> ArrayMesh:
	for side: float in [-1., 1.]:
		_truss(side)
		_wing(side)
	m.box(Vector3(0, 8.52, -.72), Vector3(6.7, 2.4, 1.9), m.CARBON, .32)
	m.box(Vector3(0, 8.52, .23), Vector3(6.14, 2., .44), PLUM, .192)
	for i: int in 3:
		var mid := Vector3(-1.72 + i * 1.72, 8.08, .48)
		m.stripe(mid, mid + Vector3(.68, .92, 0), Vector3.BACK, .36, LAMP)
		m.stripe(mid, mid + Vector3(-.68, .92, 0), Vector3.BACK, .36, LAMP)
	return m.finish()


func _truss(s: float) -> void:
	var a := Vector3(10.3 * s, 12.6, -.71)
	var b := Vector3(4.21 * s, 4.68, -.71)
	m.girder(a, b, 1.36, m.CARBON)
	m.girder(a + Vector3.BACK * .51, b + Vector3.BACK * .51, .64, LILAC)
	m.girder(a, Vector3(2.84 * s, 8.32, -.71), .61, m.SLATE)
	m.girder(a, Vector3(a.x, 16., a.z), 1.65, m.SLATE)
	m.box(a, Vector3(1.87, 3.8, 2.21), PLUM, .23)
	m.bolt(a + Vector3.BACK, .49)
	m.girder(b, Vector3(2.84 * s, 8.32, -.71), .63, m.CARBON)


func _wing(s: float) -> void:
	for i: int in 3:
		var r := Vector3((7.13 + i * .36) * s, i * 1.32 - 1.42, 0)
		var tip := r + Vector3((3.45 + i * 1.31) * s, .0, .0)
		m.girder(r, tip, 1.27, m.CARBON)
		m.girder(r + Vector3.BACK * .435, tip + Vector3.BACK * .435, .98, PLUM)
		m.girder(r + Vector3.BACK * .824, tip + Vector3.BACK * .824, .624, LILAC)
		m.cuboid(tip, Vector3(.42, .87, 2.13), LAMP)


func emblem() -> ArrayMesh:
	m.box(Vector3.ZERO, Vector3(3.53, 2.79, 1.41), m.CARBON, .332)
	m.box(Vector3(0, .0, .32), Vector3(3.21, 2.61, 1.064), PLUM, .35)
	m.box(Vector3(0, .16, .714), Vector3(2.83, 1.74, .61), m.CARBON, .269)
	m.box(Vector3(0., -.997, .886), Vector3(2.41, .138, .371), LILAC)
	for s: float in [-1., 1.]:
		m.drum(Vector3(s * 1.738, .02, .012), .621, .693, LILAC, m.AXLE)
		m.drum(Vector3(s * .619, .22, .961), .323, .38, m.LEMON, m.FACE)
		var p := Vector3(s * .675, 1.19, .06)
		m.tube(p, p + Vector3(s * .488, .941, 0), .146, m.TIRES)
		m.drum(p + Vector3(s * .488, .941, 0), .241, .38, LAMP, m.FACE)
	return m.finish()
