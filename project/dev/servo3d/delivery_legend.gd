class_name DeliveryLegend
extends Control
## Show the controls for one rotation, on device changes and while paused.
var _font: FontVariation = FontVariation.new()
var _pad: bool = false
var _help: String = ""
var _hide_at: int = 700


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font.base_font = ThemeDB.fallback_font
	_font.variation_embolden = .72


func sync(d: DeliveryDuel, pad: bool) -> void:
	if _pad != pad:
		_hide_at = maxi(_hide_at, d.tick + 360)
	visible = d.tick >= d.INTRO and d.tick < _hide_at and not d.ended()
	if _help.is_empty() or _pad != pad:
		device(pad)


func device(pad: bool) -> void:
	_pad = pad
	var text: String = tr(&"DELIVERY__PAD") if _pad else tr(&"DELIVERY__KEYS")
	_help = ActionLabels.with_keys(text, _pad)
	queue_redraw()


func _draw() -> void:
	if _help.is_empty():
		return
	var px: int = 16
	var words: String = _help.replace("[", "").replace("]", "")
	var w: float = _font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	if w > size.x - 100:
		px = maxi(10, floori((size.x - 100) * px / w))
		w = _font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var at: Vector2 = Vector2((size.x - w) * .5, size.y - 28)
	var a: Vector2 = at - Vector2(17, 21)
	var b: Vector2 = Vector2(w + 41, 0)
	var c: Vector2 = Vector2(-7, 32)
	draw_colored_polygon([a, a + b, a + b + c, a + c], Color(DeliveryHud.INK, .87))
	for part: String in _help.split("[", false):
		var key: String = part.get_slice("]", 0)
		var description: String = part.get_slice("]", 1)
		draw_string(_font, at, key, HORIZONTAL_ALIGNMENT_LEFT, -1, px, DeliveryHud.AMBER)
		at.x += _font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		draw_string(_font, at, description, HORIZONTAL_ALIGNMENT_LEFT, -1, px, DeliveryHud.PAPER)
		at.x += _font.get_string_size(description, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
