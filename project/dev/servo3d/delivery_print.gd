class_name DeliveryPrint
extends Control
## A short sound effect on the page margin for decisive contacts. The playfield stays clear.
const INK: Color = Color("15162d")
const STOCK: Color = Color("fff3d6")
const RED: Color = Color("f1373f")
const GOLD: Color = Color("ffbe2e")
const MINT: Color = Color("31f2d1")
const LIFE: int = 32
var _age: int = LIFE
var _word: String
var _letters: FontVariation = FontVariation.new()
var _left: bool
var _color: Color
var _edge: PackedVector2Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letters.base_font = ThemeDB.fallback_font
	_letters.variation_embolden = 1.65
	_letters.variation_transform = Transform2D(Vector2(.83, 0), Vector2(-.215, 1.1), Vector2.ZERO)
	for i: int in 38:
		var theta: float = i * TAU / 38.
		var r: float = .57 if i % 2 else 1.02 + .26 * sin(i * 13.4)
		@warning_ignore("return_value_discarded")
		_edge.append(Vector2(116 * cos(theta), 78 * sin(theta)) * r)


func mark(d: DeliveryDuel) -> void:
	if d.tick < d.INTRO:
		return
	if _age <= LIFE:
		_age += 1
		queue_redraw()
	if &"win" in d.cues:
		_stamp(&"DELIVERY__CRASH", GOLD, false)
	elif &"phase" in d.cues:
		_stamp(&"DELIVERY__CLACK", GOLD, true)
	elif &"break" in d.cues:
		_stamp(&"DELIVERY__CRACK", GOLD, false)
	elif &"slam" in d.cues:
		_stamp(&"DELIVERY__BOOM", MINT, true)
	elif &"counter" in d.cues and d.move.id == &"drop":
		_stamp(&"DELIVERY__CLANG", MINT, false)


func _stamp(key: StringName, color: Color, left: bool) -> void:
	_age = 0
	_word = tr(key)
	_color = color
	_left = left
	queue_redraw()


func _draw() -> void:
	if _age >= LIFE:
		return
	var zoom: float = .81 + .31 * smoothstep(0., 3., _age) - .12 * smoothstep(3., 7., _age)
	zoom *= 1. - smoothstep(27., 32., _age)
	var tilt: float = -.23 + .035 * sin(minf(PI, _age * .48))
	var at: Vector2 = size * Vector2(.153 if _left else .839, .33)
	at.y -= _age * .76
	draw_set_transform(at, tilt, Vector2.ONE * zoom)
	draw_colored_polygon(_edge, INK)
	draw_set_transform(at, tilt, Vector2.ONE * zoom * .905)
	draw_colored_polygon(_edge, STOCK)
	draw_set_transform(at, tilt, Vector2.ONE * zoom * .79)
	draw_colored_polygon(_edge, RED)
	_wordmark(at, tilt, zoom)
	draw_set_transform(Vector2.ZERO)


func _wordmark(at: Vector2, tilt: float, zoom: float) -> void:
	# Two passes keep adjacent outlines connected and the counters open.
	var n: int = _word.length()
	var advance: float = minf(36., 201. / maxi(1, n))
	for pass_id: int in 2:
		for i: int in n:
			var offset: float = i - (n - 1) * .5
			var x: float = advance * offset
			var y: float = 15. + offset * offset * .97
			var pos: Vector2 = at + Vector2(x, y).rotated(tilt) * zoom
			var skew: float = tilt + offset * .054
			var scale_at: float = zoom * (1.14 - absf(offset) * .055)
			draw_set_transform(pos, skew, Vector2.ONE * scale_at)
			var glyph: String = _word.substr(i, 1)
			var px: int = roundi(advance * 1.37)
			if not pass_id:
				_letters_line(glyph, px)
			else:
				draw_string(
					_letters, Vector2(-40, 0), glyph, HORIZONTAL_ALIGNMENT_CENTER, 80, px, _color
				)


func _letters_line(glyph: String, px: int) -> void:
	draw_string_outline(
		_letters, Vector2(-42, 6), glyph, HORIZONTAL_ALIGNMENT_CENTER, 80, px, 10, INK
	)
	draw_string_outline(
		_letters, Vector2(-40, 0), glyph, HORIZONTAL_ALIGNMENT_CENTER, 80, px, 7, INK
	)
