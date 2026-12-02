extends Control
## wk 02 CL-13: the workshop (dev scene). Lists progression.json's rows with cost and owned
## state and a buy button each; the loadout chooser lists the known weapons and the ghost
## chooser the forms. Reads and writes Save.progress() (the stored ledger, as --meta=on does).
## Opened on its own (tools/dev/run.mjs workshop_panel --windowed); area 06 links it from the
## test menu and the run-end card.

var book: ProgressLedger
var ladder: UnlockLadder = UnlockLadder.shipped()
var _list: VBoxContainer
var _salvage: Label


func _ready() -> void:
	Loc.boot()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.075, 0.065, 0.085)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override(&"separation", 8)
	center.add_child(_list)
	book = ProgressLedger.shipped().from_dict(Save.progress().read())
	refresh()


func refresh() -> void:
	for child: Node in _list.get_children():
		child.queue_free()
	_salvage = _label(Loc.t(&"WORKSHOP__SALVAGE", {"salvage": book.salvage}), 28)
	for r: Dictionary in ladder.rows:
		_row(str(r["id"]))
	_chooser("loadout", book.known_weapons, "loadout_slot")
	_chooser("ghost", ["dent", "kerf", "ohm", "tonnage"], "ghost_start")


func buy(id: String) -> bool:
	if not ladder.buy(book, id):
		return false
	@warning_ignore("return_value_discarded")
	Save.progress().save(book.to_dict())
	Save.progress().flush()
	refresh()
	return true


func choose(key: String, value: String) -> void:
	book.choices[key] = value
	@warning_ignore("return_value_discarded")
	Save.progress().save(book.to_dict())
	Save.progress().flush()
	refresh()


func _row(id: String) -> void:
	var line: HBoxContainer = HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 12)
	var title: Label = _label(Loc.t(StringName("PROGRESS__ROW__" + id.to_upper())), 20, line)
	title.custom_minimum_size = Vector2(260, 0)
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(180, 34)
	if book.owned.has(id):
		b.text = Loc.t(&"WORKSHOP__OWNED")
		b.disabled = true
	else:
		b.text = Loc.t(&"WORKSHOP__BUY", {"cost": ladder.cost(id)})
		b.disabled = not ladder.can_buy(book, id)
		@warning_ignore("return_value_discarded")
		b.pressed.connect(func() -> void: buy(id))
	line.add_child(b)
	_list.add_child(line)


func _chooser(key: String, options: Array, needs: String) -> void:
	if not book.owned.has(needs) or options.is_empty():
		return
	var line: HBoxContainer = HBoxContainer.new()
	@warning_ignore("return_value_discarded")
	_label(Loc.t(StringName("WORKSHOP__CHOOSE_" + key.to_upper())), 20, line)
	for raw: Variant in options:
		var value: String = str(raw)
		var b: Button = Button.new()
		b.text = value.replace("_", " ")
		b.toggle_mode = true
		b.button_pressed = str(book.choices.get(key, "")) == value
		@warning_ignore("return_value_discarded")
		b.pressed.connect(func() -> void: choose(key, value))
		line.add_child(b)
	_list.add_child(line)


func _label(text: String, size_px: int, parent: Node = null) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override(&"font_size", size_px)
	(parent if parent != null else _list).add_child(l)
	return l
