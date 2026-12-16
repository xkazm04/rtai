class_name EditionLettering
extends DuelPrint3D
## Pen paths in a six-by-nine box. Slash lifts the nib. Build once per sound, never per draw.
const INK: Color = Color("201911")
const STOCK: Color = Color("ffedce")
const GOLD: Color = Color("ffbe37")
const MINT: Color = Color("71f9d8")
const LIFE: int = 32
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
var _age: int = LIFE
var _word: String
var _left: bool
var _color: Color
var _strokes: Array[PackedVector2Array] = []


func border(canvas: Control, corners: PackedVector2Array) -> void:
	var shadow := Vector2(5, 6)
	var rim: PackedVector2Array = corners + PackedVector2Array([corners[0]])
	canvas.draw_colored_polygon(Transform2D(0., shadow) * corners, INK)
	canvas.draw_polyline(rim, INK, 8., true)
	canvas.draw_polyline(rim, STOCK, 3., true)
	var tail: Vector2 = corners[3] + Vector2(-9, 6)
	var end: Vector2 = corners[2] + Vector2(16, 5)
	canvas.draw_colored_polygon([tail, tail + Vector2(64, 4), end], INK)
	for i: int in 5:
		var nick := end - Vector2(14 + i * 6, 8)
		canvas.draw_line(nick, nick + Vector2(-8, 12 - i), INK, 1.5, true)


func mark(d: DuelState3D) -> void:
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
	elif &"counter" in d.cues:
		_stamp(&"DELIVERY__CLANG", MINT, false)


func _stamp(key: StringName, color: Color, left: bool) -> void:
	_age = 0
	_word = tr(key)
	_color = color
	_left = left
	_trace()
	queue_redraw()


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


func _draw() -> void:
	if _age >= LIFE:
		return
	var zoom: float = .81 + .31 * smoothstep(0., 3., _age) - .12 * smoothstep(3., 7., _age)
	zoom *= (1. - smoothstep(27., 32., _age)) * minf(size.x / 1130., size.y / 720.)
	var tilt: float = -.23 + .035 * sin(minf(PI, _age * .48))
	var at: Vector2 = size * Vector2(.153 if _left else .839, .33)
	at.y -= _age * .76
	draw_set_transform(at, tilt, Vector2.ONE * zoom)
	_splashes()
	if _strokes.is_empty():
		var base := Vector2(-114, 16)
		draw_string_outline(
			ThemeDB.fallback_font, base, _word, HORIZONTAL_ALIGNMENT_CENTER, 228, 39, 8, INK
		)
		draw_string(ThemeDB.fallback_font, base, _word, HORIZONTAL_ALIGNMENT_CENTER, 228, 39, STOCK)
		return
	_ink(23., STOCK)
	draw_set_transform(at + Vector2(-2, 4) * zoom, tilt, Vector2.ONE * zoom)
	_ink(18., INK)
	draw_set_transform(at, tilt, Vector2.ONE * zoom)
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
