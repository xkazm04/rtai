class_name MailControls
extends RefCounted
## World-up is positive Y. Manual sight is a world ray through the cursor.
## Without a cursor the cannon shoots straight down the flight path.

var steer: Vector2
var fire: bool
var evade: bool
var missile: bool
var independent: bool
var aim_from: Vector3
var aim_dir: Vector3
var pointer: Vector2
var _right: Vector2
var _hold: int


func read() -> void:
	steer = Input.get_vector(&"move_left", &"move_right", &"move_down", &"move_up", .178)
	_right = Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down", .218)
	fire = Input.is_action_pressed(&"fire") or Input.is_action_pressed(&"interact")
	evade = Input.is_action_pressed(&"roll") or Input.is_action_pressed(&"handbrake")
	# The field's wheel mapping assigns right click and the left trigger
	# to guard. The melee action still carries F and the west face button.
	var secondary := (
		InputMap.has_action(&"guard")
		and (Input.is_action_pressed(&"guard") or Input.is_action_just_pressed(&"guard"))
	)
	missile = (
		secondary or Input.is_action_pressed(&"melee") or Input.is_action_just_pressed(&"melee")
	)


func target(camera: Camera3D, mouse: bool, p: Vector3) -> void:
	var viewport := camera.get_viewport()
	var size := viewport.get_visible_rect().size
	var forward := camera.unproject_position(p + Vector3.FORWARD * 65.)
	if mouse:
		_hold = 0
		pointer = viewport.get_mouse_position().clamp(Vector2.ZERO, size)
	elif _right.length() > .02:
		if not _hold:
			pointer = forward
		_hold = 54
		pointer = (pointer + _right * size.y * .017).clamp(size * .06, size * .94)
	elif _hold > 0 and not Input.is_action_pressed(&"interact"):
		_hold -= 1
		if _hold < 18:
			pointer = pointer.lerp(forward, .187)
	else:
		_hold = 0
		independent = false
		return
	independent = true
	aim_from = camera.project_ray_origin(pointer)
	aim_dir = camera.project_ray_normal(pointer)
