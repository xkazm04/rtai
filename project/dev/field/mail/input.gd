class_name MailControls
extends RefCounted
## Lateral stick controls the plane directly. Releasing it levels the wings.

var steer: Vector2
var boost: bool
var brake: bool
var roll: bool


func read() -> void:
	steer = Input.get_vector(&"move_left", &"move_right", &"move_down", &"move_up", .178)
	boost = Input.is_action_pressed(&"fire") or Input.is_action_pressed(&"interact")
	brake = Input.is_action_pressed(&"guard") or Input.is_action_pressed(&"handbrake")
	roll = Input.is_action_pressed(&"melee") or Input.is_action_just_pressed(&"melee")
