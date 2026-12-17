extends Node3D
## Blackout Overpass. Field owns pause, retry and the fixed tick.

var outcome: StringName = &""

var _flight := MailFlight.new()
var _controls := MailControls.new()
var _pilot := MailPilot.new()
var _hero := MailCraft.new()
var _fleet := MailFleet.new()
var _camera := MailChase.new()
var _course := MailCourse.new()
var _sky := MailHorizon.new()
var _port := MailPort.new()
var _traffic := MailTraffic.new()
var _wake := MailWake.new()
var _sampling := preload("res://dev/field/lens.gd").new()
var _hud := MailHud.new()
var _sound := MailSound.new()
var _mouse: bool
var _manual: bool


func _ready() -> void:
	_sampling.mount(get_window(), 2112. * 1320.)
	add_child(_camera)
	add_child(_sky)
	add_child(_course)
	add_child(_port)
	add_child(_traffic)
	add_child(_hero)
	add_child(_fleet)
	add_child(_wake)
	var ui := CanvasLayer.new()
	add_child(ui)
	_sky.setup(_camera, ui)
	_hud.flight = _flight
	_hud.camera = _camera
	_hud.controls = _controls
	ui.add_child(_hud)
	add_child(_sound)
	_pose()


func hide_capture_hud() -> void:
	_hud.hide()


func _exit_tree() -> void:
	_sampling.release()
	if _manual:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if not _manual:
		return
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		_mouse = true
	elif event.is_action_pressed(&"interact") or InputDevice.shared().pad:
		_mouse = false
	if event.is_action_pressed(&"reload"):
		_hud.compact = not _hud.compact


func advance(pilot: bool) -> void:
	if not outcome.is_empty():
		return
	if pilot:
		_pilot.steer(_flight, _controls)
	else:
		if not _manual:
			_manual = true
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
			_hud.coach = true
		_controls.read()
		_controls.target(_camera, _mouse, _flight.p)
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
	_fleet.frame(_flight)
	_sky.update(_flight, calm)
	_course.update(_flight, t)
	_port.update(_flight, t)
	_hero.spotlight(_port.flood)
	_traffic.update(_flight, t)
	_wake.update(_flight, _hero, _fleet, _camera, calm)
	_hud.queue_redraw()
