extends RefCounted
## Open casting floors in the industrial district. Each tipping cradle
## is locked about its trunnions. Slag moves through the spout and into
## the mould, while an overhead drive wheel turns on the near wall.

const NUMBERS: Array[int] = [29, 34]
const OFFSET := 84.
const TURN := .984
const OXIDE := Color("913822")
const HOT := Color("ff4817")
const SALMON := Color("ffa368")
const RED := Color("cd3431")
const ASH := Color("414553")
const BRASS := Color("ac8666")
const AXIS := Vector3(17.4, 17.76, 12.21)
const LIP := Vector3(-3.71, 13.63, 10.1)
var m := MailMetal.new()
var _windows := MailMetal.new()
var _line := preload("haul.gd").new()
var _heat := MailMetal.new()
var _glass := ShaderMaterial.new()
var _drive: Array[Node3D] = []


static func reserved(i: int, side: int) -> bool:
	return (side < 0 and i in [29, 30]) or (side > 0 and i in [34, 35])


static func position(index: int) -> Transform3D:
	var side := 1. if index else -1.
	var at := Vector3(side * OFFSET, .0, -61. * NUMBERS[index] - 42.)
	return Transform3D(Basis(Vector3.UP, -side * TURN), at)


func build(host: Node3D, block: MailBlock, steel: ShaderMaterial, windows: ShaderMaterial) -> void:
	_line.build(block, steel)
	var model := building(steel, windows)
	var motor := _gear()
	for i: int in NUMBERS.size():
		var pose := position(i)
		block.add(model, pose.origin, Vector3.ONE, pose.basis.get_euler().y)
		var rotor := MailMetal.mount(host, motor, steel, pose * AXIS)
		rotor.basis = pose.basis
		_drive.append(rotor)


func update(t: float) -> void:
	_line.update(t)
	_glass.set_shader_parameter(&"clock", t)
	for i: int in _drive.size():
		var sign_x := 1. if i else -1.
		_drive[i].basis = position(i).basis * Basis(Vector3.BACK, t * sign_x * .437)


func building(steel: ShaderMaterial, windows: ShaderMaterial) -> ArrayMesh:
	_glass.shader = preload("pour.gdshader")
	_glass.set_shader_parameter(&"grain", MailMetal.GRAIN)
	_facade()
	_chute()
	_ladle()
	for side: int in [-1, 1]:
		_hoist(side)
	var skin := MailBlock.layer(_windows, windows)
	var frame := MailBlock.layer(m, steel, skin)
	return MailBlock.layer(_heat, _glass, frame)


func _facade() -> void:
	_windows.cuboid(Vector3(0., -7., -12.), Vector3(58., 121., 15.), MailTower.BRICK)
	_windows.cuboid(Vector3(0., -46., .0), Vector3(59., 41., 31.), MailTower.BRICK)
	m.cuboid(Vector3(0., -26.4, .0), Vector3(64., 2.8, 39.), ASH)
	m.cuboid(Vector3(0., 40., .0), Vector3(64., 2.1, 39.), OXIDE)
	for i: int in 8:
		var x := 8. * i - 28.
		var top := Vector3(x, 37., .0)
		m.cuboid(top, Vector3(1.43, 4., 38.), m.TIRES)
		m.cuboid(top + Vector3(0., -2., 11.), Vector3(.74, .41, 12.), SALMON)
		m.cuboid(Vector3(x, 46., -12.), Vector3(7.76, 1.232, 15.92), ASH, Basis(Vector3.BACK, .37))
	var beam := Vector3(0., 32., 12.)
	m.cuboid(beam, Vector3(63., 2., 8.), m.CARBON)
	for j: int in 18:
		var pin := beam + Vector3(j * 3.463 - 29.7, .0, 4.18)
		m.cuboid(pin, Vector3(1.717, 1.69, .41), BRASS, Basis(Vector3.BACK, -.241))
		if j % 3 == 1:
			m.cuboid(pin + Vector3.DOWN * 1.193, Vector3(1.717, .483, .613), HOT)


func _hoist(side: int) -> void:
	var foot := Vector3(side * 28.1, -67., 14.2)
	m.cuboid(foot + Vector3.UP * 54., Vector3(4., 109., 4.73), ASH)
	for j: int in 13:
		var p := foot + Vector3.UP * (j * 8.264 + 4.)
		m.cuboid(p, Vector3(5.76, 1., 6.4), OXIDE)
		m.cuboid(p + Vector3.BACK * 3.26, Vector3(3.41, .416, .421), HOT if j % 2 else BRASS)
		if j >= 5:
			var end := p + Vector3(0., 8.264, -18.64)
			m.girder(p, end, .59, m.SLATE)
			m.girder(p + Vector3.UP * 8.264, end + Vector3.DOWN * 8.264, .59, m.SLATE)
	var top := foot + Vector3.UP * 110.
	m.girder(top + Vector3.BACK * 2.2, foot + Vector3.BACK * 2.2, 1.33, m.TIRES)
	m.girder(top + Vector3.BACK * 3., foot + Vector3.BACK * 3., .413, BRASS)
	for j: int in 3:
		var a := Vector3(side * (21.5 - j * 3.613), -23., .0)
		var b := a + Vector3.UP * (56. - j * 4.)
		m.tube(a, b, 1.43, OXIDE)
		m.tube(b, b - Vector3.RIGHT * side * 31., 1.47, ASH)
		for k: int in 4:
			m.drum(a + Vector3.UP * (k * 12.42 + 3.2), 1.81, .78, BRASS)
			m.drum(a + Vector3.UP * (k * 12.42 + 2.78), 1.93, .26, HOT)


func _ladle() -> void:
	var support := LIP + Vector3(-8.63, .0, .0)
	var tilt := Basis(Vector3.BACK, -1.128)
	m.drum(support, 7.24, 14., m.IRON, tilt)
	m.drum(support, 7.43, 10.261, OXIDE, tilt)
	for i: float in [-5., 5., 6.94]:
		m.drum(support + tilt.y * i, 7.712, .891, m.TIRES, tilt)
	m.drum(support + tilt.y * 7.427, 6.687, .337, HOT, tilt)
	for i: int in range(-1, 2, 2):
		var pin := support + Vector3.BACK * i * 7.41
		m.drum(pin, 3.117, 3.71, ASH, m.FACE)
		m.drum(pin + Vector3.BACK * i * 1.869, 1.41, .763, BRASS, m.FACE)
		m.girder(pin + Vector3.UP * 18., pin, 1.31, m.TIRES)
		m.girder(
			pin + Vector3.UP * 18. + Vector3.RIGHT * 1.94, pin + Vector3.RIGHT * 1.94, .46, BRASS
		)


func _chute() -> void:
	var basin := LIP + Vector3(5.1, -32., .0)
	m.drum(basin - Vector3.UP * 2., 11., 8.81, ASH)
	m.drum(basin + Vector3.UP * 1.91, 11.46, 1.51, OXIDE)
	m.drum(basin + Vector3.UP * 2.61, 10.7, .6, HOT)
	for i: int in range(0, 81, 2):
		var a := float(i) / 80.
		var b := a + .025
		var p := LIP + Vector3(5.1 * (1. - exp(-a * 4.3)), -a * 31., .0)
		var q := LIP + Vector3(5.1 * (1. - exp(-b * 4.3)), -b * 31., .0)
		var radius := 2.1 - a * .964
		var w := Vector3.RIGHT * radius
		_heat.quad(p - w, q - w, q + w, p + w, m.IVORY)
		_heat.quad(
			p + Vector3.FORWARD, q + Vector3.FORWARD, q + Vector3.BACK, p + Vector3.BACK, m.IVORY
		)
	for j: int in 156:
		var x := (MailDistrict.variation(j, 6) - .5) * 21.
		var height := MailDistrict.variation(j, 1) * 18.
		var z := (MailDistrict.variation(j, 14) - .5) * 7.43
		var d := Vector3(x, height, z)
		_heat.mark(basin + d, Vector3.RIGHT * .237, Vector3.UP * .847, m.CITRUS)


func _gear() -> ArrayMesh:
	var gear := MailMetal.new()
	gear.drum(Vector3.ZERO, 3.1, 3.81, m.TIRES, m.FACE)
	gear.drum(Vector3.ZERO, 1.716, 4.2, BRASS, m.FACE)
	for i: int in 24:
		var rot := Basis(Vector3.BACK, i * TAU / 24.)
		var d := rot.y
		var p := d * 8.
		gear.cuboid(p, Vector3(2.162, 1.71, 2.87), ASH, rot)
		gear.cuboid(p + d * 1.41, Vector3(1.163, 1.537, 2.78), OXIDE, rot)
		gear.cuboid(p + Vector3.BACK * 1.473, Vector3(2.113, .412, .334), HOT, rot)
		if i % 4 == 0:
			gear.girder(Vector3.ZERO, p, 1.749, ASH)
			gear.girder(Vector3.BACK, p + Vector3.BACK, .496, BRASS)
	return gear.finish()
