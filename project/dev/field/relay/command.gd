class_name RelayCommand02
extends RefCounted
## Human and pilot write the same command once per tick.

const MOUSE_LOOK := Vector2(.0021, -.0021)

var motion: Vector2
var aim: Vector2
var hop: bool
var pulse: bool
var lift: bool
var stick: bool
var wind: bool
var calm: bool
var _pending: Vector2
var _jump: bool
var _pressed: bool
var _alt: bool
var _time: bool
var _centering: bool
var _center_tap: bool
var _center_down: bool
var _wind_down: bool


func absorb(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		var mouse: InputEventMouseMotion = event
		_pending += (
			mouse.screen_relative if mouse.screen_relative != Vector2.ZERO else mouse.relative
		)
	elif event.is_action_pressed(&"handbrake"):
		_jump = true
	elif event.is_action_pressed(&"guard"):
		_alt = true
	elif event.is_action_pressed(&"fire"):
		_pressed = true
	elif event.is_action_pressed(&"reload"):
		_center_tap = true
	elif event.is_action_pressed(&"interact"):
		_time = true


func sample(look: Vector2) -> void:
	motion = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down", .17)
	_pan(look)
	hop = _jump or Input.is_action_just_pressed(&"handbrake")
	lift = _alt or Input.is_action_pressed(&"guard")
	pulse = _pressed or Input.is_action_pressed(&"fire")
	var held := Input.is_action_pressed(&"interact")
	wind = _time or (held and not _wind_down)
	_wind_down = held
	_pending = Vector2.ZERO
	_alt = false
	_jump = false
	_pressed = false
	_time = false


func _pan(look: Vector2) -> void:
	var pad := Input.get_vector(&"aim_left", &"aim_right", &"aim_down", &"aim_up", .20)
	# Suppress sub-pixel mouse jitter during stick takeover. A focus warp or a dropped
	# frame should never let a single input turn the camera to its full travel limit.
	if pad.length_squared() > .001 and _pending.length_squared() < 9.:
		stick = true
	elif _pending != Vector2.ZERO:
		stick = false
	aim = pad * pad.length() * .045 if stick else (_pending * MOUSE_LOOK).limit_length(.159)
	var held := Input.is_action_pressed(&"reload")
	if aim != Vector2.ZERO:
		_centering = false
	elif _center_tap or (held and not _center_down):
		_centering = true
	_center_tap = false
	_center_down = held
	if _centering:
		aim = (-look * .23).limit_length(.058)
		if look.length_squared() < .00004:
			aim = -look
			_centering = false
