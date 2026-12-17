extends "res://dev/field/exit/loft.gd"
## Curved shoulder line, recessed glass and cut wheel arches. Cross sections
## are in metres with aft along positive Z and the origin on the tarmac.
const BLACK := Color("100f18")
const RED := Color("ff1a11")
const PLATE := Color("ece3c8")
const TRIM := Color("a8a6a8")
const GLASS := Color("141c2c")
const SEAL := Color("191b23")
const STRIPE := Color("322129")
const BACK_WHEEL := 1.71
const FRONT_WHEEL := -1.4
const BOW := -2.498
const STERN := 2.497
const STEPS := 62
var driver: bool
var finish_color: Color
var low_roof: float


func press(hue: Color, hero: bool) -> void:
	driver = hero
	finish_color = hue
	low_roof = 0. if hero else .079
	coat(Finish.ENAMEL)
	box(Vector3(0, .622, .017), Vector3(2.093, .762, 4.811), SEAL, .189)
	coat(Finish.LIVERY)
	_deck()
	for side: int in [-1, 1]:
		coat(Finish.LIVERY)
		_side(side)
		for wheel: float in [FRONT_WHEEL, BACK_WHEEL]:
			_arch(side, wheel)
		_face(side)
	_roof()
	for dir: int in [-1, 1]:
		_side_window(dir)


func waist(z: float) -> float:
	var rear: float = exp(-pow(absf(z - BACK_WHEEL) / .729, 2.))
	var front: float = exp(-pow(absf(z - FRONT_WHEEL) / .79, 2.))
	return 1.297 + rear * .321 + front * .177


func deck_y(x: float, z: float) -> float:
	var r: float = absf(x) / waist(z)
	var hump: float = exp(-pow(absf(z - BACK_WHEEL) / .792, 2.))
	var boot: float = smoothstep(2.19, 2.497, z)
	var bonnet: float = smoothstep(1.47, 2.5, -z)
	var cowl: float = smoothstep(.47, .91, r)
	var plane: float = 1.179 + .022 * z - .067 * boot - .121 * bonnet
	return plane + cowl * (.089 + .163 * hump) - .064 * pow(r, 10.)


func _deck() -> void:
	var rows: Array[PackedVector3Array] = []
	for i: int in STEPS + 1:
		var z: float = lerpf(STERN, BOW, float(i) / STEPS)
		var row := PackedVector3Array()
		for j: int in range(-16, 17):
			var x: float = waist(z) * j / 16.
			var depth: float = (
				z * (1. - .049 * pow(absf(j / 16.), 6.) * smoothstep(2., 2.46, absf(z)))
			)
			@warning_ignore("return_value_discarded")
			row.append(Vector3(x, deck_y(x, z), depth))
		rows.append(row)
	skin(rows, finish_color)


func _side(side: int) -> void:
	var rows: Array[PackedVector3Array] = []
	for i: int in STEPS + 1:
		var z: float = lerpf(BOW, STERN, float(i) / STEPS)
		var w: float = waist(z)
		var rail: float = _opening(z)
		var top: float = deck_y(w, z)
		var depth: float = z * (1. - .049 * smoothstep(2., 2.46, absf(z)))
		var row := PackedVector3Array()
		for f: Vector2 in [
			Vector2(-.12, 0.),
			Vector2(-.083, .18),
			Vector2(.031, .756),
			Vector2(.04, .895),
			Vector2(0., 1.)
		]:
			@warning_ignore("return_value_discarded")
			row.append(Vector3(side * (w + f.x), lerpf(rail, top, f.y), depth))
		rows.append(row)
	skin(rows, finish_color, false, side < 0)


func _opening(z: float) -> float:
	var near_rear: bool = z > .0
	var axle: float = BACK_WHEEL if near_rear else FRONT_WHEEL
	var radius: float = .703 if near_rear else .578
	var center: float = .63 if near_rear else .467
	var d: float = absf(z - axle)
	if d >= radius:
		return .375
	return center + sqrt(maxf(0., radius * radius - d * d))


func _arch(side: int, axle: float) -> void:
	var lip := PackedVector3Array()
	var rows: Array[PackedVector3Array] = []
	for j: int in 22:
		var a: float = lerpf(-.156, PI + .156, j / 21.)
		var d: float = .71 if axle > 0 else .592
		var z: float = axle + d * cos(a)
		var y: float = (.63 if axle > 0 else .467) + d * sin(a)
		var edge := Vector3((waist(z) + .017) * side, y, z)
		@warning_ignore("return_value_discarded")
		lip.append(edge)
		rows.append(PackedVector3Array([edge, Vector3(side * .99, y, z)]))
	coat(Finish.RUBBER)
	skin(rows, BLACK, false, side < 0)
	pipe(lip, .047, SEAL, 8)
	coat(Finish.CHROME)
	pipe(lip, .052, IRON, 9)


func _face(dir: int) -> void:
	var rows: Array[PackedVector3Array] = []
	var z: float = STERN if dir > 0 else BOW
	var w: float = waist(z)
	for i: int in range(-16, 17):
		var x: float = w * i / 16.
		var depth: float = z * (1. - .049 * pow(absf(i / 16.), 6.))
		var y: float = deck_y(x, z)
		var row := PackedVector3Array()
		for v: Vector3 in [
			Vector3(.874, .365, -.121),
			Vector3(.945, .61, -.072),
			Vector3(.997, .99, -.036),
			Vector3(1., y - .068, -.006),
			Vector3(1., y, 0.)
		]:
			@warning_ignore("return_value_discarded")
			row.append(Vector3(v.x * x, v.y, depth + dir * v.z))
		rows.append(row)
	coat(Finish.LIVERY)
	skin(rows, finish_color, false, dir > 0)


func cabin(z: float) -> float:
	var rear: float = smoothstep(.274, 1.608, z)
	var front: float = smoothstep(.691, 1.515, -z)
	return 1.774 - low_roof - (.574 - low_roof) * rear - (.653 - low_roof) * front


func cabin_width(z: float) -> float:
	return 1.003 + .178 * smoothstep(.435, 1.576, absf(z)) - .043 * z


func _roof() -> void:
	var rows: Array[PackedVector3Array] = []
	var kind: int = -1
	for i: int in 37:
		var z: float = lerpf(1.681, -1.578, i / 36.)
		var row := PackedVector3Array()
		for j: int in range(-10, 11):
			var u: float = j * .1
			var y: float = cabin(z) - .066 * u * u - .049 * pow(absf(u), 10.)
			@warning_ignore("return_value_discarded")
			row.append(Vector3(cabin_width(z) * u, y, z))
		var layer: int = 0 if z < .438 and z > -.807 else 1
		rows.append(row)
		if (layer != kind and i > 0) or i == 36:
			coat(Finish.LIVERY if not kind else Finish.GLASS)
			skin(rows, finish_color if not kind else GLASS)
			rows = [row]
		kind = layer


func _side_window(side: int) -> void:
	var rows: Array[PackedVector3Array] = []
	var rim := PackedVector3Array()
	var seam := PackedVector3Array()
	for i: int in 28:
		var z: float = lerpf(-1.594, 1.634, i / 27.)
		var top := Vector3(side * cabin_width(z), cabin(z) - .115, z)
		var sill := Vector3(side * (1.243 - .037 * z), deck_y(1.22, z) - .051, z)
		rows.append(PackedVector3Array([sill, top]))
		@warning_ignore("return_value_discarded")
		rim.append(top)
		@warning_ignore("return_value_discarded")
		seam.append(sill + Vector3.UP * .068)
	coat(Finish.GLASS)
	skin(rows, GLASS, false, side < 0)
	coat(Finish.ENAMEL)
	pipe(rim, .051, SEAL)
	pipe(seam, .042, SEAL)
	coat(Finish.CHROME)
	pipe(rim, .033, TRIM)
	pipe(seam, .027, TRIM)
	for j: int in [4, 14, 20, 21, 22, 23]:
		var radius: float = .051 if j < 20 else .083
		tube(rows[j][0], rows[j][1], radius, TRIM if j < 20 else finish_color)
