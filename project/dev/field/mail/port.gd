class_name MailPort
extends Node3D
## The flyway extends beyond the maximum flight distance. Landmarks hold
## their world coordinates throughout the mission, including return passes.

var _terminal := MailConcourse.new()
var _industry := MailIndustry.new()
var _fair := MailLoop.new()
var _wheel: Node3D
var _lamp: Array[Node3D] = []
var _glass := MailMetal.windows()
var _bulbs := MailMetal.iron()
var _beam := ShaderMaterial.new()
var _water := ShaderMaterial.new()
var _poster := ShaderMaterial.new()


func _ready() -> void:
	var block := MailBlock.new()
	MailSkyline.new().build(block, _glass, _bulbs)
	var bridge := MailBridge.new().build(_bulbs)
	block.add(bridge, Vector3.FORWARD * 883.)
	block.add(bridge, Vector3.FORWARD * 7023.)
	_industry.build(block, _bulbs)
	_terminal.build(self, block, _glass, _bulbs)
	block.mount(self)
	_prom()
	_floods()
	_harbour()
	_sign()


func update(f: MailFlight, t: float) -> void:
	_terminal.update(t)
	_wheel.rotation.z = _fair.revolve(t)
	for i: int in _lamp.size():
		var lamp := _lamp[i]
		lamp.rotation.z = .539 + .214 * sin(t * 1.017 + i * 3.59)
	_glass.set_shader_parameter(&"clock", t)
	_bulbs.set_shader_parameter(&"clock", t)
	_industry.steam.set_shader_parameter(&"clock", t)
	_water.set_shader_parameter(&"clock", t)
	_water.set_shader_parameter(&"travel", f.p.z)
	_poster.set_shader_parameter(&"clock", t)


func _harbour() -> void:
	var bed := PlaneMesh.new()
	bed.size = Vector2(2800., 12000.)
	_water.shader = preload("harbour.gdshader")
	_water.set_shader_parameter(&"grain", MailMetal.GRAIN)
	_water.set_shader_parameter(&"clouds", MailMetal.SKY)
	_water.set_shader_parameter(&"city", MailMetal.OFFICES)
	@warning_ignore("return_value_discarded")
	MailMetal.mount(self, bed, _water, Vector3(0., -68.5, -5820.))


func _sign() -> void:
	_poster.shader = preload("screen.gdshader")
	_poster.set_shader_parameter(&"image", preload("carp.png"))
	var signboard := QuadMesh.new()
	signboard.size = Vector2(31., 62.)
	var pillar := MailMetal.new()
	pillar.box(Vector3.DOWN * 16., Vector3(32., 120., 4.), pillar.CARBON, .58)
	for side: float in [-1., 1.]:
		var d := Vector3(side * 15.765, 0., 2.13)
		pillar.cuboid(d, Vector3(.311, 62., .12), MailTower.ROSE)
	for k: int in 4:
		var p := Vector3(0., 32. + 2.4 * k, .0)
		pillar.cuboid(p, Vector3(32.3, .741, 4.2), MailTower.ROSE)
	var shape := pillar.finish()
	for index: int in 2:
		var s := -1. if index == 0 else 1.
		var pos := Vector3(54.5 * s, 10.27, -2676. - 327. * index)
		var frame := MailMetal.mount(self, shape, _bulbs, pos)
		frame.rotation.y = -s * .941
		@warning_ignore("return_value_discarded")
		MailMetal.mount(frame, signboard, _poster, Vector3.BACK * 2.11)


func _prom() -> void:
	var hinge := Node3D.new()
	add_child(hinge)
	hinge.position = Vector3(89., 31., -221.)
	hinge.rotation.y = -1.046
	_wheel = MailMetal.mount(hinge, _fair.build(), _fair.bulbs)
	@warning_ignore("return_value_discarded")
	MailMetal.mount(hinge, _fair.dock(), _fair.bulbs)
	var cars := MultiMeshInstance3D.new()
	cars.multimesh = _fair.cabins
	cars.material_override = _fair.bulbs
	cars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hinge.add_child(cars)


func _spotlight() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3(0., -48., 0.), Vector3(1.56, 95., 1.56), m.TIRES)
	m.cuboid(Vector3(0., -8., 0.), Vector3(2., .716, 2.), m.CITRUS)
	m.drum(Vector3.ZERO, 2.21, 3.8, m.SLATE, m.AXLE)
	m.drum(Vector3.LEFT * 1.968, 1.679, 1.311, m.TIRES, m.AXLE)
	m.drum(Vector3.LEFT * 2.311, 1.498, 1.124, Color("ffad47"), m.AXLE)
	m.drum(Vector3.LEFT * 2.591, 1.217, .684, Color("ffda79"), m.AXLE)
	for s: float in [-1., 1.]:
		m.cuboid(Vector3(0., -.891, s * 2.347), Vector3(1., 4.7, .62), m.SLATE)
		m.cuboid(Vector3(0., -.161, s * 2.679), Vector3(.51, .641, .39), m.TIN)
	return m.finish()


func _floods() -> void:
	var lamp := QuadMesh.new()
	lamp.size = Vector2(92., 32.)
	var spot := _spotlight()
	_beam.shader = preload("light.gdshader")
	var marks: Array[float] = [
		134.,
		239.,
		528.,
		1870.,
		2210.,
		2790.,
		3230.,
		4340.,
		4860.,
		5520.,
		5860.,
		6590.,
		8130.,
		9540.
	]
	for i: int in marks.size():
		var side := -1. if i % 2 == 0 else 1.
		var at := Vector3(43.1 * side, 12. + 7. * cos(i * 2.451), -marks[i])
		var pole := MailMetal.mount(self, spot, _bulbs, at)
		pole.rotation.y = PI if side < 0 else 0.
		var axis := Node3D.new()
		pole.add_child(axis)
		axis.position = Vector3.LEFT * 2.527
		_lamp.append(axis)
		@warning_ignore("return_value_discarded")
		MailMetal.mount(axis, lamp, _beam, Vector3.LEFT * 46.)
