class_name RebindModel
extends RefCounted
## Rebinding one action (UX-08, owner call C5 a). begin() arms a capture for a device (kbm or
## pad); capture() takes the next key, mouse button, pad button or trigger, refuses the menu
## actions' own Esc / Start (they cancel) and times out after TIMEOUT_MS. A binding another action
## of the same context already holds (on foot vs in a vehicle, input_actions.json `group`) is a
## conflict: swap() trades the two, cancel() drops it. Across contexts the designed overlaps stay
## legal (Space sprints and brakes). Rows marked `rebind: none` (pause, ui, menu tabs) never take
## a capture. Results go to SettingsStore.bindings() and the InputMap (BindingRows).

enum State { IDLE, WAITING, CONFLICT, DONE, CANCELLED }

const TIMEOUT_MS: int = 5000

var store: SettingsStore = null
var rows: Dictionary[StringName, Dictionary] = {}
var state: State = State.IDLE
var action: StringName = &""
var pad: bool = false
var conflict_with: StringName = &""
var pending: Dictionary = {}
var _since_ms: int = 0


func _init(p_store: SettingsStore, table_rows: Array[Dictionary]) -> void:
	store = p_store
	for row: Dictionary in table_rows:
		rows[StringName(str(row.get("id", "")))] = row


func can_rebind(id: StringName, on_pad: bool) -> bool:
	var mode: String = str(_row(id).get("rebind", "none"))
	return mode == "both" or mode == ("pad" if on_pad else "keys")


func context_of(id: StringName) -> String:
	var group: String = str(_row(id).get("group", ""))
	return group if group in ["vehicle", "menu"] else "foot"


func begin(id: StringName, on_pad: bool, now_ms: int) -> bool:
	if not can_rebind(id, on_pad):
		return false
	action = id
	pad = on_pad
	state = State.WAITING
	_since_ms = now_ms
	return true


## Feeds one event; returns the state after it.
func capture(event: InputEvent, now_ms: int) -> State:
	if state != State.WAITING:
		return state
	if now_ms - _since_ms >= TIMEOUT_MS or _is_cancel(event):
		state = State.CANCELLED
		return state
	if not event.is_pressed() or event.is_echo() or BindingRows.is_pad(event) != pad:
		return state
	if event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) < 0.5:
		return state
	pending = BindingRows.row_of(action, event)
	if pending.is_empty():
		return state
	conflict_with = holder_of(pending)
	if conflict_with != &"":
		state = State.CONFLICT
	else:
		_commit()
	return state


## The action of the same context that already holds `row`'s binding (&"" = free).
func holder_of(row: Dictionary) -> StringName:
	var ev: InputEvent = BindingRows.event_of(row)
	for id: StringName in rows:
		if id == action or context_of(id) != context_of(action) or not InputMap.has_action(id):
			continue
		for have: InputEvent in InputMap.action_get_events(id):
			if _same(have, ev):
				return id
	return &""


## Resolves a conflict by trading: the other action takes this action's old binding.
func swap() -> void:
	if state != State.CONFLICT:
		return
	var mine: Array[Dictionary] = _rows_now(action)
	var theirs: Dictionary = BindingRows.row_of(conflict_with, BindingRows.event_of(pending))
	var given: Array[Dictionary] = []
	for row: Dictionary in mine:
		var r: Dictionary = row.duplicate()
		r["action"] = String(conflict_with)
		given.append(r)
	_save(conflict_with, given if not given.is_empty() else [theirs])
	_commit()


func cancel() -> void:
	state = State.CANCELLED


## Back to the table's defaults: one action, or every action (`id` = &"").
func reset(id: StringName = &"") -> void:
	var kept: Array[Dictionary] = []
	if id != &"":
		for row: Dictionary in store.bindings():
			if StringName(str(row["action"])) != id:
				kept.append(row)
	store.set_bindings(kept)
	PlayerActions.shipped().install()


func _commit() -> void:
	_save(action, [pending])
	state = State.DONE


## Replaces `id`'s rows of this capture's device with `new_rows` in the store and the InputMap.
func _save(id: StringName, new_rows: Array[Dictionary]) -> void:
	var out: Array[Dictionary] = []
	for row: Dictionary in store.bindings():
		var same_device: bool = BindingRows.PAD.has(str(row.get("kind", ""))) == pad
		if not (StringName(str(row["action"])) == id and same_device):
			out.append(row)
	out.append_array(new_rows)
	store.set_bindings(out)
	@warning_ignore("return_value_discarded")
	BindingRows.apply(new_rows)


## `id`'s current bindings of this capture's device, as rows.
func _rows_now(id: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ev: InputEvent in InputMap.action_get_events(id):
		if BindingRows.is_pad(ev) == pad:
			var row: Dictionary = BindingRows.row_of(id, ev)
			if not row.is_empty():
				out.append(row)
	return out


func _is_cancel(event: InputEvent) -> bool:
	if not event.is_pressed():
		return false
	if event is InputEventKey:
		return (event as InputEventKey).physical_keycode == KEY_ESCAPE
	return (
		event is InputEventJoypadButton
		and (event as InputEventJoypadButton).button_index == JOY_BUTTON_START
	)


static func _same(a: InputEvent, b: InputEvent) -> bool:
	return BindingRows.row_of(&"x", a) == BindingRows.row_of(&"x", b)


func _row(id: StringName) -> Dictionary:
	return rows[id] if rows.has(id) else {}
