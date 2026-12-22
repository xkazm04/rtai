class_name TapeBanner
extends CanvasLayer
## Over a playing tape: the rule it breaks, the tick, and the fault's own words once it happened.

const SIZE_PX: int = 20

var deck: TapeDeck
var session: GauntletSession
var _label: Label = Label.new()


func _init(p_deck: TapeDeck, p_session: GauntletSession) -> void:
	deck = p_deck
	session = p_session
	layer = 100


func _ready() -> void:
	_label.position = Vector2(24, 132)
	_label.add_theme_font_size_override(&"font_size", SIZE_PX)
	_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_label.add_theme_constant_override(&"outline_size", 8)
	add_child(_label)


func _process(_delta: float) -> void:
	var tick: int = session.tick()
	var at: int = str(deck.fault.get("tick", deck.log.ticks)).to_int()
	var text: String = "tape seed %d  tick %d / %d" % [deck.log.master_seed, tick, deck.log.ticks]
	if not deck.fault.is_empty():
		text += "\n%s: %s" % [deck.fault.get("rule", ""), deck.fault.get("subject", "")]
		if tick > at:
			text += "\n%s" % deck.fault.get("detail", "")
	_label.text = text
