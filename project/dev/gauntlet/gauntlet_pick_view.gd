class_name GauntletPickView
extends ColorRect
## Modal between-wave selection. Commit on release so a held slot key cannot switch the grant.

var waves: GauntletWaves
var pilot: GauntletPilot
## Ticks the world runs after the clear before the first offer's cards show (0 = at once).
var hold_ticks: int = 0
## Negative hold_ticks samples the wave's death state until it releases the offer.
var live_hold: LastKillHold
var _hold_left: int = 0
var _frames: int
var _cards: HBoxContainer
var _caption: Label
var _intel: Label  # wk 02 CL-06: the boss banner under the caption
var _spends: PickSpendBar  # wk 02 CL-10: re-roll and second card (purse runs)
var _art: HudArt = HudArt.new()
var _feed: HudFeed = HudFeed.new()
var _selected_slot: int = -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color(0.075, 0.065, 0.085, 0.73)
	var center: Control = preload("gauntlet_offers_layout.tscn").instantiate() as Control
	add_child(center)
	_cards = center.get_node(^"Stack/Cards") as HBoxContainer
	_caption = center.get_node(^"Stack/Caption") as Label
	_intel = _caption.duplicate() as Label
	_intel.name = "Intel"
	_intel.hide()
	_caption.add_sibling(_intel)
	_intel.add_theme_stylebox_override(&"normal", UiTheme.banner_box())  # 06's style pass
	_intel.add_theme_color_override(&"font_color", UiTheme.PAPER)
	_spends = PickSpendBar.mount(center.get_node(^"Stack") as Control, waves)
	_spends.theme = UiTheme.shared()  # 06: the menu shell's ink and paper buttons
	@warning_ignore("return_value_discarded")
	waves.pick_offered.connect(_present)
	hide()
	# wk 02 CL-03: only hold 0 freezes the world on the clear tick, as the headless batch does.
	var parity: String = "yes" if hold_ticks == 0 else "no"
	Log.info("gauntlet", "pick-hold: %d (batch parity: %s)" % [hold_ticks, parity])


func watch_deaths(session: GauntletSession, cast: ArenaRigs = null) -> void:
	live_hold = LastKillHold.new()
	live_hold.attach(session)
	if cast != null:
		live_hold.rig_lookup = func(id: int) -> CutRig: return RobotShutdownFx.rig_for(cast, id)


func _present(ids: Array[StringName]) -> void:
	for child: Node in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()
	_frames = 0
	_selected_slot = -1
	_hold_left = 0 if visible else hold_ticks  # a stacked pick follows its own cards
	if _hold_left < 0:
		live_hold.begin()
	_caption.text = tr("GAUNTLET__CLEARED").format({"wave": waves.pick_wave()})
	if waves.owed_total > 1:
		var count: Dictionary = {"index": waves.owed_index, "total": waves.owed_total}
		_caption.text += "\n" + tr("GAUNTLET__PICK_OF").format(count)
	var boss: StringName = PickBossIntel.boss(waves)
	_intel.text = PickBossIntel.text(boss)
	_intel.visible = not _intel.text.is_empty()
	for index: int in ids.size():
		var card: GauntletPickCard = GauntletPickCard.new()
		card.art = _art
		card.feed = _feed
		card.row = waves.draw.rows[ids[index]]
		card.intel_read = PickBossIntel.read(boss, card.row)
		_cards.add_child(card)
		if pilot == null:
			@warning_ignore("return_value_discarded")
			card.pressed.connect(_choose.bind(index))
		else:
			card.focus_mode = Control.FOCUS_NONE
			card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spends.refresh()
	if _hold_left == 0:
		_reveal()


## The cards wait while the last death plays: the gauntlet keeps stepping the world.
func holding() -> bool:
	return _hold_left != 0


func hold_step() -> void:
	if _hold_left < 0:
		if not live_hold.ready_to_show():
			return
		_hold_left = 0
	else:
		_hold_left -= 1
	if _hold_left == 0:
		_reveal()


func _reveal() -> void:
	show()
	if pilot == null:
		(_cards.get_child(0) as Button).grab_focus()


func advance() -> void:
	_frames += 1
	if _frames == 89:
		RestSpend.auto(waves, pilot, waves.purse())
	elif _frames == 90:
		_selected_slot = pilot.pick(waves.pending)
		for i: int in _cards.get_child_count():
			(_cards.get_child(i) as Button).modulate.a = 1.0 if i == _selected_slot else 0.48
	elif _frames == 120:
		_choose(_selected_slot)


func _choose(index: int) -> void:
	if waves.choose(index) and waves.pending.is_empty():
		hide()


func _input(event: InputEvent) -> void:
	if pilot != null or not is_visible_in_tree():
		return
	for i: int in _cards.get_child_count():
		var action: StringName = RivetCarry.SLOT_ACTIONS[i]
		if event.is_action_pressed(action):
			_selected_slot = i
		elif event.is_action_released(action) and _selected_slot == i:
			_choose(i)
		else:
			continue
		get_viewport().set_input_as_handled()
		return
