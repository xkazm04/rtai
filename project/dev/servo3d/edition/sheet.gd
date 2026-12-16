extends Node2D
## Draw one 2× sheet during the 2D opener. Every impact reuses the same five ink impressions.
const SLOT := Vector2(320, 192)
const WORDS: Array[StringName] = [
	&"DELIVERY__CRASH",
	&"DELIVERY__CLACK",
	&"DELIVERY__CRACK",
	&"DELIVERY__BOOM",
	&"DELIVERY__CLANG"
]
const INK: Color = Color("201911")
const STOCK: Color = Color("ffedce")
const GOLD: Color = Color("ffbe37")
const MINT: Color = Color("71f9d8")
const PATHS: Dictionary[String, String] = {
	"K": "1009/601559",
	"L": "100859",
	"A": "093069/1655",
	"N": "09015960",
	"G": "61502003072958656535",
	"R": "1009/015062531569",
	"H": "1009/6069/0463",
	"C": "612002071958",
	"T": "0160/3029",
	"O": "205062684919070220",
	"M": "0910366069",
	"S": "61502003146567491908",
	"!": "5036/2928",
	"-": "1554",
}
var _word: String
var _color: Color
var _strokes: Array[PackedVector2Array] = []


func _draw() -> void:
	for i: int in WORDS.size():
		_word = tr(WORDS[i])
		_color = MINT if i >= 3 else GOLD
		_trace()
		_imprint(Vector2(SLOT.x, SLOT.y * (2 * i + 1)))


## Pen paths in a six-by-nine box. Slash lifts the nib.
func _trace() -> void:
	_strokes.clear()
	var n: int = _word.length()
	var advance: float = minf(38., 222. / maxi(1, n))
	for i: int in n:
		var glyph: String = _word[i]
		if not PATHS.has(glyph):
			_strokes.clear()
			return
		var gap: float = i - (n - 1) * .5
		var pos := Vector2(advance * gap, gap * gap * 1.13 + 2. * sin(7.7 * i))
		var tilt: float = gap * .049 + .064 * cos(i * 3.8)
		var unit := Vector2(advance * .12, 6.7 - .59 * absf(gap) + .66 * sin(i * 5.))
		for stroke: String in PATHS[glyph].split("/"):
			var points := PackedVector2Array()
			for k: int in range(0, stroke.length(), 2):
				var y: float = float(stroke[k + 1]) - 4.5
				var x: float = float(stroke[k]) - 3. - y * .21
				@warning_ignore("return_value_discarded")
				points.append(pos + (unit * Vector2(x, y)).rotated(tilt))
			_strokes.append(points)


func _imprint(at: Vector2) -> void:
	draw_set_transform(at, 0., Vector2.ONE * 2.)
	_splashes()
	if _strokes.is_empty():
		var base := Vector2(-114, 16)
		draw_string_outline(
			ThemeDB.fallback_font, base, _word, HORIZONTAL_ALIGNMENT_CENTER, 228, 39, 8, INK
		)
		draw_string(ThemeDB.fallback_font, base, _word, HORIZONTAL_ALIGNMENT_CENTER, 228, 39, STOCK)
		return
	_ink(23., STOCK)
	draw_set_transform(at + Vector2(-4, 8), 0., Vector2.ONE * 2.)
	_ink(18., INK)
	draw_set_transform(at, 0., Vector2.ONE * 2.)
	_ink(15., INK)
	_ink(7.7, _color)


func _ink(width: float, color: Color) -> void:
	for path: PackedVector2Array in _strokes:
		draw_polyline(path, color, width, true)
		for point: Vector2 in path:
			draw_circle(point, width * .5, color, true, -1., true)


func _splashes() -> void:
	for i: int in 24:
		var axis: Vector2 = Vector2.from_angle(2.4 * i)
		var spread := Vector2(109., 32.)
		var base: Vector2 = axis * spread * .78
		var end: Vector2 = axis * (spread + Vector2(24, 43) * (.61 + .39 * sin(i * 17.4)))
		var edge: Vector2 = axis.orthogonal() * (1. + i % 4)
		draw_colored_polygon([base - edge, base + edge, end], INK)
		if i % 3:
			draw_circle(end + axis * 5., .83 + .54 * (i % 5), INK, true, -1., true)
	var pull: PackedVector2Array = [Vector2(-111, 54), Vector2(-65, 40), Vector2(119, 36)]
	draw_colored_polygon(pull, INK)
	draw_line(Vector2(-85, 55), Vector2(70, 40), INK, 1.4, true)
