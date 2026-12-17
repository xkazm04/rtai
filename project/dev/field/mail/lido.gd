extends RefCounted
## The fan bridge. One slim lace truss carries the streetcar, a separate
## stair arch carries foot traffic between the two elevated garden hotels.

const Galleria := preload("galleria.gd")
const GOLD := Color("fbad58")
const CHROME := Color("a48674")
const INK := Color("1f1633")
const TIN := Color("715266")
const RED := Color("fe3987")
const PEARL := Color("ffdda2")
const METRO := [548., 3158., 6218., 8716.]
const SPAN := 45.4
const TRACK := 39.
const BAYS := 14
var _glass := Galleria.new()
var _trim := MailMetal.new()
var _windows := MailMetal.new()
var _streetcars: Array[Node3D] = []


func build(
	host: Node3D, block: MailBlock, steel: ShaderMaterial, media: Array[ShaderMaterial]
) -> void:
	var model := arcade(steel, media[0], media[1])
	for along: float in [315., 2906., 6482., 9635.]:
		block.add(model, Vector3.FORWARD * along)
	var rails := railway(steel)
	var car := MailCourse.express()
	for m: float in METRO:
		var at := Vector3(0., TRACK, -m)
		block.add(rails, at)
		var tram := MailMetal.mount(host, car, steel)
		tram.scale = Vector3(1.162, 1.324, 1.181)
		_streetcars.append(tram)


func update(t: float, z: float) -> void:
	for i: int in METRO.size():
		var m: float = METRO[i]
		var car := _streetcars[i]
		var dir := 1. if i % 2 == 0 else -1.
		var along := fposmod((t - (m - 165.) / 90.) * 31.7 + 123., 270.) - 135.
		car.position = Vector3(along * dir, TRACK + .64, -m)
		car.visible = absf(z + m) < 697.


func arcade(steel: ShaderMaterial, windows: ShaderMaterial, lights: ShaderMaterial) -> ArrayMesh:
	_ceiling()
	_fan()
	for side: int in [-1, 1]:
		_landing(side)
	var skin := MailBlock.layer(_windows, windows)
	var hall := MailBlock.layer(_glass, lights, skin)
	return MailBlock.layer(_trim, steel, hall)


func _arch(x: float, z: float) -> Vector3:
	var t := x / SPAN
	return Vector3(x, 47.6 - 10.83 * t * t, z)


func _ceiling() -> void:
	_trim.cuboid(Vector3.UP * 48.8, Vector3(105., 1.8, 12.), TIN)
	_trim.cuboid(Vector3.UP * 58.2, Vector3(105., 1.3, 10.7), INK)
	_glass.glazing(
		Vector3(0., 53.55, 5.),
		Vector3.RIGHT * SPAN * 2.,
		7.8,
		Rect2(0., 0., BAYS, 1.),
		Color("ffc5d4")
	)
	for i: int in BAYS + 1:
		var a := lerpf(-SPAN, SPAN, float(i) / BAYS)
		var beam := Vector3(a, 53.6, 5.61)
		_trim.cuboid(beam, Vector3(.783, 9.84, 1.42), INK)
		_trim.cuboid(beam + Vector3.BACK * .831, Vector3(.287, 6.26, .29), CHROME)
		var pin := _arch(a, 5.3)
		_trim.girder(pin, Vector3(a, 49.2, pin.z), .613, TIN)
		_trim.cuboid(pin, Vector3(.811, .824, 11.84), TIN)
		if i == BAYS:
			break
		var b := a + 2. * SPAN / BAYS
		_trim.girder(pin, Vector3(b, 49., 5.3), .286, CHROME)
		for edge: float in [5.3, -5.3]:
			_trim.girder(_arch(a, edge), _arch(b, edge), 1.279, INK)
			var neon := Vector3(0., -.327, .685)
			_trim.girder(_arch(a, edge) + neon, _arch(b, edge) + neon, .269, RED)
			_trim.girder(
				_arch(a, edge) - Vector3.UP * .72, _arch(b, edge) - Vector3.UP * .72, .221, GOLD
			)
	for y: float in [48.74, 58.]:
		_trim.cuboid(Vector3(.0, y, 6.4), Vector3(SPAN * 2., .371, .481), GOLD)
		_trim.cuboid(Vector3(.0, y - .524, 6.42), Vector3(SPAN * 2., .133, .411), RED)


func _landing(side: int) -> void:
	var foot := Vector3(side * 51.4, .0, .0)
	_windows.box(foot, Vector3(14., 134., 19.), MailTower.DECO, 1.76)
	for i: int in 8:
		var p := foot + Vector3.UP * (i * 13.45 - 42.)
		_trim.box(p, Vector3(16., .81, 20.43), INK, 2.51)
		var hue := GOLD if i % 3 == 2 else CHROME
		_trim.box(p + Vector3.UP * .407, Vector3(16.1, .26, 20.48), hue, 2.52)
	for i: int in 3:
		var h := 75.84 - 6.71 * i
		var p := foot + Vector3(side * (i * 2.71 - 3.74), h - 63., 9.68)
		_trim.box(p, Vector3(2.91, 126., 3.37), TIN, .361)
		_trim.cuboid(p + Vector3.BACK * 1.726, Vector3(1.41, 126., .282), INK)
		_trim.cuboid(p + Vector3.BACK * 1.91, Vector3(.33, 121., .247), RED)
		_trim.cuboid(p + Vector3.UP * 63., Vector3(2.83, .924, 3.416), GOLD)
		var ridge := foot + Vector3(-side * 7., h - 62., i * 4.7 - 4.68)
		_trim.cuboid(ridge, Vector3(1.643, 123., 1.237), INK)
		_trim.cuboid(ridge - Vector3.RIGHT * side * .876, Vector3(.321, 122., .342), CHROME)


func _fan() -> void:
	var p := Vector3(0., 51., 7.4)
	_trim.drum(p, 8.86, 2.1, INK, _trim.FACE)
	_trim.drum(p + Vector3.BACK, 6.61, 1.57, CHROME, _trim.FACE)
	_trim.drum(p + Vector3.BACK * 1.7, 5.71, 1.33, INK, _trim.FACE)
	_trim.drum(p + Vector3.BACK * 2.3, 4.72, .84, RED, _trim.FACE)
	_trim.drum(p + Vector3.BACK * 2.8, 4.1, .71, INK, _trim.FACE)
	_trim.drum(p + Vector3.BACK * 3.16, 3.55, .74, GOLD, _trim.FACE)
	for i: int in range(-9, 10):
		var frame := Basis(Vector3.BACK, i * .168)
		var h := 10. + 2. * (absi(i) % 2) + 2. * (1. - absf(i * .11))
		var d := p + frame.y * h
		_trim.cuboid(d, Vector3(.824, 7.843, 1.365), TIN, frame)
		_trim.cuboid(d + Vector3.BACK * .789, Vector3(.341, 7.726, .312), PEARL, frame)
		_trim.cuboid(d + frame.y * 3.962, Vector3(.862, .774, 1.391), RED, frame)
	for i: int in 4:
		var d := p + Vector3(0., 1.4 - 1.076 * i, 3.54)
		_trim.cuboid(d, Vector3(11.9 - i * .681, .414, .17), INK)


static func railway(steel: ShaderMaterial) -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3.DOWN * .267, Vector3(210., 1.176, 6.33), INK)
	for side: float in [-1., 1.]:
		m.cuboid(Vector3(0., .462, 1.35 * side), Vector3(210., .361, .234), CHROME)
		m.cuboid(Vector3(0., -.37, 3.31 * side), Vector3(210., .481, .421), TIN)
		m.cuboid(Vector3(0., -.88, 3.41 * side), Vector3(210., .16, .271), RED)
		var p := Vector3(side * 48., -53.7, .0)
		m.cuboid(p, Vector3(2.91, 107.4, 6.), m.TIRES)
		m.girder(p + Vector3.UP * 48., Vector3.RIGHT * side * 37., 1.19, TIN)
		m.cuboid(p + Vector3.BACK * 3.1, Vector3(.531, 105., .37), RED)
	for i: int in range(-18, 19):
		var p := Vector3(i * 5.65, -1.13, .0)
		m.cuboid(p, Vector3(.56, 1.18, 7.66), TIN)
		m.cuboid(p + Vector3.BACK * 3.851, Vector3(.603, .55, .277), GOLD)
		m.girder(p, p + Vector3(2.82, -1.51, 0.), .274, INK)
		m.girder(p, p - Vector3(2.82, 1.51, 0.), .274, INK)
	m.cuboid(Vector3.DOWN * 2.64, Vector3(210., .418, 3.11), m.TIRES)
	_canopy(m)
	return MailBlock.layer(m, steel)


static func _canopy(m: MailMetal) -> void:
	# Leave the train visible between uprights. The two contact wires drop
	# under their own weight toward the centre of each span.
	for i: int in range(-6, 7):
		var p := Vector3(i * 14., .0, .0)
		var beam := p + Vector3.UP * 7.61
		for side: int in [-1, 1]:
			var foot := p + Vector3.BACK * 3.17 * side
			m.cuboid(foot + Vector3.UP * 3.63, Vector3(.481, 8.19, .544), INK)
			m.girder(foot + Vector3.UP * 4.77, beam, .318, TIN)
			m.cuboid(foot + Vector3.UP * 7.7, Vector3(.921, .893, 1.12), TIN)
			m.cuboid(foot + Vector3.UP * 8.28, Vector3(.718, .347, .671), GOLD)
		m.cuboid(beam, Vector3(.644, .44, 6.91), CHROME)
		m.cuboid(beam + Vector3.DOWN * .36, Vector3(1.63, .28, 1.33), PEARL)
		if i >= 6:
			continue
		var mid := beam + Vector3(7., -1.67, .0)
		m.girder(beam, mid, .18, TIN)
		m.girder(mid, beam + Vector3.RIGHT * 14., .18, TIN)
		m.cuboid(mid - Vector3.UP * .29, Vector3(14., .143, .223), CHROME)
		var girder := p + Vector3(7., -3.72, .0)
		m.cuboid(girder, Vector3(13.9, 1.35, 3.777), INK)
		m.cuboid(girder - Vector3.UP * .741, Vector3(12.37, .255, 2.273), TIN)
		for edge: int in [-1, 1]:
			var signboard := girder + Vector3.RIGHT * 4.74 * edge
			m.cuboid(signboard + Vector3.BACK * 2.03, Vector3(2.84, .47, .362), GOLD)
			m.cuboid(signboard + Vector3.BACK * 2.43, Vector3(1.09, .203, .691), PEARL)
