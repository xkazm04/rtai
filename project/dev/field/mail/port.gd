class_name MailPort
extends Node3D
## The flyway extends beyond the maximum flight distance. Landmarks hold
## their world coordinates throughout the mission, including return passes.

var flood: Vector4
var _terminal := MailConcourse.new()
var _industry := MailIndustry.new()
var _fair := MailLoop.new()
var _wheel: Node3D
var _casting := preload("casting.gd").new()
var _depot := preload("depot.gd").new()
var _station := preload("tide.gd").new()
var _promenade := preload("lido.gd").new()
var _lamps := MailProjector.new()
var _glass := MailMetal.windows()
var _bulbs := MailMetal.iron()
var _galleries := preload("galleria.gd").material()
var _span := MailMetal.iron()
var _water := ShaderMaterial.new()
var _posters: Array[ShaderMaterial] = []


func _ready() -> void:
	var block := MailBlock.new()
	MailSkyline.new().build(block, _glass, _bulbs, _galleries)
	_span.set_shader_parameter(&"span", true)
	var bridge := MailBridge.new().build(_span)
	block.add(bridge, Vector3.FORWARD * 883.)
	block.add(bridge, Vector3.FORWARD * 7023.)
	_industry.build(block, _bulbs, self)
	preload("liner.gd").new().build(block, _bulbs, _glass, _galleries, _industry.steam)
	_terminal.build(self, block, _glass, _bulbs)
	_promenade.build(self, block, _bulbs, [_glass, _galleries])
	_depot.build(self, block, _bulbs, _galleries)
	_station.build(self, block, _bulbs, [_glass, _galleries])
	_casting.build(self, block, _bulbs, _glass)
	block.mount(self)
	_prom()
	_lamps.build(self, _bulbs)
	_harbour()
	_sign()


func update(f: MailFlight, t: float) -> void:
	_terminal.update(t)
	_promenade.update(t, f.p.z)
	_station.update(t)
	_depot.update(t, f.p.z)
	_casting.update(t)
	_wheel.rotation.z = _fair.revolve(t)
	flood = _lamps.update(t, f.p.z)
	_glass.set_shader_parameter(&"clock", t)
	_galleries.set_shader_parameter(&"clock", t)
	_bulbs.set_shader_parameter(&"clock", t)
	_span.set_shader_parameter(&"clock", t)
	_industry.dock.update(t, f.p.z)
	_industry.steam.set_shader_parameter(&"clock", t)
	_water.set_shader_parameter(&"clock", t)
	_water.set_shader_parameter(&"travel", f.p.z)
	for signboard: ShaderMaterial in _posters:
		signboard.set_shader_parameter(&"clock", t)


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
	var images: Array[Texture2D] = [preload("carp.png"), preload("egret.png")]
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
		var poster := ShaderMaterial.new()
		poster.shader = preload("screen.gdshader")
		poster.set_shader_parameter(&"image", images[index])
		poster.set_shader_parameter(&"intensity", 1.16 if index == 0 else .717)
		_posters.append(poster)
		var s := -1. if index == 0 else 1.
		var pos := Vector3(54.5 * s, 10.27, -2676. - 327. * index)
		var frame := MailMetal.mount(self, shape, _bulbs, pos)
		frame.rotation.y = -s * .941
		@warning_ignore("return_value_discarded")
		MailMetal.mount(frame, signboard, poster, Vector3.BACK * 2.11)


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
