extends RefCounted
## Angular, tabular rally numerals. Coordinates are on a sixteen by twenty grid.
const INK := Color("180b17")
var _figures: Dictionary[String,PackedVector2Array] = {}
var _holes: Dictionary[String,PackedVector2Array] = {}


func _init() -> void:
	_figures["0"] = _path("3,0 13,0 16,3 16,17 13,20 3,20 0,17 0,3")
	_figures["1"] = _path("1,4 8,0 13,0 13,20 7,20 7,6 1,9")
	_figures["2"] = _path(
		"0,5 0,3 3,0 13,0 16,3 16,9 13,12 5,12 5,15 16,15 16,20 0,20 0,11 3,8 11,8 11,5"
	)
	_figures["3"] = _path(
		"0,0 13,0 16,3 16,8 14,10 16,12 16,17 13,20 0,20 0,15 11,15 11,12 4,12 4,8 11,8 11,5 0,5"
	)
	_figures["4"] = _path("8,0 15,0 15,12 17,12 17,16 15,16 15,20 10,20 10,16 0,16 0,10")
	_figures["5"] = _path("0,0 16,0 16,5 5,5 5,8 13,8 16,11 16,17 13,20 0,20 0,15 11,15 11,12 0,12")
	_figures["6"] = _path("3,0 16,0 16,4 5,4 5,8 13,8 16,11 16,17 13,20 3,20 0,17 0,3")
	_figures["7"] = _path("0,0 16,0 16,5 7,20 1,20 10,5 0,5")
	_figures["8"] = _path("3,0 13,0 16,3 16,8 14,10 16,12 16,17 13,20 3,20 0,17 0,12 2,10 0,8 0,3")
	_figures["9"] = _path("3,0 13,0 16,3 16,17 13,20 0,20 0,16 11,16 11,12 3,12 0,9 0,3")
	_figures["."] = _path("0,16 4,16 4,20 0,20")
	_holes["0"] = _path("5,4 11,4 11,16 5,16")
	_holes["4"] = _path("4,12 10,5 10,12")
	_holes["6"] = _path("5,12 11,12 11,16 5,16")
	_holes["9"] = _path("5,4 11,4 11,8 5,8")


func write(screen: Control, text: String, p: Vector2, height: float, ink: Color) -> void:
	var scale: float = height * .05
	var width: float = 0.
	for c: String in text:
		width += _width(c)
	var origin := p - Vector2(width * .5, height / scale) * scale
	for glyph: String in text:
		if glyph == ":":
			_shape(screen, _figures["."], origin - Vector2.DOWN * scale * 11., scale, ink)
			_shape(screen, _figures["."], origin - Vector2.DOWN * scale * 4., scale, ink)
		else:
			_shape(screen, _figures[glyph], origin, scale, ink)
		if _holes.has(glyph):
			_shape(screen, _holes[glyph], origin, scale, INK)
		elif glyph == "8":
			_shape(screen, _holes["6"], origin, scale, INK)
			_shape(screen, _holes["9"], origin, scale, INK)
		origin.x += _width(glyph) * scale


func _width(c: String) -> float:
	return 7.5 if c in [".", ":"] else 18.8


func _path(pairs: String) -> PackedVector2Array:
	var values: PackedFloat64Array = pairs.replace(",", " ").split_floats(" ", false)
	var pts := PackedVector2Array()
	for i: int in range(0, values.size(), 2):
		var x: float = values[i] + (20. - values[i + 1]) * .208
		@warning_ignore("return_value_discarded")
		pts.append(Vector2(x, values[i + 1]))
	return pts


func _shape(screen: Control, p: PackedVector2Array, start: Vector2, k: float, ink: Color) -> void:
	var shape: PackedVector2Array = Transform2D(0., Vector2.ONE * k, 0., start) * p
	screen.draw_colored_polygon(shape, ink)
	@warning_ignore("return_value_discarded")
	shape.append(shape[0])
	screen.draw_polyline(shape, ink, .88, true)
