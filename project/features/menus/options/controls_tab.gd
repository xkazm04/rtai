class_name ControlsTab
extends VBoxContainer
## The Controls tab's bindings (UX-08, owner call C5 a): per rebindable action a keys button and a
## pad button ("Dash  [Shift]  [B]"). Pressing one waits for the next key / mouse button or pad
## button / trigger (RebindModel; Esc or Start cancels, 5 s times out); a conflict in the same
## context asks to swap. Reset all asks first. On handheld rows it is a read-only list (Steam
## Input remaps there). The pause, menu and aim rows are never listed.

signal rebound(action: StringName)

const UNBOUND: String = "-"

var store: SettingsStore = null
var model: RebindModel = null
var handheld: bool = false
var stack: MenuStack = null
var prompt: Label = UiTheme.label("", UiTheme.SMALL_PX)
var _waiting: Button = null


static func build(p_store: SettingsStore, p_handheld: bool, p_stack: MenuStack) -> ControlsTab:
	var tab: ControlsTab = ControlsTab.new()
	tab.store = p_store
	tab.handheld = p_handheld
	tab.stack = p_stack
	tab.model = RebindModel.new(p_store, PlayerActions.shipped().rows)
	tab.process_mode = Node.PROCESS_MODE_ALWAYS
	tab.fill()
	return tab


func fill() -> void:
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()
	add_child(UiTheme.label(Loc.t(&"SETTINGS__BINDINGS"), UiTheme.HEADING_PX))
	for action: StringName in OptionsRows.actions():
		add_child(_row(action))
	if not handheld:
		var reset: Button = _button(Loc.t(&"SETTINGS__RESET_BINDINGS"))
		@warning_ignore("return_value_discarded")
		reset.pressed.connect(_ask_reset)
		add_child(reset)
	add_child(prompt)


func _row(action: StringName) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	var name: Label = UiTheme.label(ActionLabels.action_name(action), UiTheme.SMALL_PX)
	name.custom_minimum_size.x = 240
	row.add_child(name)
	for on_pad: bool in [false, true]:
		var text: String = binding_text(action, on_pad)
		if handheld or not model.can_rebind(action, on_pad):
			row.add_child(UiTheme.label(text, UiTheme.SMALL_PX))
			continue
		var b: Button = _button(text)
		@warning_ignore("return_value_discarded")
		b.pressed.connect(begin.bind(action, on_pad, b))
		row.add_child(b)
	return row


## "[Shift]", or "[-]" when nothing is bound (ActionLabels answers with the bare action id then).
static func binding_text(action: StringName, on_pad: bool) -> String:
	var label: String = ActionLabels.name_of(action, on_pad)
	return "[%s]" % (UNBOUND if label == String(action) else label)


func begin(action: StringName, on_pad: bool, button: Button) -> void:
	if model.begin(action, on_pad, Time.get_ticks_msec()):
		_waiting = button
		prompt.text = Loc.t(&"SETTINGS__PRESS_PAD" if on_pad else &"SETTINGS__PRESS_KEY")


func waiting() -> bool:
	return model.state == RebindModel.State.WAITING


func _input(event: InputEvent) -> void:
	if not waiting():
		return
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.set_input_as_handled()
	feed(event, Time.get_ticks_msec())


## One event into the capture (the tests drive it directly).
func feed(event: InputEvent, now_ms: int) -> void:
	match model.capture(event, now_ms):
		RebindModel.State.DONE:
			_finish()
		RebindModel.State.CANCELLED:
			prompt.text = ""
		RebindModel.State.CONFLICT:
			_ask_swap()


func _ask_swap() -> void:
	var q: String = Loc.t(
		&"SETTINGS__SWAP_ASK", {"other": ActionLabels.action_name(model.conflict_with)}
	)
	var ask: ConfirmPage = ConfirmPage.new(q)
	@warning_ignore("return_value_discarded")
	ask.answered.connect(_swap_if)
	if stack != null:
		stack.push(ask)


func _swap_if(yes: bool) -> void:
	if yes:
		model.swap()
		_finish()
	else:
		model.cancel()
		prompt.text = ""


func _ask_reset() -> void:
	var ask: ConfirmPage = ConfirmPage.new(Loc.t(&"SETTINGS__RESET_BINDINGS_ASK"))
	@warning_ignore("return_value_discarded")
	ask.answered.connect(func(yes: bool) -> void: _reset_all(yes))
	if stack != null:
		stack.push(ask)


func _reset_all(yes: bool) -> void:
	if yes:
		model.reset()
		fill()


func _finish() -> void:
	prompt.text = ""
	rebound.emit(model.action)
	fill()


func _button(text: String) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(120, 40)
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	return b
