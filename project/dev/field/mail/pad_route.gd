class_name MailPadRoute
extends RefCounted
## A repeatable alternate controller take. Install in a test host only with
## a binding snapshot. No reads from the scene or writes to the flight.

const AXES: Array[StringName] = [&"move_right", &"move_up", &"fire", &"aim_right", &"aim_up"]
const BUTTONS: Array[StringName] = [&"melee", &"handbrake"]

var pilot := MailPilot.new()
var wish := MailControls.new()
var _axis_events: Dictionary[StringName, InputEventJoypadMotion] = {}
var _buttons: Dictionary[StringName, InputEventJoypadButton] = {}


func install() -> bool:
	for row: Dictionary in PlayerActions.shipped(true).rows:
		var action := StringName(str(row.id))
		if (
			action not in AXES
			and action not in [&"move_left", &"move_down", &"interact", &"roll"]
			and action not in BUTTONS
			and action not in [&"aim_right", &"aim_left", &"aim_down", &"aim_up"]
		):
			continue
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action, PlayerActions.ACTION_DEADZONE)
		for event: InputEvent in PlayerActions.events_of(row):
			InputMap.action_add_event(action, event)
			if event is InputEventJoypadMotion and action in AXES:
				_axis_events[action] = event
			elif event is InputEventJoypadButton and action in BUTTONS:
				_buttons[action] = event
	return _axis_events.size() == AXES.size() and _buttons.size() == BUTTONS.size()


func send(f: MailFlight) -> void:
	pilot.steer(f, wish)
	_move(wish)


func point(value: Vector2) -> void:
	_axis(&"aim_right", value.x)
	_axis(&"aim_up", value.y)
	Input.flush_buffered_events()


func release() -> void:
	point(Vector2.ZERO)
	_move(MailControls.new())


func _move(c: MailControls) -> void:
	var motion := c.steer.normalized() * (.178 + .822 * c.steer.length())
	_axis(&"move_right", motion.x)
	_axis(&"move_up", motion.y)
	_axis(&"fire", float(c.fire))
	for action: StringName in BUTTONS:
		var press: InputEventJoypadButton = _buttons[action].duplicate()
		press.device = 0
		press.pressed = c.evade if action == &"handbrake" else c.missile
		Input.parse_input_event(press)
	Input.flush_buffered_events()


func _axis(tag: StringName, input: float) -> void:
	var origin := _axis_events[tag]
	var event: InputEventJoypadMotion = origin.duplicate()
	event.device = 0
	event.axis_value = clampf(origin.axis_value * input, -1., 1.)
	Input.parse_input_event(event)
