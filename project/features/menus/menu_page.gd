class_name MenuPage
extends PanelContainer
## One page on a MenuStack (UX-01): a themed plate with a column of rows. A page never opens
## without focus: `first_focus()` names the control the stack focuses (default: the first
## focusable row). `cancel()` is what ui_cancel (Esc, pad B) does: pop by default; a page that
## must ask first overrides it. Pages subclass this once (one inheritance level).

signal closed

var page_id: StringName = &"page"
var stack: MenuStack = null
var column: VBoxContainer = VBoxContainer.new()


func _init(p_id: StringName = &"page") -> void:
	page_id = p_id
	theme = UiTheme.shared()
	set_anchors_preset(Control.PRESET_CENTER)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	custom_minimum_size = Vector2(460, 0)
	process_mode = Node.PROCESS_MODE_ALWAYS
	column.add_theme_constant_override(&"separation", 10)
	add_child(column)


## The control that takes focus when the page opens or regains the top.
func first_focus() -> Control:
	for c: Node in column.find_children("*", "Control", true, false):
		var ctl: Control = c
		if ctl.focus_mode == Control.FOCUS_ALL and ctl.visible:
			return ctl
	return null


## ui_cancel on this page: pop it (a page that asks first overrides this).
func cancel() -> void:
	if stack != null:
		stack.pop()


func add_title(text: String) -> Label:
	var l: Label = UiTheme.label(text, UiTheme.TITLE_PX)
	column.add_child(l)
	return l


## A row button with `on_press`, in the theme.
func add_button(text: String, on_press: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(0, 44)
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	@warning_ignore("return_value_discarded")
	b.pressed.connect(on_press)
	column.add_child(b)
	return b


## The focusable controls in tree order (the focus-graph tests walk them).
func focusables() -> Array[Control]:
	var out: Array[Control] = []
	for c: Node in column.find_children("*", "Control", true, false):
		var ctl: Control = c
		if ctl.focus_mode == Control.FOCUS_ALL and ctl.visible:
			out.append(ctl)
	return out


## A page holding `content` (a settings panel) under `title`, with Back.
static func wrapping(title: String, content: Control) -> MenuPage:
	var page: MenuPage = MenuPage.new(&"options")
	@warning_ignore_start("return_value_discarded")
	page.add_title(title)
	content.process_mode = Node.PROCESS_MODE_ALWAYS
	page.column.add_child(content)
	page.add_button(Loc.t(&"MENU__BACK"), page.cancel)
	@warning_ignore_restore("return_value_discarded")
	return page
