class_name PickSpendBar
extends HBoxContainer
## wk 02 CL-10: the rest's two priced buttons under the pick cards (only with a purse): re-roll
## (also weapon slot key 4) and a second card. Disabled when the purse cannot afford them.

## 06: the pick screen's own actions (input_actions.json, menu group): re-roll R / pad Y, second
## card X / pad X. weapon_slot_4 (the old re-roll key) still works.
const REROLL_ACTION: StringName = &"card_reroll"
const EXTRA_ACTION: StringName = &"card_extra"
const OLD_REROLL_ACTION: StringName = &"weapon_slot_4"

var waves: GauntletWaves
var _reroll: Button
var _extra: Button


static func mount(stack: Control, w: GauntletWaves) -> PickSpendBar:
	var bar: PickSpendBar = PickSpendBar.new()
	bar.waves = w
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override(&"separation", 14)
	stack.add_child(bar)
	return bar


func _ready() -> void:
	_reroll = _button(_on_reroll)
	_extra = _button(_on_extra)
	refresh()


func _button(on_press: Callable) -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(220, 40)
	b.focus_mode = Control.FOCUS_NONE
	@warning_ignore("return_value_discarded")
	b.pressed.connect(on_press)
	add_child(b)
	return b


func refresh() -> void:
	var purse: RunPurse = waves.purse() if waves != null else null
	visible = purse != null
	if purse == null or _reroll == null:
		return
	var spend: RestSpend = waves.spend
	var pad: bool = GlyphPolicy.pad_prompts(InputDevice.shared().pad)
	_reroll.text = tr("GAUNTLET__REROLL").format({"price": spend.reroll_price(purse)})
	_reroll.text += "  [%s]" % ActionLabels.name_of(REROLL_ACTION, pad)  # 06: the key
	_reroll.disabled = not spend.can_reroll(purse)
	_extra.text = tr("GAUNTLET__EXTRA_PICK").format({"price": spend.extra_price(purse)})
	_extra.text += "  [%s]" % ActionLabels.name_of(EXTRA_ACTION, pad)
	_extra.disabled = not spend.can_buy_extra(purse, waves.pending.size())


func _on_reroll() -> void:
	@warning_ignore("return_value_discarded")
	waves.reroll()
	refresh()


func _on_extra() -> void:
	@warning_ignore("return_value_discarded")
	waves.buy_extra()
	refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not is_visible_in_tree():
		return
	if _released(event, REROLL_ACTION) or _released(event, OLD_REROLL_ACTION):
		_on_reroll()
		get_viewport().set_input_as_handled()
	elif _released(event, EXTRA_ACTION):
		_on_extra()
		get_viewport().set_input_as_handled()


static func _released(event: InputEvent, action: StringName) -> bool:
	return InputMap.has_action(action) and event.is_action_released(action)
