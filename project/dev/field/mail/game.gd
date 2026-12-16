extends Node3D
## Air Mail. The field host owns the fixed clock, pause and retry lifecycle.

var outcome: StringName = &""

var _flight := MailFlight.new()
var _controls := MailControls.new()
var _pilot := MailPilot.new()
var _hero := MailCraft.new()
var _camera := MailChase.new()
var _course := MailCourse.new()
var _sky := MailHorizon.new()
var _port := MailPort.new()
var _traffic := MailTraffic.new()
var _wisps := MailRoute.new()
var _wake := MailWake.new()
var _strokes := ColorRect.new()
var _wind := ShaderMaterial.new()
var _msaa: Viewport.MSAA
var _hud := MailHud.new()
var _sound := MailSound.new()


func _ready() -> void:
	_msaa = get_viewport().msaa_3d
	get_viewport().msaa_3d = Viewport.MSAA_2X
	add_child(_camera)
	add_child(_sky)
	_sky.setup(_camera)
	add_child(_course)
	add_child(_port)
	add_child(_traffic)
	add_child(_wisps)
	add_child(_hero)
	add_child(_wake)
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(_strokes)
	_strokes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strokes.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wind.shader = preload("res://dev/servo3d/express/speed.gdshader")
	_strokes.material = _wind
	_hud.flight = _flight
	_hud.camera = _camera
	ui.add_child(_hud)
	add_child(_sound)
	_pose()


func _exit_tree() -> void:
	get_viewport().msaa_3d = _msaa


func advance(pilot: bool) -> void:
	if not outcome.is_empty():
		return
	if pilot:
		_pilot.steer(_flight, _controls)
	else:
		_controls.read()
		_hud.coach_enabled = true
	_flight.advance(_controls)
	outcome = _flight.outcome
	_sound.update(_flight)
	_pose()


func report() -> Dictionary:
	return _flight.report()


func _pose() -> void:
	var t := _flight.tick / 60.
	var calm := PlayerSettings.shared().reduced_motion
	_camera.frame(_flight, _hero, calm)
	_sky.update(_camera, t)
	_course.update(_flight, t)
	_port.update(_flight, t)
	_traffic.update(_flight, t, _camera)
	_wisps.update(_flight, calm)
	_wake.update(_flight, _hero, _camera, calm)
	_strokes.visible = not calm
	_hud.queue_redraw()
	_wind.set_shader_parameter(&"sweep", _flight.p.z * -.088)
	var force := smoothstep(_flight.GLIDE, _flight.BURN, _flight.speed)
	_wind.set_shader_parameter(&"surge", .028 + .267 * force)
