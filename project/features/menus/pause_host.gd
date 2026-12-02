class_name PauseHost
extends Node
## Pause in a mode (UX-02): the `pause` action (Esc / P / pad Start) and, per the
## `pause_on_focus_loss` setting, losing window focus open the PausePage on its own MenuStack with
## the tree paused; Resume, ui_cancel or `pause` again resume. The mode supplies what Restart,
## Options and leave do (callables), so this node names no mode. Leaving or restarting unpauses
## first: a scene change while paused would start the next scene paused.

signal opened
signal resumed

var stack: MenuStack = MenuStack.new()
var leave_text: String = ""
var extra_rows: Array = []
## Each takes no arguments; an empty Callable hides nothing but does nothing.
var on_restart: Callable = Callable()
var on_leave: Callable = Callable()
var on_quit: Callable = Callable()
## Returns a MenuPage for Options (or null: the row does nothing).
var make_options: Callable = Callable()
## `pause_on_focus_loss` read through this (tests); "device" = handheld rows only.
var focus_policy: Callable = func() -> String:
	return SettingsStore.shared().s(&"pause_on_focus_loss")
var page: PausePage = null


func _init() -> void:
	name = &"PauseHost"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(stack)


func is_open() -> bool:
	return page != null


func open() -> void:
	if is_open():
		return
	_tree().paused = true
	page = PausePage.new(leave_text, extra_rows, on_restart.is_valid())
	_wire(page)
	stack.push(page)
	opened.emit()


func resume() -> void:
	if not is_open():
		return
	page = null
	stack.clear()
	_tree().paused = false
	resumed.emit()


func _wire(p: PausePage) -> void:
	@warning_ignore_start("return_value_discarded")
	p.resume_pressed.connect(resume)
	p.restart_pressed.connect(_then.bind(on_restart))
	p.leave_pressed.connect(_then.bind(on_leave))
	p.quit_pressed.connect(_then.bind(on_quit))
	p.options_pressed.connect(_options)
	@warning_ignore_restore("return_value_discarded")


## Resume (unpause), then run `action`.
func _then(action: Callable) -> void:
	resume()
	if action.is_valid():
		action.call()


func _options() -> void:
	if not make_options.is_valid():
		return
	var options: MenuPage = make_options.call()
	if options != null:
		stack.push(options)


func _unhandled_input(event: InputEvent) -> void:
	var action: StringName = &"pause" if InputMap.has_action(&"pause") else &"ui_cancel"
	if not event.is_action_pressed(action) or event.is_echo():
		return
	_handled()
	if is_open():
		resume()
	else:
		open()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and pauses_on_focus_loss():
		open()


func pauses_on_focus_loss() -> bool:
	var policy: String = focus_policy.call()
	if policy == "device":
		return DeviceProfile.shared().is_handheld()
	return policy == "on"


## The main loop's tree (a headless scenario drives nodes before the root enters it).
static func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _handled() -> void:
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.set_input_as_handled()
