extends Node
## A preview uses the same scene as the fight. Never step combat while choosing a treatment.
const STAGE: String = "res://dev/boss3d/duel_stage_3d.tscn"
const COLORS: Dictionary[StringName, Color] = {
	&"carbon": Color("ff9c46"),
	&"night": Color("8abaff"),
	&"express": Color("71daff"),
	&"edition": Color("fff0d3")
}

var _gear: Button
var _boss: Button
var _hint: Label
var _title: Label
var _preview: DuelStage3D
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
	left.add_theme_stylebox_override(&"panel", TestMenuStyle.plate(Color(DuelHud3D.INK, .95)))
	var center: CenterContainer = CenterContainer.new()
	left.add_child(center)
	_list.add_theme_constant_override(&"separation", 10)
	center.add_child(_list)
	_choices()
	_select()
	_buttons[_selected()].grab_focus.call_deferred()


func _choices() -> void:
	_title = TestMenuStyle.label("", 29, DuelHud3D.PAPER)
	_list.add_child(TestMenuStyle.label(tr(&"MENU__TITLE"), 18, DuelHud3D.AMBER))
	_list.add_child(_title)
	_boss = TestMenuStyle.small_button("")
	@warning_ignore("return_value_discarded")
	_boss.pressed.connect(_switch_boss)
	_list.add_child(_boss)
	_gear = TestMenuStyle.small_button("")
	_gear.add_theme_color_override(&"font_color", DuelHud3D.SOUL)
	@warning_ignore("return_value_discarded")
	_gear.pressed.connect(_switch_gear.bind(1))
	_list.add_child(_gear)
	_list.add_child(TestMenuStyle.label(tr(&"DELIVERY__STYLE"), 17, DuelHud3D.PAPER))
	for id: StringName in DuelCatalog3D.STYLES:
		_add_choice(id)
	_hint = TestMenuStyle.label("", 16, DuelHud3D.PAPER)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.custom_minimum_size = Vector2(267, 85)
	_list.add_child(_hint)
	var back: Button = TestMenuStyle.small_button(tr(&"DELIVERY__QUIT"))
	@warning_ignore("return_value_discarded")
	back.pressed.connect(_leave)
	_list.add_child(back)


func _switch_gear(direction: int) -> void:
	var list: Array[StringName] = ServoSpec3D.IDS
	var index: int = posmod(list.find(DuelCatalog3D.selected_weapon) + direction, list.size())
	DuelCatalog3D.selected_weapon = list[index]
	_select()


func _selected() -> int:
	return DuelCatalog3D.STYLES.keys().find(DuelCatalog3D.selected_art)


func _switch_boss() -> void:
	var ids: Array = DuelScore3D.catalog().keys()
	var index: int = (ids.find(DuelCatalog3D.selected_boss) + 1) % ids.size()
	DuelCatalog3D.selected_boss = ids[index]
	DuelCatalog3D.selected_art = &""
	_select()


func _select() -> void:
	var boss: DuelScore3D = DuelScore3D.catalog()[DuelCatalog3D.selected_boss]
	_title.text = tr(boss.label(&"TITLE"))
	_boss.text = tr(&"DUEL__OPPONENT").format({"name": tr(boss.label(&"BOSS"))})
	_hint.text = tr(boss.label(&"DETAIL"))
	_gear.visible = boss.id == &"servo"
	if _gear.visible:
		var id: StringName = DuelCatalog3D.selected_weapon
		_gear.text = tr(&"SERVO__KIT").format({"name": tr(ServoPlate3D.NAME[id])})
		_hint.text = tr(ServoPlate3D.DETAIL[id])
	if DuelCatalog3D.selected_art.is_empty():
		DuelCatalog3D.selected_art = boss.style
	_show_style(DuelCatalog3D.selected_art)


func _add_choice(id: StringName) -> void:
	var title: String = tr(DuelCatalog3D.TITLES[id])
	var b: Button = TestMenuStyle.small_button("%s     %s" % [DuelCatalog3D.NUMBERS[id], title])
	b.custom_minimum_size = Vector2(280, 52)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var color: Color = COLORS.get(id, DuelHud3D.PAPER)
	b.add_theme_color_override(&"font_color", color)
	@warning_ignore("return_value_discarded")
	b.focus_entered.connect(_show_style.bind(id))
	@warning_ignore("return_value_discarded")
	b.mouse_entered.connect(b.grab_focus)
	@warning_ignore("return_value_discarded")
	b.pressed.connect(_start.bind(id))
	_list.add_child(b)
	_buttons.append(b)


func _show_style(id: StringName) -> void:
	if _preview:
		if (
			id == _preview.art
			and _preview.boss_id == DuelCatalog3D.selected_boss
			and _preview.weapon == DuelCatalog3D.selected_weapon
		):
			return
		remove_child(_preview)
		_preview.queue_free()
	DuelCatalog3D.selected_art = id
	_preview = DuelStage3D.new()
	_preview.preview = true
	add_child(_preview)
	for i: int in _buttons.size():
		_buttons[i].modulate = Color.WHITE if i == _selected() else Color(.77, .77, .84)


func _start(id: StringName) -> void:
	DuelCatalog3D.selected_art = id
	TestModeLaunch.open_scene(get_tree(), STAGE)


func _leave() -> void:
	TestModeLaunch.back_to_menu(get_tree())


func _unhandled_input(event: InputEvent) -> void:
	if _gear.visible:
		if event.is_action_pressed(&"ui_left"):
			_switch_gear(-1)
		elif event.is_action_pressed(&"ui_right"):
			_switch_gear(1)
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_leave()
