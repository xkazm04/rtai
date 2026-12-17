class_name MailPort
extends Node3D
## The fly-through block wraps behind the camera. Setbacks around the
## promenade keep the wheel in view until the pilot passes its hub.

const RUN := MailChart.RUN
var _block: Array[Node3D] = []
var _wheels: Array[Node3D] = []
var _fair := MailLoop.new()
var _lamp: Array[Node3D] = []
var _glass := ShaderMaterial.new()
var _bulbs := ShaderMaterial.new()
var _beam := ShaderMaterial.new()


func _ready() -> void:
	_glass.shader = preload("facade.gdshader")
	_bulbs.shader = preload("lights.gdshader")
	_beam.shader = preload("light.gdshader")
	var city := MailMetal.new()
	var skyline := MailMetal.new()
	for side: float in [-1., 1.]:
		for i: int in 24:
			var z := -i * RUN / 24.
			var plaza := i in range(1, 7) if side > 0 else i in range(14, 18)
			if not plaza:
				_tower(city, skyline, Vector3(62. * side, 0., z), i, 0)
			if side < 0. or i not in range(3, 7):
				_tower(city, skyline, Vector3(117. * side, 0., z - 15.), i, 1)
			_tower(city, skyline, Vector3(188. * side, 0., z + 6.), i, 2)
		var lower := Vector3(side * 63., -58., -RUN * .5)
		city.cuboid(lower, Vector3(39., 92., RUN), Color("2d2438"))
	var towers := city.finish()
	var trim := skyline.finish()
	var wheel := _fair.build()
	var spot := _spotlight()
	for i: int in 2:
		var root := Node3D.new()
		add_child(root)
		_block.append(root)
		@warning_ignore("return_value_discarded")
		MailMetal.mount(root, towers, _glass)
		@warning_ignore("return_value_discarded")
		MailMetal.mount(root, trim, _bulbs)
		_prom(root, wheel)
		_floods(root, spot)


func update(f: MailFlight, t: float) -> void:
	for i: int in _block.size():
		_block[i].position.z = MailChart.block(f.p.z, i)
	var angle := _fair.revolve(t)
	for wheel: Node3D in _wheels:
		wheel.rotation.z = angle
	for i: int in _lamp.size():
		var lamp := _lamp[i]
		lamp.rotation.z = .554 + .383 * sin(t * 1.697 + i * 3.59)
	_glass.set_shader_parameter(&"clock", t)
	_bulbs.set_shader_parameter(&"clock", t)


func _tower(city: MailMetal, trim: MailMetal, at: Vector3, i: int, row: int) -> void:
	var angle := i * 6.546 + at.x * 1.56 + row * 2.628
	var h := 75. + (1. + sin(angle * 5.41)) * 56. + row * 37.
	var w := 29. + 5.3 * sin(angle * 1.451) + row * 9.728
	at.x += 4. * cos(angle)
	var p := at + Vector3.UP * (h * .5 - 59.)
	var tone := Color(.207 + .061 * sin(angle), .218, .29 + .078 * cos(angle))
	var bevel := 9. if i % 4 == 0 else .645
	city.box(p, Vector3(w, h, 33.), tone, bevel)
	var crown := at + Vector3.UP * (h - 59.)
	city.box(crown, Vector3(w * .73, 11.37, 26.8), tone, .476)
	_roof(trim, crown, w, i)
	var neon := Color("bd48eb") if i % 3 else Color("6b8afb")
	for side: float in [-1., 1.]:
		var antenna := crown + Vector3(w * .251 * side, 13., -11.)
		trim.cuboid(antenna, Vector3(.34, 21., .39), MailMetal.TIRES)
		trim.cuboid(antenna + Vector3.UP * 10.51, Vector3(.46, .725, .46), Color("ff2c34"))
		if i % 2 == 0:
			var rib := p + Vector3(side * (w * .5 - .146), .0, 5.)
			trim.cuboid(rib, Vector3(.62, h, 1.7), MailMetal.TIRES)
			trim.cuboid(rib + Vector3(0., 2., .79), Vector3(.76, h * .87, .32), neon)
	if i % 3:
		for j: int in 3:
			var belt := crown + Vector3.UP * (3. - j * .781)
			trim.cuboid(belt, Vector3(w * .75, .334, 27.1), neon)


func _roof(m: MailMetal, p: Vector3, w: float, index: int) -> void:
	var lift := p + Vector3.UP * 6.
	var sign_lamp := Color("ff2748")
	m.cuboid(lift, Vector3(w * .741, 1.67, 27.343), m.SLATE)
	m.cuboid(lift + Vector3.UP * .71, Vector3(w * .752, .321, 27.671), m.TIN)
	if index % 3 == 0:
		for i: int in 4:
			var d := Vector3((i - 1.5) * w * .15, 1.957, 3.)
			m.cuboid(lift + d, Vector3(w * .13, 2.638, 9.), m.TIRES)
			m.cuboid(lift + d + Vector3.UP * 1.336, Vector3(w * .137, .291, 9.295), m.TIN)
		return
	var z := 17. + 16. * sin(index * 3.415)
	var tip := lift + Vector3.UP * (12. + z)
	m.girder(lift, tip, .763, m.TIRES)
	m.cuboid(tip, Vector3(.854, .916, .854), sign_lamp)
	for s: float in [-1., 1.]:
		var base := lift + Vector3(s * w * .164, 1., .0)
		m.girder(base, tip - Vector3.UP * 6., .317, m.SLATE)
		m.cuboid(base + Vector3.UP * 3.1, Vector3(.454, 7.235, .447), m.TIN)
		m.cuboid(base + Vector3.UP * 6.912, Vector3(.561, .878, .557), sign_lamp)


func _prom(root: Node3D, wheel: ArrayMesh) -> void:
	var p := Vector3(91., 28., -205.)
	var hinge := Node3D.new()
	root.add_child(hinge)
	hinge.position = p
	hinge.rotation.y = -.542
	var spine := MailMetal.new()
	for side: float in [-1., 1.]:
		var foot := Vector3(31. * side, -84., -.0)
		for z: float in [-6., 6.]:
			var tip := Vector3.BACK * z
			spine.girder(foot + tip, tip, 2.1, MailMetal.SLATE)
			spine.girder(foot + tip * 1.217, tip * 1.217, .383, Color("d776ff"))
	@warning_ignore("return_value_discarded")
	MailMetal.mount(hinge, spine.finish(), _bulbs)
	_wheels.append(MailMetal.mount(hinge, wheel, _bulbs))
	var cars := MultiMeshInstance3D.new()
	cars.multimesh = _fair.cabins
	cars.material_override = _bulbs
	cars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hinge.add_child(cars)


func _spotlight() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3(0., -27., 0.), Vector3(1., 54., 1.), m.TIRES)
	m.cuboid(Vector3(0., -8., 0.), Vector3(1.7, .716, 1.7), m.CITRUS)
	m.drum(Vector3.ZERO, 2.21, 3.8, m.SLATE, m.AXLE)
	m.drum(Vector3.LEFT * 1.968, 1.679, 1.311, m.TIRES, m.AXLE)
	m.drum(Vector3.LEFT * 2.311, 1.498, 1.124, Color("ffad47"), m.AXLE)
	m.drum(Vector3.LEFT * 2.591, 1.217, .684, Color("ffda79"), m.AXLE)
	for s: float in [-1., 1.]:
		m.cuboid(Vector3(0., -.891, s * 2.347), Vector3(1., 4.7, .62), m.SLATE)
		m.cuboid(Vector3(0., -.161, s * 2.679), Vector3(.51, .641, .39), m.TIN)
	return m.finish()


func _floods(root: Node3D, spot: ArrayMesh) -> void:
	var lamp := QuadMesh.new()
	lamp.size = Vector2(114., 45.)
	for i: int in 11:
		var side := -1. if i % 2 else 1.
		var at := Vector3(41.8 * side, 12. + 8.5 * sin(i * 2.451), -29. - RUN * i / 11.)
		var pole := MailMetal.mount(root, spot, _bulbs, at)
		pole.rotation.y = PI if side < 0 else 0.
		var axis := Node3D.new()
		root.add_child(axis)
		axis.position = at
		axis.rotation.y = pole.rotation.y
		_lamp.append(axis)
		@warning_ignore("return_value_discarded")
		MailMetal.mount(axis, lamp, _beam, Vector3.LEFT * 58.)
