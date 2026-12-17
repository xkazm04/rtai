class_name MailCraft
extends Node3D
## The nozzles, pylons and wingtip vortices all use this exact frame.

var _paint := MailMetal.enamel()
var _plasma: ShaderMaterial
var _mist := ShaderMaterial.new()


func _ready() -> void:
	@warning_ignore("return_value_discarded")
	MailMetal.mount(self, MailAirframe.new().build(false), _paint)
	_plasma = MailNozzle.plasma(self)
	_wings()


func pose(f: MailFlight, calm: bool) -> void:
	var scale_motion := .46 if calm else 1.
	var s := f.roll.strength()
	var t := f.tick / 60.
	var bank := f.bank
	var hit := f.hurt / 30. if PlayerSettings.shared().hit_reaction else 0.
	var recoil := smoothstep(3., f.CYCLE, f.cannon)
	position = f.p
	position.y += .051 * sin(4.47 * t) * scale_motion
	position.z += (.068 * recoil + .336 * hit) * scale_motion
	rotation = Vector3(
		.113 + (.242 * bank.y + .018 * recoil) * scale_motion,
		-.11 - .293 * bank.x * scale_motion,
		(-.461 * bank.x + .086 * sin(t * 1.523)) * scale_motion
	)
	if not calm:
		rotation.z += f.roll.angle()
		position.x += sin(f.roll.angle()) * .415
	_plasma.set_shader_parameter(&"power", s)
	_plasma.set_shader_parameter(&"bend", -bank * .57)
	_plasma.set_shader_parameter(&"clock", t)
	_paint.set_shader_parameter(&"trim", bank * scale_motion)
	_paint.set_shader_parameter(&"engine", s)
	_paint.set_shader_parameter(&"blast", _radiance(f) if not calm else Vector4.ZERO)
	_paint.set_shader_parameter(&"glare", .0 if calm else 1.)
	_paint.set_shader_parameter(&"soot", 1. - f.hull / float(f.MAX_HULL))
	_paint.set_shader_parameter(&"clock", t)
	_mist.set_shader_parameter(&"clock", t)
	_mist.set_shader_parameter(&"bank", bank)
	_mist.set_shader_parameter(&"surge", s)
	_mist.set_shader_parameter(&"motion", .0 if calm else 1.)


func _wings() -> void:
	_mist.shader = preload("condensation.gdshader")
	_mist.set_shader_parameter(&"grain", MailMetal.GRAIN)
	var m := MailMetal.new()
	for layer: int in 2:
		for side: int in [-1, 1]:
			for i: int in range(4, 16):
				for j: int in 8:
					var root := Vector3(side * i / 16., layer, j / 8.)
					var x := Vector3.RIGHT * side / 16.
					var z := Vector3.BACK / 8.
					m.quad(root, root + x, root + x + z, root + z, m.TIN)
	var wake := MailMetal.mount(self, m.finish(), _mist)
	wake.extra_cull_margin = 7.


func spotlight(flood: Vector4) -> void:
	_paint.set_shader_parameter(&"flood", flood)


func _radiance(f: MailFlight) -> Vector4:
	var source := Vector4.ZERO
	for foe: MailInterceptor in f.squad:
		if foe.down == 0 or foe.down > 53:
			continue
		var point := foe.p + Vector3.UP * 1.813
		var flash := exp(-foe.down * .0534)
		var strength := flash * (1. - smoothstep(13., 125., point.distance_to(f.p)))
		if strength > source.w:
			source = Vector4(point.x, point.y, point.z, strength)
	return source
