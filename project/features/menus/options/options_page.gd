class_name OptionsPage
extends MenuPage
## The options screen (UX-06), generated from settings.json: one tab per `tabs` entry, one
## OptionRow per key whose ui block names the tab (by `order`; a `rows: desktop|handheld` key
## shows only on that device row). LB / RB (menu_tab_prev/next) switch tabs, the scroll follows the
## focus, "Reset this tab" asks first. The Controls tab adds the bindings
## under its rows (ControlsTab, UX-08). A new key with a ui block
## appears here with no code.

var store: SettingsStore = null
var tab: int = 0
var tabs: TabBar = TabBar.new()
var rows_box: VBoxContainer = VBoxContainer.new()
var scroll: ScrollContainer = ScrollContainer.new()
var handheld: bool = false


func _init(p_store: SettingsStore = SettingsStore.shared(), p_handheld: bool = false) -> void:
	super(&"options")
	store = p_store
	handheld = p_handheld
	custom_minimum_size = Vector2(760, 0)
	@warning_ignore("return_value_discarded")
	add_title(Loc.t(&"MENU__OPTIONS"))
	for t: String in store.keys.tabs:
		tabs.add_tab(Loc.t(StringName("SETTINGS__TAB__" + t.to_upper())))
	tabs.focus_mode = Control.FOCUS_NONE
	tabs.clip_tabs = false  # every tab name shows (the stills cut "Gameplay & HUD" at 620 px)
	column.add_child(tabs)
	scroll.custom_minimum_size = Vector2(0, 420)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows_box)
	column.add_child(scroll)
	column.add_child(FooterHints.new())
	show_tab(0)


## The ids on tab `i`, in order, for this device row.
func ids_on(i: int) -> Array[StringName]:
	var name: String = store.keys.tabs[i]
	var found: Array[Array] = []
	for id: StringName in store.keys.ids:
		var ui: Dictionary = store.keys.rows[id].get("ui", {})
		if str(ui.get("tab", "")) != name or not _for_row(str(ui.get("rows", ""))):
			continue
		var order: float = ui.get("order", 0)
		found.append([order, id])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var out: Array[StringName] = []
	for pair: Array in found:
		out.append(pair[1])
	return out


func show_tab(i: int) -> void:
	tab = posmod(i, store.keys.tabs.size())
	tabs.current_tab = tab
	for c: Node in rows_box.get_children():
		rows_box.remove_child(c)
		c.queue_free()
	for id: StringName in ids_on(tab):
		rows_box.add_child(OptionRow.for_key(store, id))
	if store.keys.tabs[tab] == "controls":  # UX-08: the bindings (read-only on handheld rows)
		rows_box.add_child(ControlsTab.build(store, handheld, stack))
	var reset: Button = Button.new()
	reset.text = Loc.t(&"SETTINGS__RESET_TAB")
	reset.focus_mode = Control.FOCUS_ALL
	@warning_ignore("return_value_discarded")
	reset.pressed.connect(ask_reset)
	rows_box.add_child(reset)
	var first: Control = first_focus()
	if first != null and first.is_inside_tree():
		first.grab_focus()


## menu_tab_prev / next from the stack.
func tab_step(dir: int) -> void:
	show_tab(tab + dir)


func first_focus() -> Control:
	for c: Node in rows_box.get_children():
		var ctl: Control = c as Control
		if ctl != null and ctl.focus_mode == Control.FOCUS_ALL:
			return ctl
	return null


func ask_reset() -> void:
	var ask: ConfirmPage = ConfirmPage.new(Loc.t(&"SETTINGS__RESET_ASK"))
	@warning_ignore("return_value_discarded")
	ask.answered.connect(_reset_if)
	if stack != null:
		stack.push(ask)


func reset_tab() -> void:
	for id: StringName in ids_on(tab):
		store.reset(id)
	show_tab(tab)


func _reset_if(yes: bool) -> void:
	if yes:
		reset_tab()


func _for_row(rows: String) -> bool:
	return rows == "" or (rows == "handheld") == handheld
