class_name MailFleet
extends Node3D
## Bank into pursuit, roll toward the camera on a firing pass, then drop a
## struck wing. Slot ownership keeps transforms stable when reinforcements land.

var _models: Array[MeshInstance3D] = []
var _paint: Array[ShaderMaterial] = []
var _turbines: Array[MeshInstance3D] = []
var _plumes := MailNozzle.gas(true)
var _command: Array[MeshInstance3D] = []
var _wing := MailAirframe.new().build(true)
var _ace := MailAirframe.new().build(true, true)


func _ready() -> void:
	var volume := MailNozzle.volume(12)
	for i: int in MailChart.FORMATION.size():
		var ink := MailMetal.enamel()
		ink.set_shader_parameter(&"hostile", 1.)
		_paint.append(ink)
		_models.append(MailMetal.mount(self, _wing, ink))
		var core := MailMetal.mount(_models[i], volume, _plumes, Vector3(.0, -.056, 2.104))
		core.scale = Vector3(1., 1., 1.617)
		core.extra_cull_margin = 5.
		_turbines.append(core)
		for s: float in [-1., 1.]:
			var p := Vector3(s * .993, -.042, 2.114)
			var tip := MailMetal.mount(_models[i], volume, _plumes, p)
			tip.extra_cull_margin = 4.
			tip.scale = Vector3(.737, .737, 1.08)
			_command.append(tip)


func frame(f: MailFlight) -> void:
	_plumes.set_shader_parameter(&"clock", f.tick / 60.)
	for jet: MailInterceptor in f.squad:
		var obj := _models[jet.slot]
		obj.position = jet.p
		obj.visible = jet.p.z < f.p.z + 4. and jet.p.y > -30.
		if not obj.visible:
			continue
		_turbines[jet.slot].visible = not jet.down
		_command[jet.slot * 2].visible = jet.ace and not jet.down
		_command[jet.slot * 2 + 1].visible = jet.ace and not jet.down
		var shape := _ace if jet.ace else _wing
		if obj.mesh != shape:
			obj.mesh = shape
		var ink := _paint[jet.slot]
		ink.set_shader_parameter(&"pulse", jet.flash * .043)
		ink.set_shader_parameter(&"leader", 1. if jet.ace else .0)
		ink.set_shader_parameter(
			&"soot", clampf(1. - jet.hp / float(jet.SHIELD if jet.ace else jet.PLATING), .0, .864)
		)
		ink.set_shader_parameter(&"clock", f.tick / 60.)
		if jet.down:
			# Preserve the attitude at impact, including during a head-on turn.
			obj.rotate_object_local(Vector3.RIGHT, -.021)
			obj.rotate_object_local(Vector3.BACK, .065 if jet.slot % 2 == 0 else -.067)
		else:
			obj.rotation = _attitude(f, jet)
		var scale_factor := 1.26 if jet.ace else .926
		obj.scale = Vector3.ONE * scale_factor


func rig(jet: MailInterceptor) -> Transform3D:
	return _models[jet.slot].global_transform


func _attitude(f: MailFlight, jet: MailInterceptor) -> Vector3:
	var d := jet.velocity
	var turn := atan2(d.x, f.speed)
	var heading := _heading(jet, f.tick)
	var at := f.p
	if jet.pass_by and f.salvo:
		at = Vector3(f.danger.x, f.danger.y, f.p.z)
	var delta := at - jet.p
	var yaw := lerpf(-turn, PI + atan2(delta.x, delta.z), heading)
	var bank := .331 * sin(jet.slot + f.tick * .049) - turn + .453 * heading
	var pitch := clampf(atan2(d.y, f.speed), -.57, .57)
	var dive := atan2(delta.y, Vector2(delta.x, delta.z).length())
	pitch = lerpf(pitch, clampf(dive, -.619, .328), heading)
	var attitude := Vector3(pitch, yaw, bank)
	if jet.slot == 0 and f.tick < 27:
		attitude = Vector3(-.761, 3.887, .388).lerp(attitude, smoothstep(3., 26., f.tick))
	if jet.break_turn > 0 and not jet.pass_by:
		attitude.z += TAU * smoothstep(0., 58., jet.break_turn)
	if jet.flash and not PlayerSettings.shared().reduced_motion:
		var jolt := .106 * smoothstep(.0, 5., jet.flash)
		attitude.x += jolt * .66
		attitude.z += jolt * (-1. if jet.hp % 2 else 1.)
	return attitude


func _heading(jet: MailInterceptor, tick: int) -> float:
	if tick < 42 and not jet.slot:
		return 1. - smoothstep(4., 38., tick)
	if jet.attacking:
		return smoothstep(0., 39., jet.TELL - jet.tell)
	return smoothstep(17., 31., jet.pass_by)
