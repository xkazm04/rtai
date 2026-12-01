class_name OptionsRows
extends RefCounted
## Extra rows for the options tabs (UX-06). The Controls tab lists every player action with its
## key and pad labels (ActionLabels), read-only until the rebinding rows (UX-08) take the slot;
## pause, ui_* and the menu tab actions are not listed (never rebindable).

const HIDDEN: Array[String] = ["pause", "menu_tab_prev", "menu_tab_next"]


## Appends one label per action to `box`: "Dash: Shift / B".
static func controls(box: VBoxContainer, _handheld: bool) -> void:
	box.add_child(UiTheme.label(Loc.t(&"SETTINGS__BINDINGS"), UiTheme.HEADING_PX))
	for action: StringName in actions():
		var line: String = (
			"%s: %s / %s"
			% [
				ActionLabels.action_name(action),
				ActionLabels.key_name(action),
				ActionLabels.pad_name(action),
			]
		)
		box.add_child(UiTheme.label(line, UiTheme.SMALL_PX))


## The listed actions: every gameplay row of input_actions.json the InputMap holds.
static func actions() -> Array[StringName]:
	var out: Array[StringName] = []
	for row: Dictionary in PlayerActions.shipped().rows:
		var id: String = str(row.get("id", ""))
		if id == "" or HIDDEN.has(id) or id.begins_with("aim_") or id.begins_with("move_"):
			continue
		if InputMap.has_action(StringName(id)):
			out.append(StringName(id))
	return out
