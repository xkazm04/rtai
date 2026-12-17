class_name MailCraft
extends Node3D
## The nozzles, pylons and wingtip vortices all use this exact frame.

var _paint := MailMetal.enamel()


func _ready() -> void:
	@warning_ignore("return_value_discarded")
	MailMetal.mount(self, MailAirframe.new().build(false), _paint)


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
	_paint.set_shader_parameter(&"engine", s)
	_paint.set_shader_parameter(&"soot", 1. - f.hull / float(f.MAX_HULL))
	_paint.set_shader_parameter(&"clock", t)
