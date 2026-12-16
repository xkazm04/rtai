class_name MailCraft
extends Node3D

var _hull: MeshInstance3D
var _plates: MeshInstance3D
var _head: MeshInstance3D
var _rivet: MeshInstance3D
var _flaps: Array[MeshInstance3D] = []
var _paint := MailMetal.enamel(true)


func _ready() -> void:
	_paint.set_shader_parameter(&"grit", 24.)
	_hull = MailMetal.mount(self, MailAirframe.new().build(), _paint)
	_rivet = MailMetal.mount(self, MailRivet.new().shoulders(), _paint)
	_head = MailMetal.mount(self, MailRivet.new().head(), _paint)
	_plates = MailMetal.mount(self, MailAirframe.new().registration(), _paint)
	_plates.visible = false
	for s: float in [-1., 1.]:
		var part := MailAirframe.new().aileron(s)
		_flaps.append(MailMetal.mount(self, part, _paint, Vector3(1.405 * s, .061, .389)))


func pose(bank: Vector2, look: Vector2, t: float, hit: float, spin: float = 0.) -> void:
	_plates.visible = spin > .18
	var wave := sin(t * 5.1) * .012
	_rivet.rotation.z = bank.x * .031
	_head.position = Vector3(-.052 * bank.x, 1.277 + wave, -.188)
	_head.rotation = Vector3(-look.y * .3 - .092, -look.x * .554, bank.x * .12)
	for i: int in 2:
		var s := 2. * i - 1.
		_flaps[i].rotation.x = -bank.y * .372 + bank.x * .388 * s
	_paint.set_shader_parameter(&"pulse", hit + spin * .208)
