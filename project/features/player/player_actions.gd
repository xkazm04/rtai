class_name PlayerActions
extends RefCounted
## The gameplay actions as data (data/tables/input_actions.json, STM-09): which bit each takes in
## TickInput.buttons, its default keys, mouse and gamepad bindings, plus the aim quantisation and
## the movement feel. install() registers them into the InputMap at boot, so a later settings
## screen rebinds the InputMap, never code (GDS-08: no raw keycodes outside this table).

const TABLE: String = "res://data/tables/input_actions.json"
const SCHEMA: String = "gtai.input-actions/1"
const ACTION_DEADZONE: float = 0.08

var bits: Dictionary[StringName, int] = {}
var button_mask: int = 0
var live_mask: int = 0
var aim_shift: int = 16
var aim_steps: int = 256
var aim_range_m: float = 14.0
## Lane gunplay: one step of the cursor's distance in the aim word (0 = no distance is sent).
var aim_reach_step_m: float = 0.0
var stick_deadzone: float = 0.25
var accel_mps2: float = 30.0
var brake_mps2: float = 40.0
var turn_dps: float = 720.0
var strafe_scale: float = 0.85
var rows: Array[Dictionary] = []
var errors: Array[String] = []
var wheel: bool


func _init(use_wheel: bool = ControlsMode.wheel()) -> void:
	wheel = use_wheel


## The opening sidearm shortcut for a scripted shooter starting on hands.
func draw_sidearm(tick: int) -> int:
	return 1 << bit(&"weapon_slot_1") if wheel and tick == 0 else 0


static func shipped(use_wheel: bool = ControlsMode.wheel()) -> PlayerActions:
	return from_table(DataTable.open(TABLE, SCHEMA), use_wheel)


static func from_table(t: DataTable, use_wheel: bool = ControlsMode.wheel()) -> PlayerActions:
	var a: PlayerActions = PlayerActions.new(use_wheel)
	var aim: Dictionary = t.object(t.raw, "aim")
	a.aim_shift = t.integer(aim, "aim_shift")
	a.aim_steps = t.integer(aim, "aim_steps")
	a.aim_range_m = t.num(aim, "aim_range_m")
	a.aim_reach_step_m = t.num(aim, "aim_reach_step_m") if aim.has("aim_reach_step_m") else 0.0
	a.stick_deadzone = t.num(aim, "stick_deadzone")
	var move: Dictionary = t.object(t.raw, "move")
	a.accel_mps2 = t.num(move, "accel_mps2")
	a.brake_mps2 = t.num(move, "brake_mps2")
	a.turn_dps = t.num(move, "turn_dps")
	a.strafe_scale = t.num(move, "strafe_scale")
	for raw: Variant in t.array(t.raw, "rows"):
		var row: Dictionary = raw if raw is Dictionary else {}
		a.rows.append(row)
		var b: int = t.integer(row, "wire_bit" if row.has("wire_bit") else "bit")
		if b >= 0:
			a.bits[StringName(t.text(row, "id"))] = b
			a.button_mask |= 1 << b
	a.live_mask = a.button_mask
	var guard: int = a.bit(&"guard")
	if not a.wheel and guard >= 0:
		a.live_mask &= ~(1 << guard)
	a.enable_cover_input(false)
	a.errors = t.errors()
	return a


## Disabled live actions leave no trace in recorded TickInput. Scripted inputs still decode.
func enable_cover_input(enabled: bool) -> void:
	var cover: int = bit(&"cover")
	if cover >= 0:
		if enabled:
			live_mask |= 1 << cover
		else:
			live_mask &= ~(1 << cover)


func bit(action: StringName) -> int:
	return bits.get(action, -1)


## Registers every action and its default events into the InputMap (idempotent).
func install() -> void:
	for row: Dictionary in rows:
		var id: StringName = StringName(str(row.get("id", "")))
		if InputMap.has_action(id):
			InputMap.erase_action(id)
		InputMap.add_action(id, ACTION_DEADZONE)
		if id == &"guard" and not wheel:
			continue
		for ev: InputEvent in events_of(row):
			var mouse: InputEventMouseButton = ev as InputEventMouseButton
			if (
				wheel
				and id == &"melee"
				and mouse != null
				and mouse.button_index == MOUSE_BUTTON_RIGHT
			):
				continue
			InputMap.action_add_event(id, ev)
	# UX-08: the player's saved binding rows over the table defaults (sessions reinstall)
	@warning_ignore("return_value_discarded")
	BindingRows.apply(SettingsStore.shared().bindings())


## d9-handheld: the table's `menu_pad` buttons added to the engine's ui_* actions (idempotent),
## so a pad can press the focused card button (A) and cancel (B); the keyboard keeps its keys.
static func install_menu_pad(t: DataTable = DataTable.open(TABLE, SCHEMA)) -> int:
	var added: int = 0
	var menu: Dictionary = t.raw.get("menu_pad", {})
	for action: String in menu:
		var buttons: Variant = menu[action]
		if action == "doc" or not InputMap.has_action(action) or not buttons is Array:
			continue
		for b: Variant in buttons:
			var j: InputEventJoypadButton = InputEventJoypadButton.new()
			j.button_index = _int(b) as JoyButton
			if not InputMap.action_has_event(action, j):
				InputMap.action_add_event(action, j)
				added += 1
	return added


static func events_of(row: Dictionary) -> Array[InputEvent]:
	var out: Array[InputEvent] = []
	for key: Variant in row.get("keys", []):
		var k: InputEventKey = InputEventKey.new()
		k.physical_keycode = OS.find_keycode_from_string(str(key))
		out.append(k)
	for button: Variant in row.get("mouse", []):
		var m: InputEventMouseButton = InputEventMouseButton.new()
		m.button_index = _int(button) as MouseButton
		out.append(m)
	for button: Variant in row.get("joy_buttons", []):
		var j: InputEventJoypadButton = InputEventJoypadButton.new()
		j.button_index = _int(button) as JoyButton
		j.device = -1
		out.append(j)
	for pair: Variant in row.get("joy_axes", []):
		var axis: Array = pair if pair is Array else [0, 1]
		var mo: InputEventJoypadMotion = InputEventJoypadMotion.new()
		mo.axis = _int(axis[0]) as JoyAxis
		mo.axis_value = float(_int(axis[1]))
		mo.device = -1
		out.append(mo)
	return out


## A JSON number (always a float from the JSON class) as an int.
static func _int(v: Variant) -> int:
	if v is int:
		return v
	var f: float = v if v is float else 0.0
	return roundi(f)
