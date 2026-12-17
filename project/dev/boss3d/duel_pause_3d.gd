class_name DuelPause3D
extends CanvasLayer

const MENU: String = "res://dev/servo3d/last_delivery.tscn"
var state: DuelState3D
var settings: SettingsStore = SettingsStore.shared()
var drill := DuelDrill3D.new()
var _home: VBoxContainer
var _choices: VBoxContainer
var _practice: Button
var _retry_button: Button
var _mix: Button
var _first: Button
var _areas: Button
var _timing: Button
var _legend: DuelLegend3D = DuelLegend3D.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	var shade: ColorRect = ColorRect.new()
	add_child(shade)
	shade.color = Color(DuelHud3D.INK, .67)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center: CenterContainer = CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel: PanelContainer = PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", TestMenuStyle.plate())
	center.add_child(panel)
	_home = VBoxContainer.new()
	panel.add_child(_home)
	_build(_home)
	_choices = VBoxContainer.new()
	panel.add_child(_choices)
	_drills(_choices)
	add_child(_legend)
	hide()


func _build(column: VBoxContainer) -> void:
	column.custom_minimum_size.x = 320
	column.add_theme_constant_override(&"separation", 10)
	column.add_child(TestMenuStyle.label(tr(&"DELIVERY__PAUSE"), 32, DuelHud3D.PAPER))
	_first = _button(column, tr(&"DELIVERY__RESUME"), _resume)
	_retry_button = _button(column, tr(&"DELIVERY__RESTART"), _retry)
	var change: StringName = (
		&"SERVO__WORKSHOP" if state.score.id == &"servo" else &"DELIVERY__STYLES"
	)
	@warning_ignore("return_value_discarded")
	_button(column, tr(change), _choose)
	column.add_child(TestMenuStyle.label(tr(&"DELIVERY__AIDS"), 17, DuelHud3D.AMBER))
	_practice = _button(column, tr(&"DRILL__CHOOSE"), _select)
	_areas = _button(column, "", _toggle.bind(true))
	_timing = _button(column, "", _toggle.bind(false))
	_labels()


func _drills(column: VBoxContainer) -> void:
	column.custom_minimum_size.x = 320
	column.add_theme_constant_override(&"separation", 10)
	column.add_child(TestMenuStyle.label(tr(&"DRILL__PICK"), 25, DuelHud3D.PAPER))
	_mix = _button(column, tr(&"DRILL__MIX"), _begin.bind(&""))
	for key: StringName in DuelDrill3D.choices(state):
		@warning_ignore("return_value_discarded")
		_button(column, tr(DuelDrill3D.TITLES[key]), _begin.bind(key))
	@warning_ignore("return_value_discarded")
	_button(column, tr(&"DRILL__BACK"), _back)
	column.hide()


func _select() -> void:
	_home.hide()
	_choices.show()
	_mix.grab_focus()


func _back() -> void:
	_choices.hide()
	_home.show()
	_practice.grab_focus()


func _begin(choice: StringName) -> void:
	drill.begin(state, choice)
	_back()
	_resume()


func _button(column: VBoxContainer, title: String, action: Callable) -> Button:
	var b: Button = TestMenuStyle.small_button(title)
	@warning_ignore("return_value_discarded")
	b.pressed.connect(action)
	column.add_child(b)
	return b


func _unhandled_input(event: InputEvent) -> void:
	if (
		visible
		and _choices.visible
		and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"))
	):
		get_viewport().set_input_as_handled()
		_back()
		return
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_resume()
		return
	if not event.is_action_pressed(&"pause"):
		return
	get_viewport().set_input_as_handled()
	if state.ended():
		_choose()
	elif visible:
		_resume()
	else:
		get_tree().paused = true
		_legend.kit = state.gear.id if state.gear else &""
		_legend.device(InputDevice.shared().pad)
		show()
		_first.grab_focus()


func _toggle(areas: bool) -> void:
	if areas:
		state.show_areas = not state.show_areas
		settings.set_value(&"hud_boss_areas", state.show_areas)
	else:
		state.show_timing = not state.show_timing
		settings.set_value(&"hud_boss_timing", state.show_timing)
	if settings.flush() != OK:
		Log.warn("boss3d", "Could not save training preferences")
	_labels()


func _labels() -> void:
	_first.text = tr(&"DRILL__RESUME") if drill.current else tr(&"DELIVERY__RESUME")
	_retry_button.text = tr(&"DRILL__LEAVE") if drill.current else tr(&"DELIVERY__RESTART")
	drill.sync(state)
	_areas.text = tr(&"DELIVERY__AREAS").format({"status": _status(state.show_areas)})
	_timing.text = tr(&"DELIVERY__TIMING").format({"status": _status(state.show_timing)})


func _status(on: bool) -> String:
	return tr(&"SETTINGS__ON") if on else tr(&"SETTINGS__OFF")


func _resume() -> void:
	_labels()
	get_tree().paused = false
	hide()


func _retry() -> void:
	if drill.current:
		drill.current = null
		_resume()
		return
	get_tree().paused = false
	@warning_ignore("return_value_discarded")
	get_tree().reload_current_scene.call_deferred()


func _choose() -> void:
	TestModeLaunch.open_scene(get_tree(), MENU)
