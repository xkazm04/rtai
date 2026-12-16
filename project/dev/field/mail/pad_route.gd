class_name MailPadRoute
extends RefCounted
## A repeatable alternate controller take. Install in a test host only with
## a binding snapshot. No reads from the scene or writes to the flight.

const AXES: Array[StringName] = [&"move_right", &"move_up", &"fire", &"guard"]
const BUTTON := &"melee"

var pilot := MailPilot.new()
var wish := MailControls.new()
var _axis_events: Dictionary[StringName, InputEventJoypadMotion] = {}
var _button: InputEventJoypadButton


func install() -> bool:
	pilot.dives.assign(MailChart.VIOLET)
	for row: Dictionary in PlayerActions.shipped(true).rows:
		var action := StringName(str(row.id))
		if (
			action not in AXES
			and action not in [&"move_left", &"move_down", &"interact", &"handbrake", BUTTON]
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
			elif event is InputEventJoypadButton and action == BUTTON:
				_button = event
	return _axis_events.size() == AXES.size() and _button != null


func send(f: MailFlight) -> void:
	pilot.steer(f, wish)
	# Throw away the first fare with a premature roll. Keep the third safe.
	if f.index == 8:
		wish.roll = f.p.z - MailChart.target(8).z < 39.
	elif f.index == 21:
		wish.roll = false
	_move(wish.steer, wish.boost, wish.brake, wish.roll)


func release() -> void:
	_move(Vector2.ZERO, false, false, false)


func _move(steer: Vector2, boost: bool, brake: bool, roll: bool) -> void:
	var motion := steer.normalized() * (.178 + .822 * steer.length())
	_axis(&"move_right", motion.x)
	_axis(&"move_up", motion.y)
	_axis(&"fire", float(boost))
	_axis(&"guard", float(brake))
	var press: InputEventJoypadButton = _button.duplicate()
	press.device = 0
	press.pressed = roll
	Input.parse_input_event(press)
	Input.flush_buffered_events()


func _axis(tag: StringName, input: float) -> void:
	var origin := _axis_events[tag]
	var event: InputEventJoypadMotion = origin.duplicate()
	event.device = 0
	event.axis_value = clampf(origin.axis_value * input, -1., 1.)
	Input.parse_input_event(event)
