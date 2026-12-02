class_name OptionRow
extends Button
## One setting as a focusable menu row (UX-01): "Label: value". Pad or key left / right step the
## value (an enum cycles, a slider steps by `step`), A / Enter toggles a bool or steps an enum
## forward. The row reads and writes a SettingsStore key, so a key with a ui block in
## settings.json gets a working row with no code (UX-06).

signal value_changed(id: StringName)

var id: StringName = &""
var store: SettingsStore = null
var label_text: String = ""


static func for_key(p_store: SettingsStore, key: StringName) -> OptionRow:
	var row: OptionRow = OptionRow.new()
	row.store = p_store
	row.id = key
	var ui: Dictionary = p_store.keys.rows[key].get("ui", {})
	row.label_text = Loc.t(
		StringName(str(ui.get("label", "SETTINGS__ROW__" + String(key).to_upper())))
	)
	row.refresh()
	return row


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	custom_minimum_size = Vector2(0, 44)
	process_mode = Node.PROCESS_MODE_ALWAYS
	@warning_ignore("return_value_discarded")
	pressed.connect(_on_press)


func refresh() -> void:
	text = "%s: %s" % [label_text, value_text()]


## The value as a player reads it: on / off, a percentage, or the option's own words.
func value_text() -> String:
	var v: Variant = store.value(id)
	match store.keys.type_of(id):
		"bool":
			return Loc.t(&"SETTINGS__ON") if v == true else Loc.t(&"SETTINGS__OFF")
		"float":
			return "%d%%" % roundi(store.f(id) * 100.0)
	if v is float or v is int:  # a numeric enum: rumble as a share, a frame cap in fps
		var x: float = v
		if id == &"rumble":
			return "%d%%" % roundi(x * 100.0)
		return (
			Loc.t(&"SETTINGS__OPT__DEVICE")
			if x == 0.0
			else Loc.t(&"SETTINGS__FPS", {"n": roundi(x)})
		)
	var opt: String = str(v)
	return Loc.resolve(StringName("SETTINGS__OPT__" + opt.to_upper()), opt)


## Steps the value by `dir` (-1 / +1): a bool flips, an enum cycles, a float moves one step.
func step(dir: int) -> void:
	var row: Dictionary = store.keys.rows[id]
	match store.keys.type_of(id):
		"bool":
			store.set_value(id, not store.b(id))
		"float":
			var by: float = row.get("step", 0.1)
			store.set_value(id, snappedf(store.f(id) + by * dir, by))
		"enum":
			var options: Array = store.keys.options_of(id)
			var at: int = maxi(options.find(store.value(id)), 0)
			store.set_value(id, options[posmod(at + dir, options.size())])
	refresh()
	value_changed.emit(id)


func _on_press() -> void:
	step(1)


func _gui_input(event: InputEvent) -> void:
	if event.is_echo() and not store.keys.type_of(id) == "float":
		return
	if event.is_action_pressed(&"ui_left"):
		accept_event()
		step(-1)
	elif event.is_action_pressed(&"ui_right"):
		accept_event()
		step(1)
