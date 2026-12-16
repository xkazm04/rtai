class_name DeliveryPause
extends CanvasLayer

const MENU: String = "res://dev/servo3d/last_delivery.tscn"
var _first: Button
var _legend: DeliveryLegend = DeliveryLegend.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	var shade: ColorRect = ColorRect.new()
	add_child(shade)
	shade.color = Color(DeliveryHud.INK, .67)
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
	column.add_child(TestMenuStyle.label(tr(&"DELIVERY__PAUSE"), 32, DeliveryHud.PAPER))
	_first = _button(column, tr(&"DELIVERY__RESUME"), _resume)
	@warning_ignore("return_value_discarded")
	_button(column, tr(&"DELIVERY__RESTART"), _retry)
	@warning_ignore("return_value_discarded")
	_button(column, tr(&"DELIVERY__STYLES"), _choose)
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
	var stage: DeliveryStage = get_parent() as DeliveryStage
	if stage.duel.ended():
		_choose()
	elif visible:
		_resume()
	else:
		get_tree().paused = true
		_legend.device(InputDevice.shared().pad)
		show()
		_first.grab_focus()


func _resume() -> void:
	get_tree().paused = false
	hide()


func _retry() -> void:
	get_tree().paused = false
	@warning_ignore("return_value_discarded")
	get_tree().reload_current_scene.call_deferred()


func _choose() -> void:
	TestModeLaunch.open_scene(get_tree(), MENU)
