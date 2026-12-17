class_name MailResort
extends RefCounted
## Setback hotels and scalloped concert halls on the boulevard. Each
## roof and awning has a solid dark soffit behind its rim of light.

const NIGHT := Color("242035")
const CORAL := Color("db4374")
const COPPER := Color("bd8554")
const GLOW := Color("fdb27f")
const PEACH := Color("f46b83")
const JADE := Color("49d5db")


func terrace(pane: MailMetal, trim: MailMetal) -> void:
	for i: int in 4:
		var p := Vector3.UP * (15. + i * 31.)
		var w := Vector3(46. - 3. * i, 31.8, 54. - 3. * i)
		pane.box(p, w, MailTower.DECO, 4.)
		var top := p + Vector3.UP * 15.
		trim.box(top, Vector3(w.x + 2.3, 2.7, w.z + 2.3), NIGHT, 4.)
		trim.box(top, Vector3(w.x + 2.46, .328, w.z + 2.46), GLOW, 4.)
		trim.box(top + Vector3.UP * 1.268, Vector3(w.x + 2.55, .286, w.z + 2.55), COPPER, 4.)
		for s: float in [-1., 1.]:
			var axis := p + Vector3.RIGHT * s * 9.
			trim.cuboid(axis, Vector3(1., 30., w.z + 1.), NIGHT)
			trim.cuboid(axis + Vector3.UP * 4., Vector3(.279, 19., w.z + 1.153), COPPER)
			var lamp := top + Vector3(s * (w.x * .5 + 1.17), -.964, 0.)
			trim.cuboid(lamp, Vector3(.267, .312, w.z - 7.5), CORAL)
	_crown(pane, trim)
	_colonnade(trim)


func _crown(pane: MailMetal, trim: MailMetal) -> void:
	pane.box(Vector3.UP * 128., Vector3(26., 10., 32.), MailTower.DECO, 5.)
	for i: int in 3:
		var at := Vector3.UP * (126.3 + i * 3.48)
		trim.box(at, Vector3(34. - i * 3., 1.376, 39. - i * 3.), NIGHT, 5.)
		trim.box(at, Vector3(34.15 - i * 3., .289, 39.15 - i * 3.), CORAL, 5.)
	trim.drum(Vector3.UP * 136., 7., 6., trim.TIRES)
	trim.drum(Vector3.UP * 138.6, 7.36, .391, CORAL)
	for side: int in [-1, 1]:
		var antenna := Vector3(side * 4., 145., -4.)
		trim.cuboid(antenna, Vector3(.427, 17., .489), trim.SLATE)
		trim.cuboid(antenna + Vector3.UP * 8.626, Vector3(.671, .731, .719), MailTower.DIODE)


func _colonnade(trim: MailMetal) -> void:
	for side: int in [-1, 1]:
		for i: int in 7:
			var p := Vector3(side * 23., 15., -16.5 + 5.5 * i)
			trim.cuboid(p, Vector3(1.37, 30., 1.53), NIGHT)
			trim.cuboid(p + Vector3.RIGHT * .7 * side, Vector3(.116, 21., .312), GLOW)
			trim.cuboid(p + Vector3.UP * 12.61, Vector3(1.7, 1., 2.46), COPPER)


func opera(pane: MailMetal, trim: MailMetal) -> void:
	pane.drum(Vector3.UP * 62., 22., 126., MailTower.CORNER)
	pane.drum(Vector3.UP * 140., 16., 31., MailTower.CORNER)
	for i: int in 8:
		var p := Vector3.UP * (21. + i * 14.)
		trim.drum(p, 23., 1.74, NIGHT)
		trim.drum(p + Vector3.UP * .647, 23.2, .312, COPPER)
		if i % 3 == 2:
			trim.drum(p - Vector3.UP * .468, 23.21, .293, JADE)
	for j: int in 12:
		var axis := Basis(Vector3.UP, j * TAU / 12.)
		var edge := axis.z * 22.48
		trim.cuboid(edge + Vector3.UP * 64., Vector3(.689, 117., .987), NIGHT, axis)
		trim.cuboid(edge + Vector3.UP * 89. + axis.z * .51, Vector3(.184, 59., .271), COPPER, axis)
		_leaf(trim, axis, j)
	for k: int in 3:
		var roof := Vector3.UP * (155. + k * 3.41)
		trim.drum(roof, 17. - 4. * k, 3.717, NIGHT)
		trim.drum(roof, 17.1 - 4. * k, .443, JADE)
	trim.drum(Vector3.UP * 179., .643, 31., trim.SLATE)
	trim.drum(Vector3.UP * 195., .656, 1., MailTower.DIODE)


func _leaf(trim: MailMetal, axis: Basis, i: int) -> void:
	var rise := 143. + 4. * cos(i * PI * .5)
	var p := axis.z * 22.1 + Vector3.UP * 118.
	var q := axis.z * 24.61 + Vector3.UP * rise
	var a := p + axis.x * 5.311
	var b := p - axis.x * 5.311
	var k := axis.z * 16. + Vector3.UP * 128.
	var peak := axis.x * .417
	trim.quad(a, b, q - peak, q + peak, NIGHT)
	trim.quad(k + axis.x * 4., k - axis.x * 4., q - peak, q + peak, trim.SLATE)
	trim.girder(a, q, .682, COPPER)
	trim.girder(b, q, .682, COPPER)
	trim.girder(p, q, .217, PEACH)
	trim.cuboid(q, Vector3(.72, .76, .669), GLOW, axis)
