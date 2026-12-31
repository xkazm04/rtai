class_name MenuStack
extends CanvasLayer
## The menu page stack (UX-01) on the `menu` canvas (render_layers.json), processing while the
## tree is paused. push() shows a page over the others and focuses it; pop() closes the top page
## and gives focus back to the control that opened it; ui_cancel (Esc, pad B) cancels the top page
## (MenuPage.cancel: pop, or ask first). Pages under the top are hidden. A wash dims the game.
## `menu_tab_prev/next` reach the top page as `tab_step(-1/+1)` when it has one.

signal page_opened(id: StringName)
signal page_closed(id: StringName)

var pages: Array[MenuPage] = []
## Pages and the wash live under this; it is sized to the viewport over the UiScale factor.
var root: Control = Control.new()
var _openers: Array[Control] = []
var _wash: ColorRect = ColorRect.new()


func _init() -> void:
	name = &"MenuStack"
	layer = RenderLayers.canvas(&"menu")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_wash.color = UiTheme.WASH
	_wash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_wash.mouse_filter = Control.MOUSE_FILTER_STOP
	_wash.visible = false
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.add_child(_wash)


func _ready() -> void:
	var vp: Viewport = get_viewport()
	@warning_ignore("return_value_discarded")
	vp.size_changed.connect(fit)
	fit()
	@warning_ignore("return_value_discarded")
	MenuSound.attach(self)  # n45: a press is heard (--sound-gaps-n45)


## UiScale: the layer scales with the window when the mode draws unstretched (UX-01).
func fit() -> void:
	var k: float = UiScale.factor(get_window())
	scale = Vector2(k, k)
	root.size = get_viewport().get_visible_rect().size / k


func top() -> MenuPage:
	return pages.back() if not pages.is_empty() else null


func is_open() -> bool:
	return not pages.is_empty()


## Shows `page` on top, remembering the focused control to give focus back on pop.
func push(page: MenuPage) -> void:
	var vp: Viewport = get_viewport()
	_openers.append(vp.gui_get_focus_owner() if vp != null else null)
	if top() != null:
		top().hide()
	page.stack = self
	pages.append(page)
	root.add_child(page)
	_wash.visible = true
	_focus(page)
	page_opened.emit(page.page_id)


## Closes the top page; the one under it (if any) shows and the opener gets focus back.
func pop() -> void:
	if pages.is_empty():
		return
	var page: MenuPage = pages.pop_back()
	var opener: Control = _openers.pop_back()
	page.closed.emit()
	page_closed.emit(page.page_id)
	root.remove_child(page)
	page.queue_free()
	if top() != null:
		top().show()
	_wash.visible = not pages.is_empty()
	if is_instance_valid(opener) and opener.is_inside_tree() and opener.is_visible_in_tree():
		opener.grab_focus()
	elif top() != null:
		_focus(top())


func clear() -> void:
	while not pages.is_empty():
		pop()


func _focus(page: MenuPage) -> void:
	var first: Control = page.first_focus()
	if first != null and first.is_inside_tree():
		first.grab_focus()
	elif first != null:
		first.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	var page: MenuPage = top()
	if page == null or event.is_echo():
		return
	if event.is_action_pressed(&"ui_cancel"):
		_handled()
		page.cancel()
	elif _pressed(event, &"menu_tab_prev") and page.has_method(&"tab_step"):
		_handled()
		page.call(&"tab_step", -1)
	elif _pressed(event, &"menu_tab_next") and page.has_method(&"tab_step"):
		_handled()
		page.call(&"tab_step", 1)


static func _pressed(event: InputEvent, action: StringName) -> bool:
	return InputMap.has_action(action) and event.is_action_pressed(action)


func _handled() -> void:
	var vp: Viewport = get_viewport()
	if vp != null:
		vp.set_input_as_handled()
