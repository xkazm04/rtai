extends Node
## Exercise real mission lifetimes and focus using the same board a human opens.
## Navigate with mapped actions. No button signal shortcuts or edits to gameplay.
const Host = preload("res://dev/field/host.gd")
const Roster = preload("res://dev/field/roster.gd")
const OUTPUT: String = "res://../build/field/"
var _host := Host.new()
var _errors: Array[String] = []
var _scale: float
var _msaa: Viewport.MSAA
var _art: Viewport.MSAA
var _aspect: Window.ContentScaleAspect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_host.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_host)
	_walk.call_deferred()


func _walk() -> void:
	await _settle()
	await _capture("board")
	_scale = get_window().scaling_3d_scale
	_msaa = get_viewport().msaa_3d
	_art = get_viewport().msaa_2d
	_aspect = get_window().content_scale_aspect
	var played: int = 0
	for id: String in Roster.FOLDERS:
		if not Roster.available(id):
			continue
		if played:
			await _navigate(played)
		await _exercise(id)
		if not _errors.is_empty():
			break
		played += 1
	if played == 0 and _errors.is_empty():
		_errors.append("Empty board")
	for error: String in _errors:
		Log.warn("field", error)
	get_tree().quit(0 if _errors.is_empty() else 1)


func _exercise(id: String) -> void:
	if not _focused(id + " "):
		return
	await _tap(&"ui_accept")
	if not _host._game or not _host._game.can_process():
		_errors.append("Launch " + id)
		return
	var old: int = _host._game.get_instance_id()
	var shape: Input.MouseMode = Input.mouse_mode
	await _tap(&"pause")
	if not get_tree().paused or _host._game.can_process():
		_errors.append("Freeze " + id)
		return
	await _capture(id + "-pause")
	if id == "01":
		await _check_language()
	await _tap(&"pause")
	if get_tree().paused or Input.mouse_mode != shape:
		_errors.append("Resume " + id)
		return
	# Another test window may take focus at arbitrary times. Exercise the
	# human pause path explicitly between the two menu operations.
	_host._focus_lost()
	await _settle()
	if not get_tree().paused or _host._game.can_process():
		_errors.append("Lost focus " + id)
		return
	await _tap(&"ui_accept")
	if get_tree().paused or Input.mouse_mode != shape:
		_errors.append("Restore focus " + id)
		return
	await _restart(id, old)


func _check_language() -> void:
	var original: bool = Loc.joke
	for i: int in 3:
		await _tap(&"ui_down")
	if not _focused(tr(&"FIELD__RAW" if original else &"FIELD__MILD")):
		return
	await _tap(&"ui_accept")
	if Loc.joke == original or not get_tree().paused:
		_errors.append("Language selection")
	await _tap(&"ui_accept")
	if Loc.joke != original:
		_errors.append("Language restore")


func _restart(id: String, old: int) -> void:
	await _tap(&"pause")
	await _tap(&"ui_down")
	if not _focused(tr(&"DELIVERY__RESTART")):
		return
	await _tap(&"ui_accept")
	if not _host._game or old == _host._game.get_instance_id() or get_tree().paused:
		_errors.append("Retry " + id)
		return
	await _tap(&"pause")
	await _tap(&"ui_down")
	await _tap(&"ui_down")
	if not _focused(tr(&"FIELD__BACK")):
		return
	await _tap(&"ui_accept")
	if get_tree().paused or _host._game or not _host._ui.visible:
		_errors.append("Board " + id)
	elif _host._ui._focus != get_viewport().gui_get_focus_owner():
		_errors.append("Focus " + id)
	elif not _viewport_restored():
		_errors.append("Viewport " + id)
	elif get_viewport().msaa_2d != _art or get_window().content_scale_aspect != _aspect:
		_errors.append("Canvas " + id)
	elif is_instance_id_valid(old):
		_errors.append("Kept old game " + id)


func _viewport_restored() -> bool:
	return (
		get_viewport().msaa_3d == _msaa
		and is_equal_approx(get_window().scaling_3d_scale, _scale)
		and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
	)


func _navigate(played: int) -> void:
	if played % _host._ui.COLUMNS:
		await _tap(&"ui_right")
	else:
		for i: int in _host._ui.COLUMNS - 1:
			await _tap(&"ui_left")
		await _tap(&"ui_down")


func _focused(prefix: String) -> bool:
	var button: Button = get_viewport().gui_get_focus_owner() as Button
	if not button or not button.text.begins_with(prefix) or not button.is_visible_in_tree():
		_errors.append("Missing focus " + prefix)
		return false
	if not get_viewport().get_visible_rect().encloses(button.get_global_rect()):
		_errors.append("Clipped control " + prefix)
		return false
	return true


func _tap(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		get_viewport().push_input(event)
		await get_tree().process_frame
	await _settle()


func _settle() -> void:
	for i: int in 6:
		await get_tree().process_frame


func _capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	var path: String = ProjectSettings.globalize_path(OUTPUT + label + ".png")
	if get_viewport().get_texture().get_image().save_png(path) != OK:
		_errors.append("Capture " + label)
