class_name BindingRows
extends RefCounted
## InputEvents <-> SAV-10 binding rows (UX-08): plain data per binding, never an InputEvent in a
## file. {"action", "kind": key | mouse | pad_button | pad_axis, "physical_keycode" |
## "button_index" | "axis" + "axis_value"}. apply() lays saved rows over the table defaults: the
## rows of an action replace that action's events of the same device (keys and mouse, or pad).

const KBM: Array[String] = ["key", "mouse"]
const PAD: Array[String] = ["pad_button", "pad_axis"]


## The row for `event` bound to `action`, or {} for an event a binding cannot be.
static func row_of(action: StringName, event: InputEvent) -> Dictionary:
	var row: Dictionary = {"action": String(action)}
	if event is InputEventKey:
		var k: InputEventKey = event
		var code: Key = k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
		row.merge({"kind": "key", "physical_keycode": int(code)})
	elif event is InputEventMouseButton:
		row.merge(
			{"kind": "mouse", "button_index": int((event as InputEventMouseButton).button_index)}
		)
	elif event is InputEventJoypadButton:
		row.merge(
			{
				"kind": "pad_button",
				"button_index": int((event as InputEventJoypadButton).button_index)
			}
		)
	elif event is InputEventJoypadMotion:
		var m: InputEventJoypadMotion = event
		row.merge({"kind": "pad_axis", "axis": int(m.axis), "axis_value": signf(m.axis_value)})
	else:
		return {}
	return row


## The InputEvent a row describes (null for a malformed row).
static func event_of(row: Dictionary) -> InputEvent:
	match str(row.get("kind", "")):
		"key":
			var k: InputEventKey = InputEventKey.new()
			k.physical_keycode = _int(row.get("physical_keycode")) as Key
			return k
		"mouse":
			var m: InputEventMouseButton = InputEventMouseButton.new()
			m.button_index = _int(row.get("button_index")) as MouseButton
			return m
		"pad_button":
			var j: InputEventJoypadButton = InputEventJoypadButton.new()
			j.button_index = _int(row.get("button_index")) as JoyButton
			j.device = -1
			return j
		"pad_axis":
			var a: InputEventJoypadMotion = InputEventJoypadMotion.new()
			a.axis = _int(row.get("axis")) as JoyAxis
			var v: float = row.get("axis_value", 1.0)
			a.axis_value = signf(v) if v != 0.0 else 1.0
			a.device = -1
			return a
	return null


## Lays `rows` over the InputMap: per action and device, the saved rows replace the defaults.
## An action the InputMap does not hold is skipped. Returns the number of events added.
static func apply(rows: Array[Dictionary]) -> int:
	var added: int = 0
	var cleared: Dictionary = {}
	for row: Dictionary in rows:
		var action: StringName = StringName(str(row.get("action", "")))
		var ev: InputEvent = event_of(row)
		if ev == null or not InputMap.has_action(action):
			continue
		var pad: bool = PAD.has(str(row["kind"]))
		var key: String = "%s/%s" % [action, pad]
		if not cleared.has(key):
			_clear(action, pad)
			cleared[key] = true
		InputMap.action_add_event(action, ev)
		added += 1
	return added


static func is_pad(ev: InputEvent) -> bool:
	return ev is InputEventJoypadButton or ev is InputEventJoypadMotion


static func _clear(action: StringName, pad: bool) -> void:
	for ev: InputEvent in InputMap.action_get_events(action):
		if is_pad(ev) == pad:
			InputMap.action_erase_event(action, ev)


static func _int(v: Variant) -> int:
	if v is int:
		return v
	var f: float = v if v is float else 0.0
	return roundi(f)
