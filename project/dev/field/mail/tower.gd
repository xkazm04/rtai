class_name MailTower
extends RefCounted
## Sectioned high rises. Dark load-bearing steel is independent of the glazing.
## Each style has a different crown, street setback and illuminated silhouette.

enum Kind {OFFICES, CRESCENT, TERRACE, BEACON, MILL, STATION, DISTANT, ZIGGURAT, PINNACLE, ROTUNDA}

const GLASS := Color("24475e")
const CORNER := Color("237fb0")
const DECO := Color("ac4320")
const BRICK := Color("f71924")
const BLUE := Color("4cc6ff")
const ROSE := Color("ff498c")
const DIODE := Color("fe3132")
const METAL := Color("676d80")
const PEARL := Color("bdd7f2")
const LINER := Color("f9b575")
var pane := MailMetal.new()
var trim := MailMetal.new()


func build(kind: Kind, windows: ShaderMaterial, steel: ShaderMaterial) -> ArrayMesh:
	match kind:
		Kind.OFFICES:
			_square()
		Kind.CRESCENT:
			_oval()
		Kind.TERRACE:
			_terrace()
		Kind.BEACON:
			_beacon()
		Kind.MILL:
			_mill()
		Kind.STATION:
			_station()
		Kind.DISTANT:
			_outline()
		Kind.ZIGGURAT:
			_setback()
		Kind.PINNACLE:
			_summit()
		Kind.ROTUNDA:
			_rotunda()
	var core := MailBlock.layer(pane, windows)
	return MailBlock.layer(trim, steel, core)


func _square() -> void:
	pane.box(Vector3.UP * 83., Vector3(44., 168., 49.), GLASS, 2.163)
	pane.box(Vector3.UP * 167., Vector3(36., 24., 41.), GLASS, 1.)
	for z: float in [-21., -7., 7., 21.]:
		trim.cuboid(Vector3(0., 84., z), Vector3(45.8, 166., .52), METAL)
	for x: float in [-20., 20.]:
		trim.cuboid(Vector3(x, 83., .0), Vector3(1., 169., 49.6), trim.CARBON)
		trim.cuboid(Vector3(x, 92., 24.9), Vector3(.38, 147., .31), BLUE)
	for i: int in 6:
		var v := Vector3.UP * (27. * i + 21.)
		trim.box(v, Vector3(45.7, 1.65, 50.7), trim.TIRES, 2.)
		trim.box(v + Vector3.UP * .776, Vector3(45.8, .35, 50.8), METAL, 2.)
	trim.box(Vector3.UP * 179., Vector3(36.8, 1.26, 42.), BLUE, 1.)
	_spire(Vector3(12., 179., 5.), 31.)


func _oval() -> void:
	pane.drum(Vector3.UP * 68., 22., 138., CORNER)
	for i: int in 12:
		var p := Vector3.UP * (12. * i + 4.)
		trim.drum(p, 22.88, 1.11, trim.TIRES)
		trim.drum(p + Vector3.UP * .53, 22.93, .374, Color("95828c"))
		if i % 4 == 2:
			trim.drum(p - Vector3.UP * .623, 22.8, .27, trim.VIOLET)
	pane.drum(Vector3.UP * 138., 16., 13., CORNER)
	trim.drum(Vector3.UP * 144., 17., 1.18, trim.VIOLET)
	trim.drum(Vector3.UP * 146., 17., .46, Color("ff8fc4"))
	_spire(Vector3(3., 145., -9.), 18.)


func _terrace() -> void:
	for i: int in 4:
		var p := Vector3.UP * (15. + i * 31.)
		var w := Vector3(46. - 3. * i, 31.8, 54. - 3. * i)
		pane.box(p, w, DECO, 4.)
		var top := p + Vector3.UP * 15.
		trim.box(top, Vector3(w.x + 2.3, 2.7, w.z + 2.3), METAL, 4.)
		trim.box(top, Vector3(w.x + 2.46, .562, w.z + 2.46), LINER, 4.)
		for s: float in [-1., 1.]:
			trim.cuboid(p + Vector3.RIGHT * s * 9., Vector3(1., 30., w.z + 1.), METAL)
	for j: int in 4:
		var crown := Vector3.UP * (125. + j * 2.4)
		trim.box(crown, Vector3(34. - j * 2., .492, 39. - j * 2.), ROSE, 4.)


func _beacon() -> void:
	pane.box(Vector3.UP * 71., Vector3(39., 144., 48.), GLASS, 4.)
	pane.box(Vector3.UP * 133., Vector3(24., 110., 33.), DECO, 1.)
	for i: int in 3:
		var h := 189. - i * 24.
		for side: float in [-1., 1.]:
			var x := Vector3.RIGHT * (3.4 + i * 5.55) * side
			trim.box(x + Vector3.UP * h * .5, Vector3(1.71, h, 49.368), METAL, .34)
			trim.cuboid(x + Vector3(0., h - 46., 24.8), Vector3(.526, 93., .53), LINER)
			trim.cuboid(x + Vector3.UP * h, Vector3(1.49, .671, 48.87), LINER)
	_spire(Vector3.UP * 189., 45.)


func _mill() -> void:
	pane.cuboid(Vector3.UP * 34., Vector3(44., 70., 54.), BRICK)
	trim.cuboid(Vector3.UP * 69., Vector3(45., 2., 55.8), METAL)
	for s: float in [-1., 1.]:
		var d := Vector3.RIGHT * 18.84 * s
		trim.cuboid(d + Vector3.UP * 34., Vector3(2., 68., 55.), trim.TIRES)
		for j: int in 2:
			var p := Vector3(s * 22.4, 33., 20. - j * 32.)
			trim.cuboid(p, Vector3(1.953, 66., 1.464), METAL)
			trim.cuboid(p + Vector3.UP * 31., Vector3(2.07, .541, 1.594), LINER)
	for j: int in 4:
		var p := Vector3(0., 70., -19. + 13. * j)
		trim.cuboid(p, Vector3(42.4, 4., 7.), trim.SLATE, Basis(Vector3.RIGHT, .415))


func _station() -> void:
	pane.box(Vector3.UP * 41., Vector3(43., 84., 49.), GLASS, 6.)
	for i: int in 4:
		var y := 16. + i * 22.
		trim.box(Vector3.UP * y, Vector3(45., 3., 51.), trim.CARBON, 6.)
		trim.box(Vector3.UP * (y - 1.37), Vector3(45.2, .468, 51.2), BLUE, 6.)
		for side: float in [-1., 1.]:
			var p := Vector3(22.2 * side, y, -20.)
			var q := p + Vector3(0., .0, 40.)
			trim.girder(p, q - Vector3.UP * 21., 1.564, METAL)
			trim.girder(q, p - Vector3.UP * 21., 1.564, METAL)


func _outline() -> void:
	pane.cuboid(Vector3.UP * 89., Vector3(42., 178., 48.), GLASS)
	pane.cuboid(Vector3.UP * 181., Vector3(31., 11., 33.), GLASS)
	trim.cuboid(Vector3.UP * 177., Vector3(43., 1., 48.7), BLUE)
	_spire(Vector3.UP * 185., 28.)


func _setback() -> void:
	for i: int in 4:
		var y := 61. + i * 18.
		var size := Vector3(48. - i * 6., 24., 44. - i * 4.)
		pane.cuboid(Vector3.UP * (y - 7.), size, GLASS)
		size.y = 1.
		trim.cuboid(Vector3.UP * (y + 5.), size, METAL)
	pane.cuboid(Vector3.UP * 21., Vector3(49., 45., 45.), DECO)
	trim.cuboid(Vector3(4., 122., 7.), Vector3(14., 7., 8.), METAL)


func _summit() -> void:
	pane.box(Vector3.UP * 86., Vector3(38., 172., 41.), GLASS, 6.)
	pane.box(Vector3.UP * 149., Vector3(22., 106., 26.), GLASS, 3.)
	for side: int in [-1, 1]:
		var p := Vector3(9.43 * side, 169., 0.)
		trim.cuboid(p, Vector3(1., 66., 32.), METAL)
		trim.cuboid(p + Vector3.UP * 33., Vector3(1., .49, 32.), LINER)
		_spire(Vector3(5. * side, 201., 0.), 25. + side * 11.)
	trim.cuboid(Vector3.UP * 185., Vector3(2., 32., 27.), LINER)


func _rotunda() -> void:
	pane.drum(Vector3.UP * 71., 22., 144., CORNER)
	for i: int in 3:
		trim.drum(Vector3.UP * (142. - i * 5.), 22.7, 1.3, METAL)
	trim.drum(Vector3.UP * 147., 11., 9., trim.IRON)
	trim.drum(Vector3.UP * 152., 11.2, .5, ROSE)
	_spire(Vector3.UP * 151., 19.)


func _spire(p: Vector3, h: float) -> void:
	trim.cuboid(p + Vector3.UP * h * .5, Vector3(.884, h, .884), METAL)
	trim.cuboid(p + Vector3.UP * h * .29, Vector3(1.87, h * .58, 1.87), METAL)
	trim.cuboid(p + Vector3.UP * h, Vector3(.964, 1.267, .964), DIODE)
	for side: float in [-1., 1.]:
		trim.girder(p + Vector3.RIGHT * 4. * side, p + Vector3.UP * h * .61, .429, METAL)
