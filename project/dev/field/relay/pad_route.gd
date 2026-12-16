class_name RelayPadRoute02
extends RefCounted
## Scripted input tape for a controller take. Install only in a dedicated
## test scene with a snapshot of InputMap. Restore that snapshot on exit.

const AXES: Array[StringName] = [
	&"aim_right", &"aim_up", &"move_right", &"move_down", &"fire", &"guard"
]
const BUTTONS: Array[StringName] = [&"interact", &"handbrake", &"reload"]

var plan := RelayPilot02.new()
var wish := RelayCommand02.new()
var _axis_events: Dictionary[StringName, InputEventJoypadMotion] = {}
var _buttons: Dictionary[StringName, InputEventJoypadButton] = {}


func install() -> bool:
	# Use the shipped actions even if this machine has a custom binding file.
	var actions := PlayerActions.shipped(true)
	for row: Dictionary in actions.rows:
		var action := StringName(str(row.id))
		if action not in AXES and action not in BUTTONS and not _opposite(action):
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


func _opposite(tag: StringName) -> bool:
	return tag in [&"move_up", &"move_left", &"aim_left", &"aim_down"]


func send(d: RelayRun02) -> void:
	plan.steer(d, wish)
	if d.tick < 119:
		wish.pulse = true
	if d.tick > 307 and d.tick < 469:
		wish.pulse = d.vent == 0 and d.tick >= 332
		wish.aim = ((Vector2(-.268, -.088) - d.aim) * .112).limit_length(.028)
	if d.tick >= 469 and d.tick < 540:
		var shield := d.course.flights[6]
		wish.pulse = d.focus == shield and d.tick >= 503
		if d.tick > 471:
			var delta := shield.position - d.eye
			var goal := Vector2(atan2(delta.x, -delta.z), asin(delta.normalized().y))
			wish.aim = ((goal - d.aim) * .18).limit_length(.028)
	# Deliberately miss one rewind. Perform the second in the middle of the band.
	wish.wind = d.vent == (68 if d.tick < 260 else 42)
	_apply(wish.aim, wish.motion, true)


func release() -> void:
	_apply(Vector2.ZERO, Vector2.ZERO, false)


func _apply(look: Vector2, motion: Vector2, down: bool) -> void:
	var pan := look.normalized() * (.2 + .8 * sqrt(look.length() / .045))
	var move := motion.normalized() * (.17 + .83 * motion.length())
	_axis(&"aim_right", pan.x)
	_axis(&"aim_up", pan.y)
	_axis(&"move_right", move.x)
	_axis(&"move_down", move.y)
	_axis(&"fire", float(down and wish.pulse))
	_axis(&"guard", float(down and wish.lift))
	_button(&"interact", down and wish.wind)
	_button(&"handbrake", down and wish.hop)
	Input.flush_buffered_events()


func _axis(tag: StringName, input: float) -> void:
	var origin := _axis_events[tag]
	var event: InputEventJoypadMotion = origin.duplicate()
	event.device = 0
	event.axis_value = clampf(origin.axis_value * input, -1., 1.)
	Input.parse_input_event(event)


func _button(tag: StringName, down: bool) -> void:
	var event: InputEventJoypadButton = _buttons[tag].duplicate()
	event.device = 0
	event.pressed = down
	Input.parse_input_event(event)
