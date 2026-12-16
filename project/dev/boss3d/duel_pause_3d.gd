class_name DuelPause3D
extends CanvasLayer

const MENU: String = "res://dev/servo3d/last_delivery.tscn"
var state: DuelState3D
var settings: SettingsStore = SettingsStore.shared()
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
	var column: VBoxContainer = VBoxContainer.new()
	column.custom_minimum_size.x = 320
	column.add_theme_constant_override(&"separation", 14)
	panel.add_child(column)
	column.add_child(TestMenuStyle.label(tr(&"DELIVERY__PAUSE"), 32, DuelHud3D.PAPER))
	_first = _button(column, tr(&"DELIVERY__RESUME"), _resume)
	@warning_ignore("return_value_discarded")
	_button(column, tr(&"DELIVERY__RESTART"), _retry)
	@warning_ignore("return_value_discarded")
	_button(column, tr(&"DELIVERY__STYLES"), _choose)
	column.add_child(TestMenuStyle.label(tr(&"DELIVERY__AIDS"), 17, DuelHud3D.AMBER))
	_areas = _button(column, "", _toggle.bind(true))
	_timing = _button(column, "", _toggle.bind(false))
	_labels()
	add_child(_legend)
	hide()


func _button(column: VBoxContainer, title: String, action: Callable) -> Button:
	var b: Button = TestMenuStyle.small_button(title)
	@warning_ignore("return_value_discarded")
	b.pressed.connect(action)
	column.add_child(b)
	return b


func _unhandled_input(event: InputEvent) -> void:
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
	_areas.text = tr(&"DELIVERY__AREAS").format({"status": _status(state.show_areas)})
	_timing.text = tr(&"DELIVERY__TIMING").format({"status": _status(state.show_timing)})


func _status(on: bool) -> String:
	return tr(&"SETTINGS__ON") if on else tr(&"SETTINGS__OFF")


func _resume() -> void:
	get_tree().paused = false
	hide()


func _retry() -> void:
	get_tree().paused = false
	@warning_ignore("return_value_discarded")
	get_tree().reload_current_scene.call_deferred()


func _choose() -> void:
	TestModeLaunch.open_scene(get_tree(), MENU)
