extends Node3D
## A suspended line crosses the chase six times. The glider and tram poses depend
## on race distance, so retry, pause and reference captures keep the same framing.
const IVORY := Color("fbebd2")
const NAVY := Color("344264")
const BLUE := Color("125685")
const SEA := Color("2198cc")
const STEEL := Color("95c8e8")
const SAFETY := Color("ff9f17")
const GREEN := Color("2aeecc")

var _aircraft: Array[MeshInstance3D] = []
var _trams: Array[MeshInstance3D] = []
var _line: Array[float] = [83., 430., 772., 1432., 1855., 2219., 2676.]
var _field: Array[float] = [9., 348., 632., 917., 1248., 1644., 2026., 2394., 2709.]


func build(path: ExitRoad04, coat: ShaderMaterial) -> void:
	var model: Mesh = _flyer()
	_apron(model, coat)
	var rail: Mesh = _rail()
	var tram: Mesh = _carriage()
	for s: float in _line:
		var frame := Node3D.new()
		add_child(frame)
		frame.position = path.point(s) + Vector3.UP * (13.9 if ExitRoad04.split(s) else 9.)
		frame.rotation.y = -path.heading(s) * (.32 if s < 100. else .59)
		var arch := ExitCast04.mount(frame, rail, coat)
		arch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var active := ExitCast04.mount(frame, tram, coat)
		_trams.append(active)
	for s: float in _field:
		var mount := Node3D.new()
		add_child(mount)
		mount.position = path.point(s) + Vector3.UP * (23.86 if s < 20. else 31.6)
		mount.rotation.y = -path.heading(s)
		var plane := ExitCast04.mount(mount, model, coat)
		plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_aircraft.append(plane)


func sync(chase: ExitChase04) -> void:
	for i: int in _line.size():
		var train: MeshInstance3D = _trams[i]
		var ahead: float = _line[i] - chase.s
		train.position = Vector3(
			sin(i * 2.) * 21. + ahead * .444 - (65. if i == 0 else 34.), 1.62, 0.
		)
		train.visible = ahead > -95. and ahead < 221.
	for i: int in _field.size():
		var plane: MeshInstance3D = _aircraft[i]
		var ahead: float = _field[i] - chase.s
		var dir: float = 1. if i % 2 == 0 else -1.
		plane.visible = absf(ahead) < 225.
		var shift: float = -17.5 if i == 0 else 56.
		plane.position = Vector3(
			(shift + ahead * .793) * dir, 6. + ahead * .067, -101. - ahead * .32
		)
		plane.rotation = Vector3(-.053, 1.96 * dir, (sin(ahead * .025 + i) * .218 - .11) * dir)


func _rail() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3.ZERO, Vector3(244., .932, 5.25), IVORY, .118)
	a.box(Vector3(0, -.66, 0), Vector3(244., .44, 4.78), NAVY, .14)
	for side: int in [-1, 1]:
		a.box(Vector3(0, .345, 2.638 * side), Vector3(244., .152, .138), BLUE)
		a.box(Vector3(0, .976, 2.396 * side), Vector3(244., .319, .153), SEA)
		a.box(Vector3(0, 1.264, 2.395 * side), Vector3(244., .135, .112), STEEL)
		a.box(Vector3(0, 3.151, 1.986 * side), Vector3(244., .139, .145), STEEL)
	a.box(Vector3(0, 4.054, 0), Vector3(244., .176, 1.684), STEEL, .065)
	for k: int in range(-120, 121, 6):
		var x: float = float(k)
		for y: int in [-1, 1]:
			var foot := Vector3(x, .334, 2.409 * y)
			var elbow := Vector3(x, 2.683, 2.276 * y)
			var top := Vector3(x, 4.029, .844 * y)
			a.tube(foot, elbow, .086, IVORY)
			a.tube(elbow, top, .088, IVORY)
		if k % 54 == 0 and k != 0:
			a.box(Vector3(x, -18.68, 0), Vector3(2.45, 35.8, 3.061), IVORY, .171)
			a.box(Vector3(x, -1.69, 0), Vector3(3.21, 1.84, 4.41), STEEL)
			a.box(Vector3(x, -3.756, 0), Vector3(2.767, 2.422, 3.403), NAVY, .19)
			a.box(Vector3(x, -5.22, 0), Vector3(2.654, .54, 3.24), SAFETY, .12)
			a.box(Vector3(x, -11.31, 0), Vector3(2.621, .33, 3.184), STEEL, .1)
	return a.finish()


func _carriage() -> Mesh:
	var a := ExitCast04.new()
	for i: int in range(-1, 2):
		var p := Vector3(i * 9.3, 0., 0.)
		a.box(p, Vector3(9.12, 2.223, 2.31), IVORY, .35)
		a.box(p + Vector3.UP * .184, Vector3(8.82, 1.08, 2.42), BLUE, .312)
		a.box(p + Vector3.DOWN * .459, Vector3(9.2, .212, 2.424), GREEN, .151)
		for j: int in range(-3, 4):
			a.box(p + Vector3(j * 1.206, .16, 0), Vector3(.138, 1.174, 2.45), NAVY)
	a.box(
		Vector3(-14.223, 0, 0), Vector3(1.828, 1.819, 2.181), IVORY, .45, Basis(Vector3.BACK, .39)
	)
	a.box(
		Vector3(-14.239, .437, 0), Vector3(1.628, 1.036, 2.265), BLUE, .45, Basis(Vector3.BACK, .39)
	)
	return a.finish()


func _flyer() -> Mesh:
	var a := ExitCast04.new()
	a.drum(Vector3.ZERO, 1.806, 17.1, IVORY, ExitCast04.FACE)
	for i: int in 6:
		var p := Vector3(0, -.035 * i, -8.56 - .55 * i)
		a.drum(p, sqrt(1. - pow(i / 6., 2.)) * 1.743, .684, IVORY, ExitCast04.FACE)
		a.drum(Vector3(0, .12 * i, -p.z), 1.69 - i * .176, .697, IVORY, ExitCast04.FACE)
	a.box(
		Vector3(0, .705, -9.489), Vector3(3.231, .709, 1.61), BLUE, .4, Basis(Vector3.RIGHT, -.21)
	)
	a.box(
		Vector3(0, 2.238, 9.52), Vector3(.51, 6.53, 3.44), SAFETY, .19, Basis(Vector3.RIGHT, .403)
	)
	a.box(Vector3(0, 3.512, 9.35), Vector3(.55, 1.13, 2.84), IVORY, .12, Basis(Vector3.RIGHT, .796))
	for i: int in [-1, 1]:
		_wing(a, i)
	return a.finish()


func _wing(a: ExitCast04, side: int) -> void:
	var axis := Basis(Vector3.UP, -.353 * side) * Basis(Vector3.BACK, .121 * side)
	a.box(Vector3(6.036 * side, .312, .8), Vector3(10.98, .49, 3.46), IVORY, .186, axis)
	a.box(Vector3(10.89 * side, .961, 2.608), Vector3(1.187, .609, 3.47), SAFETY, .187, axis)
	a.box(Vector3(2.94 * side, 1.06, 9.161), Vector3(5.5, .329, 1.614), IVORY, .135, axis)
	var p := Vector3(4.385 * side, -.805, -1.553)
	a.drum(p, 1.003, 3.225, BLUE, ExitCast04.FACE)
	a.drum(p + Vector3.FORWARD * 1.634, .981, .29, IVORY, ExitCast04.FACE)
	a.drum(p + Vector3.FORWARD * 1.772, .757, .216, NAVY, ExitCast04.FACE)
	a.box(Vector3(1.59 * side, -.532, -.35), Vector3(.243, .18, 17.47), SAFETY)
	for i: int in range(-6, 8):
		a.box(Vector3(1.775 * side, .254, i * 1.018), Vector3(.126, .377, .511), BLUE, .049)


func _apron(plane: Mesh, coat: Material) -> void:
	var terminal := preload("res://dev/field/exit/terminal.gd").new()
	var deck := ExitCast04.mount(self, terminal.apron(), coat)
	deck.position = Vector3(163., 9.16, -251.)
	var parked := ExitCast04.mount(deck, plane, coat)
	parked.rotation.y = 1.42
	parked.position = Vector3(3.2, 2.52, 0.)
	parked.scale *= 1.24
	var tower := ExitCast04.mount(deck, terminal.tower(), coat)
	tower.position = Vector3(-32., 0, -8.)
	tower.scale *= .91
	var hangar := ExitCast04.mount(deck, terminal.terminal(), coat)
	hangar.position = Vector3(26., .0, -7.12)
	hangar.scale *= .779
