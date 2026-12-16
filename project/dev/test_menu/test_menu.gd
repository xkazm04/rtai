extends Control
## n36 test menu (dev only): pick a test mode. Survival (the open yard), Waves (the gauntlet
## street) and the Shooting range (every enemy kind as a standing dummy), plus the seed, the
## settings card (Quest1SettingsPanel over PlayerSettings.shared()) and Quit. Mouse or keyboard
## (arrows / Tab, Enter; 1-5 open a mode; Esc / pad B closes the settings card, else quits, asking
## first with ux_pause_menu on). The choice
## goes through TestModeLaunch; the mode comes back here on Esc or when its run ends.

const KNOWN_FLAGS: PackedStringArray = []
const BACKDROP: Texture2D = preload("res://features/menus/art/d5/loading_rivet.png")
const MODES: Array[Array] = [
	[TestModeLaunch.SURVIVAL, &"MENU__MODE_SURVIVAL", &"MENU__MODE_SURVIVAL_HINT"],
	[TestModeLaunch.WAVES, &"MENU__MODE_WAVES", &"MENU__MODE_WAVES_HINT"],
	[TestModeLaunch.RANGE, &"MENU__MODE_RANGE", &"MENU__MODE_RANGE_HINT"],
	[TestModeLaunch.ARENA, &"MENU__MODE_ARENA", &"MENU__MODE_ARENA_HINT"],  # UX-16 (C2 a)
	[TestModeLaunch.CITY, &"MENU__MODE_CITY", &"MENU__MODE_CITY_HINT"],  # area 07's city drive
]
const SEED_MAX: int = 9999

static var seed_value: int = 1

var mode_buttons: Array[Button] = []
var settings_card: PanelContainer
var _seed_label: Label
var _column: VBoxContainer
var _stack: MenuStack = MenuStack.new()


func _ready() -> void:
	TestModeLaunch.clear()
	# The game's actions (the settings card names their keys; Esc is `pause` in a mode) with the
	# player's rebinds and volume applied.
	PlayerActions.shipped(true).install()
	PlayerSettings.shared().apply()
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var back: TextureRect = TextureRect.new()
	back.texture = BACKDROP
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	_build_column()
	settings_card = TestMenuStyle.settings_card(_close_settings)
	add_child(settings_card)
	add_child(_stack)
	mode_buttons[0].grab_focus.call_deferred()


func _build_column() -> void:
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override(
			"margin_" + side, 24 if side in ["top", "bottom"] else 56
		)
	add_child(margin)
	var plate: PanelContainer = PanelContainer.new()
	plate.add_theme_stylebox_override(&"panel", TestMenuStyle.plate())
	plate.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	plate.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	plate.custom_minimum_size = Vector2(430, 0)
	margin.add_child(plate)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override(&"separation", 6)
	plate.add_child(_column)
	_column.add_child(TestMenuStyle.label(tr(&"MENU__TITLE"), 15, Ink.CREAM.darkened(0.25)))
	_column.add_child(TestMenuStyle.label(tr(&"MENU__TEST_MODE"), 40, Ink.CREAM))
	for i: int in MODES.size():
		var row: Array = MODES[i]
		var title: StringName = row[1]
		var hint: StringName = row[2]
		var b: Button = TestMenuStyle.mode_button("%d  %s" % [i + 1, tr(title)], tr(hint))
		@warning_ignore("return_value_discarded")
		b.pressed.connect(open_mode.bind(i))
		_column.add_child(b)
		mode_buttons.append(b)
	_column.add_child(_seed_row())
	_column.add_child(_experiments())
	var settings: Button = TestMenuStyle.small_button(tr(&"MENU__SETTINGS"))
	@warning_ignore("return_value_discarded")
	settings.pressed.connect(open_settings)
	_column.add_child(settings)
	var quit: Button = TestMenuStyle.small_button(tr(&"MENU__QUIT"))
	@warning_ignore("return_value_discarded")
	quit.pressed.connect(func() -> void: get_tree().quit())
	_column.add_child(quit)


func _experiments() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	var workshop: Button = _workshop_button()
	workshop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(workshop)
	var servo: Button = TestMenuStyle.small_button(tr(&"DELIVERY__MENU"))
	servo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	@warning_ignore("return_value_discarded")
	servo.pressed.connect(func() -> void: TestModeLaunch.open_scene(get_tree(), DeliveryPause.MENU))
	row.add_child(servo)
	return row


func _workshop_button() -> Button:
	var b: Button = TestMenuStyle.small_button(tr(&"MENU__WORKSHOP"))
	@warning_ignore("return_value_discarded")
	b.pressed.connect(
		func() -> void: TestModeLaunch.open_scene(get_tree(), TestModeLaunch.WORKSHOP)
	)
	return b


func _seed_row() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 8)
	_seed_label = TestMenuStyle.label("", 18, Ink.CREAM)
	_seed_label.custom_minimum_size.x = 200
	row.add_child(_seed_label)
	for spec: Array in [["-", -1], ["+", 1]]:
		var b: Button = TestMenuStyle.small_button(str(spec[0]))
		b.custom_minimum_size.x = 48
		var delta: int = spec[1]
		@warning_ignore("return_value_discarded")
		b.pressed.connect(step_seed.bind(delta))
		row.add_child(b)
	_show_seed()
	return row


func step_seed(delta: int) -> void:
	seed_value = clampi(seed_value + delta, 0, SEED_MAX)
	_show_seed()


func _show_seed() -> void:
	_seed_label.text = tr(&"MENU__SEED").format({"seed": seed_value})


## Hands mode `i` its flags and opens it.
func open_mode(i: int) -> void:
	var path: String = MODES[i][0]
	TestModeLaunch.choose(path, seed_value)
	Log.info("test-menu", "open %s %s" % [path, " ".join(TestModeLaunch.flags)])
	if is_inside_tree():
		get_tree().change_scene_to_file.call_deferred(path)


## UX-02: quitting from the menu asks first (No is focused).
func ask_quit() -> void:
	if _stack.is_open():
		return
	var ask: ConfirmPage = ConfirmPage.new(Loc.t(&"MENU__QUIT_ASK"))
	@warning_ignore("return_value_discarded")
	ask.answered.connect(_quit_if)
	_stack.push(ask)


func _quit_if(yes: bool) -> void:
	if yes:
		get_tree().quit()


func open_settings() -> void:
	if SettingsStore.shared().b(&"ux_pause_menu"):  # UX-06: the generated options page
		_stack.push(OptionsPage.new(SettingsStore.shared(), DeviceProfile.shared().is_handheld()))
		return
	settings_card.show()
	var first: Control = settings_card.find_next_valid_focus()
	if first != null:
		first.grab_focus()


func _close_settings() -> void:
	settings_card.hide()
	mode_buttons[0].grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed(&"ui_cancel"):  # Esc or pad B (UX-02: n36 read keys only)
		get_viewport().set_input_as_handled()
		if settings_card.visible:
			_close_settings()
		elif SettingsStore.shared().b(&"ux_pause_menu"):
			ask_quit()
		else:
			get_tree().quit()
		return
	if not event is InputEventKey:
		return
	var digit: int = TestMenuStyle.digit_of(event as InputEventKey)
	if not settings_card.visible and digit >= 1 and digit <= MODES.size():
		get_viewport().set_input_as_handled()
		open_mode(digit - 1)
