class_name YardControl
extends RefCounted

var dir: float
var jump: bool
var hook: bool


func read() -> void:
	var device := InputDevice.shared()
	var move := Input.get_axis(&"move_left", &"move_right")
	dir = 0. if absf(move) < device.deadzone else move
	if absf(dir) > .84:
		dir = signf(dir)
	jump = Input.is_action_pressed(&"handbrake") or Input.is_action_pressed(&"interact")
	jump = (
		jump
		or Input.is_action_just_pressed(&"handbrake")
		or Input.is_action_just_pressed(&"interact")
	)
	# Up doubles as a keyboard jump. Ignore slight stick motion while
	# the shared device prompt still belongs to the keyboard.
	if not device.pad:
		jump = jump or Input.get_action_strength(&"move_up") > .9
	var trigger := maxf(Input.get_action_strength(&"fire"), Input.get_action_strength(&"guard"))
	hook = trigger >= device.deadzone or Input.get_action_strength(&"melee") >= device.deadzone
