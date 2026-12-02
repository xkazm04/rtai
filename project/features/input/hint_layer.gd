class_name HintLayer
extends Control
## The first-time control hints on screen (UX-09, owner call C6 a): one plate at a time, picked by
## HintRules from a snapshot read each frame (ARC-07: the arena and the action presses, no
## signals), labelled for the device in hand (ActionLabels, InputDevice). A done hint joins the
## profile's `hints_done` and never shows again; `hints_enabled` off hides the layer. Mounted in
## the test modes only (survival, waves, the range); quest 1 and the prologue teach their own.

const PLATE_PX: int = 22

var rules: HintRules = HintRules.shipped()
var store: SettingsStore = SettingsStore.shared()
var arena: CombatArena = null
var tick_of: Callable = func() -> int: return 0
## 07's car state (null: no cars in this mode).
var service_of: Callable = func() -> VehicleService: return null
var shown: String = ""
var label: Label = UiTheme.label("", PLATE_PX, UiTheme.INK)
var plate: PanelContainer = PanelContainer.new()
var _presses: Dictionary[StringName, int] = {}
var _weapons: Dictionary[StringName, bool] = {}
var _actions: Array[StringName] = []


func _ready() -> void:
	name = &"HintLayer"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	plate.add_theme_stylebox_override(&"panel", UiTheme.plate(Color(UiTheme.PAPER, 0.94)))
	plate.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	plate.grow_horizontal = Control.GROW_DIRECTION_BOTH
	plate.grow_vertical = Control.GROW_DIRECTION_BEGIN
	plate.offset_bottom = -150
	plate.add_child(label)
	add_child(plate)
	var done: Array = store.value(&"hints_done")
	rules.done.assign(done)
	for row: Dictionary in rules.rows:
		var rule: Dictionary = row.get("done", {})
		for a: Variant in rule.get("actions", []):
			_actions.append(StringName(str(a)))
	plate.hide()


func _input(event: InputEvent) -> void:
	for a: StringName in _actions:
		if InputMap.has_action(a) and event.is_action_pressed(a) and not event.is_echo():
			_presses[a] = (_presses[a] if _presses.has(a) else 0) + 1


func _process(_delta: float) -> void:
	var on: bool = store.b(&"hints_enabled")
	var id: String = step(snapshot()) if on else ""
	plate.visible = id != ""
	if id != "":
		var row: Dictionary = rules._row(id)
		var pad: bool = GlyphPolicy.pad_prompts(InputDevice.shared().pad)
		label.text = ActionLabels.with_keys(Loc.t(StringName(str(row["text"]))), pad)


## The rules' pick for `snap`, saving newly done ids to the profile.
func step(snap: Dictionary) -> String:
	var before: int = rules.done.size()
	shown = rules.step(snap)
	if rules.done.size() != before:
		store.set_value(&"hints_done", rules.done)
	return shown


func snapshot() -> Dictionary:
	var tick: int = tick_of.call()
	var snap: Dictionary = {"t_s": float(tick) / float(SimClock.TICK_RATE)}
	snap["presses"] = _presses.duplicate()
	var service: VehicleService = service_of.call()
	HintCarState.fill(snap, service, arena, _presses)
	if arena != null and arena.rivet != null:
		_weapons[arena.rivet.weapon] = true
		snap["weapons"] = _weapons.size()
		snap["hp_frac"] = arena.rivet.hp / maxf(arena.rivet.max_hp, 0.001)
	return snap


## Mounts one layer under `parent` (the CombatOverlays of a test mode) for `p_arena`.
static func mount(
	parent: Node, p_arena: CombatArena, p_tick_of: Callable, p_service_of: Callable = Callable()
) -> HintLayer:
	var layer: HintLayer = HintLayer.new()
	layer.arena = p_arena
	layer.tick_of = p_tick_of
	if p_service_of.is_valid():
		layer.service_of = p_service_of
	parent.add_child(layer)
	return layer
