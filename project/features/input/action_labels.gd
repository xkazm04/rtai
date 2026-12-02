class_name ActionLabels
extends RefCounted
## What to call an action on screen (UX-07): its first bound key or mouse button ("E", "LMB"),
## its first pad button or trigger in the pad's family ("A", "RT", "Cross"), and a prompt with
## every `[action]` token replaced by one of those. Moved out of boot (ObjectiveHint, LAY-05) so
## features can label prompts; ObjectiveHint and PadGlyphArt delegate here. Reads the InputMap,
## so a rebinding shows through. Reads only.

## Glyph labels for a pad in the common A/B/X/Y layout (Godot's JoyButton / JoyAxis numbers).
const PAD_BUTTONS: Dictionary[int, String] = {
	0: "A", 1: "B", 2: "X", 3: "Y", 4: "Back", 6: "Start", 7: "L3", 8: "R3", 9: "LB", 10: "RB"
}
const PAD_AXES: Dictionary[int, String] = {4: "LT", 5: "RT"}


## The prompt with [action] replaced by the action's first bound key (or mouse button), or by its
## first pad button or trigger when `pad`. [move] and [aim] name the sticks or WASD and the mouse;
## [use] is interact; [slotN] the ghost/weapon slot key (weapon_next when the slot is unbound).
static func with_keys(prompt: String, pad: bool = false) -> String:
	var move: Array[String] = []
	for dir: String in ["up", "left", "down", "right"]:
		move.append(key_name(StringName("move_" + dir)))
	var move_label: String = "L-stick" if pad else " ".join(PackedStringArray(move))
	var out: String = prompt.replace("[move]", "[%s]" % move_label)
	out = out.replace("[aim]", "[R-stick]" if pad else "[mouse]")
	out = out.replace("[use]", "[interact]")
	for i: int in RivetCarry.SLOTS:
		var slot: StringName = RivetCarry.SLOT_ACTIONS[i]
		var label: String = name_of(slot, pad)
		if label == String(slot):
			label = name_of(&"weapon_next", pad)
		out = out.replace("[slot%d]" % (i + 1), "[%s]" % label)
	for fragment: String in out.split("[", false):
		var end: int = fragment.find("]")
		if end <= 0:
			continue
		var action: StringName = StringName(fragment.left(end))
		if InputMap.has_action(action):
			out = out.replace("[%s]" % action, "[%s]" % name_of(action, pad))
	return out


## pad_name when `pad`, else key_name.
static func name_of(action: StringName, pad: bool) -> String:
	return pad_name(action) if pad else key_name(action)


## The action's first pad button or trigger label ("A", "RT"); the key name when it has none.
static func pad_name(action: StringName) -> String:
	if not InputMap.has_action(action):
		return String(action)
	for ev: InputEvent in InputMap.action_get_events(action):
		if ev is InputEventJoypadButton:
			var b: InputEventJoypadButton = ev
			if PAD_BUTTONS.has(b.button_index):
				return PadGlyphs.label(PAD_BUTTONS[b.button_index])
		if ev is InputEventJoypadMotion:
			var m: InputEventJoypadMotion = ev
			if PAD_AXES.has(m.axis):
				return PadGlyphs.label(PAD_AXES[m.axis])
	return key_name(action)


## The action's first key ("E") or mouse button ("LMB"); the action id when it has neither.
static func key_name(action: StringName) -> String:
	if not InputMap.has_action(action):
		return String(action)
	for ev: InputEvent in InputMap.action_get_events(action):
		if ev is InputEventKey:
			var k: InputEventKey = ev
			var code: Key = k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
			return OS.get_keycode_string(code)  # the engine's ui_* defaults set keycode only
		if ev is InputEventMouseButton:
			var m: InputEventMouseButton = ev
			match m.button_index:
				MOUSE_BUTTON_LEFT:
					return "LMB"
				MOUSE_BUTTON_RIGHT:
					return "RMB"
				_:
					return m.as_text()
	return String(action)


## The player-facing name of an action ("Dash"): `ACTION__<ID>` from the PO, else the id in words.
static func action_name(action: StringName) -> String:
	var key: StringName = StringName("ACTION__" + String(action).to_upper())
	return Loc.resolve(key, String(action).replace("_", " ").capitalize())
