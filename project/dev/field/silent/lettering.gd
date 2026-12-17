extends RefCounted
## Compact, slanted marker caps for chapter headers and hit words.
## Other scripts and unsupported glyphs use the regular UI typeface.
const GLYPHS: Dictionary[String, String] = {
	"A": "093069/1656",
	"B": "1009/01506062144466582909",
	"C": "612002071958",
	"D": "1009/015062664909",
	"E": "60100968/0454",
	"F": "601009/1454",
	"G": "612002071958656534",
	"H": "1009/6069/0463",
	"I": "1050/3039/1959",
	"J": "2060/50572907",
	"K": "1009/601559",
	"L": "100859",
	"M": "0910366069",
	"N": "09015960",
	"O": "205062684919070220",
	"P": "1009/015062651614",
	"Q": "205062684919070220/3569",
	"R": "1009/015062531569",
	"S": "61502003146567491908",
	"T": "0160/3029",
	"U": "100719496760",
	"V": "002960",
	"W": "0019345960",
	"X": "0059/6009",
	"Y": "003460/3439",
	"Z": "00600968",
	"0": "205062684919070220/1752",
	"1": "124039/1969",
	"2": "02205062640969",
	"3": "01506254155467581907",
	"4": "300566/5059",
	"5": "6010044466572908",
	"6": "612003071958664504",
	"7": "006029",
	"8": "040220506264040719496764",
	"9": "651403205162685929",
	"!": "5036/2928",
	"-": "1554",
	"/": "6009",
	" ": ""
}


func draw(h: SilentHUD06, words: String, box: Rect2, height: int, tone: Color) -> void:
	var line: String = words.to_upper()
	for ch: String in line:
		if not GLYPHS.has(ch):
			h.label(words, box, height, tone)
			return
	var count: int = line.length()
	var size: float = minf(height, box.size.x / (maxi(count, 1) * .759))
	var unit: float = size / 9.
	var ink: float = size * .127
	for i: int in count:
		var letter: String = line[i]
		var offset := Vector2((i - (count - 1) * .5) * size * .746, unit * .271 * sin(7.7 * i))
		var at: Vector2 = box.get_center() + offset
		var strokes: String = GLYPHS[letter]
		for stroke: String in strokes.split("/", false):
			var points := _trace(stroke, at, i, unit)
			h.draw_polyline(points, tone, ink, true)
			h.draw_circle(points[0], ink * .49, tone, true, -1., true)
			h.draw_circle(points[-1], ink * .47, tone, true, -1., true)


func _trace(path: String, at: Vector2, order: int, size: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i: int in range(0, path.length(), 2):
		var y: float = float(path[i + 1]) - 4.5
		var x: float = (float(path[i]) - 3.) * .861 - y * .21
		var tilt: float = .041 * cos(order * 3.8)
		@warning_ignore("return_value_discarded")
		points.append(at + size * Vector2(x, y).rotated(tilt))
	return points
