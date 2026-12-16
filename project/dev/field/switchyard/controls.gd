class_name YardControl
extends RefCounted

var dir: float
var jump: bool
var hook: bool
var down: bool


func read() -> void:
	var device := InputDevice.shared()
	var move := Input.get_axis(&"move_left", &"move_right")
	dir = response(move, device.deadzone)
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
	down = Input.get_action_strength(&"move_down") > .87
	var trigger := maxf(Input.get_action_strength(&"fire"), Input.get_action_strength(&"guard"))
	hook = trigger >= device.deadzone or Input.get_action_strength(&"melee") >= device.deadzone


## Avoid a 20% lurch just outside the stick dead zone, yet reach full
## speed without demanding a perfect horizontal axis on an ageing stick.
static func response(axis: float, zone: float) -> float:
	var dead := clampf(zone, 0., .8)
	var u := clampf(inverse_lerp(dead, .86, absf(axis)), 0., 1.)
	return signf(axis) * u * (1.55 - .55 * u)
