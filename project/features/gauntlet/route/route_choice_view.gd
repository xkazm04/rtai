class_name RouteChoiceView
extends ColorRect
## The choice of the road (n43 run): modal, after the cards. The act's map on top, one card per
## way on below. Same hands as the card screen: 1 / 2 / 3 or the pad's slot keys on release, the
## arrows and confirm, or a click. A bot's choice is shown before it is taken.

const SHOW_FRAMES: int = 90
const TAKE_FRAMES: int = 132
const RISE_S: float = 0.16
const SCRIM: Color = Color(0.075, 0.065, 0.085, 0.8)

var waves: RouteWaves
var pilot: GauntletPilot
var _strip: RouteStrip = RouteStrip.new()
var _cards: HBoxContainer = HBoxContainer.new()
var _heading: Label = Label.new()
var _art: HudArt = HudArt.new()
var _held: int = -1
var _frames: int = 0
var _choice: int = -1


## The road's screens over a windowed gauntlet: the goal slip, the marks and, with manual picks,
## this one. null when the run has no map (the flag is off).
static func mount(
	hud: CanvasLayer, fx: Node2D, cast: ArenaRigs, w: GauntletWaves, p_pilot: GauntletPilot
) -> RouteChoiceView:
	if not w is RouteWaves:
		return null
	@warning_ignore_start("return_value_discarded")
	var arena: CombatArena = cast.stage.arena
	RouteCallerKit.mount(fx, w as RouteWaves, cast)
	RouteGoalHud.mount(hud, w, arena).marks = RouteMarks.mount(fx, w, arena)
	@warning_ignore_restore("return_value_discarded")
	if not w.manual_picks:
		return null
	var view: RouteChoiceView = RouteChoiceView.new()
	view.waves = w as RouteWaves
	view.pilot = p_pilot
	hud.add_child(view)
	return view


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = SCRIM
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var stack: VBoxContainer = VBoxContainer.new()
	stack.add_theme_constant_override(&"separation", 14)
	center.add_child(stack)
	_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_heading.add_theme_color_override(&"font_color", UiTheme.PAPER)
	_heading.add_theme_font_size_override(&"font_size", 34)
	stack.add_child(_heading)
	_strip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(_strip)
	_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards.add_theme_constant_override(&"separation", 18)
	stack.add_child(_cards)
	@warning_ignore("return_value_discarded")
	waves.route_offered.connect(present)
	hide()


func present(ways: Array[RouteBlock]) -> void:
	for child: Node in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()
	_frames = 0
	_choice = -1
	_held = -1
	_heading.text = tr("ROUTE__HEADING").format({"wave": ways[0].wave})
	_strip.map = waves.map
	_strip.ways = ways
	_strip.walked = waves.walked()
	_strip.here = waves.here
	_strip.aimed = -1
	_strip.queue_redraw()
	for i: int in ways.size():
		_cards.add_child(_card(ways[i], i))
	show()
	if pilot == null:
		(_cards.get_child(0) as Button).grab_focus()
	_rise()


func _card(block: RouteBlock, i: int) -> RouteCard:
	var card: RouteCard = RouteCard.new()
	card.block = block
	card.slot = i
	card.art = _art
	card.roster = RouteRoster.at_first(block, waves.roster_of(block))
	card.plan = waves.plan_of(block)
	if pilot != null:
		card.focus_mode = Control.FOCUS_NONE
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return card
	@warning_ignore_start("return_value_discarded")
	card.pressed.connect(_choose.bind(i))
	card.focus_entered.connect(_aim.bind(i))
	card.mouse_entered.connect(card.grab_focus)
	@warning_ignore_restore("return_value_discarded")
	return card


func _aim(i: int) -> void:
	_strip.aimed = i


func _rise() -> void:
	for i: int in _cards.get_child_count():
		var card: Control = _cards.get_child(i)
		card.modulate.a = 0.0
		var tween: Tween = card.create_tween()
		@warning_ignore("return_value_discarded")
		tween.tween_property(card, ^"modulate:a", 1.0, RISE_S).set_delay(0.05 * i)


## A bot's frames on this screen (the gauntlet's frozen world calls it once a tick).
func advance() -> void:
	_frames += 1
	if _frames == SHOW_FRAMES:
		_choice = pilot.route(waves.ways)
		_strip.aimed = _choice
		for i: int in _cards.get_child_count():
			(_cards.get_child(i) as Control).modulate.a = 1.0 if i == _choice else 0.45
	elif _frames == TAKE_FRAMES:
		_choose(_choice)


func _choose(index: int) -> void:
	if waves.choose_route(index):
		hide()


func _input(event: InputEvent) -> void:
	if pilot != null or not is_visible_in_tree():
		return
	for i: int in _cards.get_child_count():
		var action: StringName = RivetCarry.SLOT_ACTIONS[i]
		if event.is_action_pressed(action):
			_held = i
			(_cards.get_child(i) as Button).grab_focus()
		elif event.is_action_released(action) and _held == i:
			_choose(i)
		else:
			continue
		get_viewport().set_input_as_handled()
		return
