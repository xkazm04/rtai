extends Node
## A preview uses the same scene as the fight. Never step combat while choosing a treatment.
const IDS: Array[String] = ["carbon", "night", "signal_lost", "express", "edition"]
const TITLES: Array[StringName] = [
	&"DELIVERY__CARBON",
	&"DELIVERY__NIGHT",
	&"DELIVERY__SIGNAL",
	&"DELIVERY__BLUE",
	&"DELIVERY__EDITION"
]
const NUMBERS: Array[String] = ["01", "02", "05", "09", "10"]
const COLORS: Array[Color] = [
	Color("ff9c46"), Color("8abaff"), Color("6fe8a6"), Color("71daff"), Color("fff0d3")
]

static var selected: int = 0

var _preview: DeliveryStage
var _list: VBoxContainer = VBoxContainer.new()
var _buttons: Array[Button] = []


func _ready() -> void:
	PlayerActions.shipped(true).install()
	PlayerSettings.shared().apply()
	InputTap.mount(get_tree())
	@warning_ignore("return_value_discarded")
	PlayerActions.install_menu_pad()
	var ui: CanvasLayer = CanvasLayer.new()
	ui.layer = 15
	add_child(ui)
	var left: PanelContainer = PanelContainer.new()
	ui.add_child(left)
	left.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	left.custom_minimum_size.x = 322
	left.add_theme_stylebox_override(&"panel", TestMenuStyle.plate(Color(DeliveryHud.INK, .95)))
	var center: CenterContainer = CenterContainer.new()
	left.add_child(center)
	_list.add_theme_constant_override(&"separation", 14)
	center.add_child(_list)
	_list.add_child(TestMenuStyle.label(tr(&"MENU__TITLE"), 18, DeliveryHud.AMBER))
	_list.add_child(TestMenuStyle.label(tr(&"DELIVERY__TITLE"), 31, DeliveryHud.PAPER))
	_list.add_child(TestMenuStyle.label(tr(&"DELIVERY__STYLE"), 17, DeliveryHud.PAPER))
	for i: int in IDS.size():
		_add_choice(i)
	var hint: Label = TestMenuStyle.label(tr(&"DELIVERY__DETAIL"), 16, DeliveryHud.PAPER)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(267, 85)
	_list.add_child(hint)
	var back: Button = TestMenuStyle.small_button(tr(&"DELIVERY__QUIT"))
	@warning_ignore("return_value_discarded")
	back.pressed.connect(_leave)
	_list.add_child(back)
	_buttons[selected].grab_focus.call_deferred()


func _add_choice(i: int) -> void:
	var b: Button = TestMenuStyle.small_button("%s     %s" % [NUMBERS[i], tr(TITLES[i])])
	b.custom_minimum_size = Vector2(280, 57)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_color_override(&"font_color", COLORS[i])
	@warning_ignore("return_value_discarded")
	b.focus_entered.connect(_show_style.bind(i))
	@warning_ignore("return_value_discarded")
	b.mouse_entered.connect(b.grab_focus)
	@warning_ignore("return_value_discarded")
	b.pressed.connect(_start.bind(i))
	_list.add_child(b)
	_buttons.append(b)


func _path(i: int) -> String:
	return "res://dev/servo3d/%s.tscn" % IDS[i]


func _show_style(i: int) -> void:
	if _preview != null:
		if i == selected:
			return
		remove_child(_preview)
		_preview.queue_free()
	selected = i
	var sc: PackedScene = load(_path(i))
	_preview = sc.instantiate() as DeliveryStage
	_preview.preview = true
	add_child(_preview)


func _start(i: int) -> void:
	selected = i
	TestModeLaunch.open_scene(get_tree(), _path(i))


func _leave() -> void:
	TestModeLaunch.back_to_menu(get_tree())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_leave()
