class_name YardControl
extends RefCounted

var dir: float
var jump: bool
var hook: bool


func read() -> void:
	var move := Input.get_axis(&"move_left", &"move_right")
	dir = 0. if absf(move) < .15 else move
	if absf(dir) > .84:
		dir = signf(dir)
	jump = Input.is_action_pressed(&"handbrake") or Input.is_action_pressed(&"interact")
	jump = (
		jump
		or Input.is_action_just_pressed(&"handbrake")
		or Input.is_action_just_pressed(&"interact")
	)
	if not InputDevice.shared().pad:
		jump = jump or Input.is_action_pressed(&"move_up")
	hook = Input.is_action_pressed(&"fire") or Input.is_action_pressed(&"melee")
	hook = hook or Input.is_action_pressed(&"guard")
