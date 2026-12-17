extends RefCounted
## Retained faceplate. Only the needle, odometer and charge pips need redrawing.
const INK := Color("0d0710")
const PALE := Color("fee6b6")
const YELLOW := Color("ffc548")
const EMBER := Color("ff390d")
const DIAL := Vector2(1148, 730)
const ZERO := PI * .988
const SWEEP := PI * .788
const RADIUS := Vector2(128., 112.)
var _pen: Control
var _face := FontVariation.new()


func draw(screen: Control) -> void:
	_pen = screen
	_face.base_font = ThemeDB.fallback_font
	_face.variation_embolden = .72
	_face.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-.137, 1.), Vector2.ZERO)
	_case()
	_ticks()
	_register()
	_pen = null


func _point(step: float, scale: float) -> Vector2:
	return DIAL + Vector2.from_angle(ZERO + step * SWEEP) * RADIUS * scale


func _arc(a: float, b: float, size: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i: int in 65:
		@warning_ignore("return_value_discarded")
		pts.append(_point(lerpf(a, b, i / 64.), size))
	return pts


func _case() -> void:
	var frame := _arc(0., 1., 1.)
	frame.append_array(
		[
			DIAL + Vector2(107, -48),
			DIAL + Vector2(76, 34),
			DIAL + Vector2(-139, 34),
			DIAL + Vector2(-128, -1)
		]
	)
	_pen.draw_colored_polygon(frame, Color("130b14ef"))
	@warning_ignore("return_value_discarded")
	frame.append(frame[0])
	_pen.draw_polyline(frame, INK, 10., true)
	_pen.draw_polyline(frame, Color("743329"), 6., true)
	_pen.draw_polyline(frame, Color("da7842"), 2., true)
	_pen.draw_polyline(_arc(.025, .695, 1.016), PALE, 1.6, true)
	_pen.draw_polyline(_arc(.021, .99, .954), Color("43222b"), 3., true)
	_pen.draw_polyline(_arc(.06, .703, .58), Color("713038"), 1.1, true)
	for i: int in 10:
		var step: float = i * .1
		var tint := Color("ad805d") if i < 7 else Color("b82a19")
		_pen.draw_polyline(_arc(step + .004, step + .096, .931), tint, 2., true)
	for i: int in range(8, 10):
		var zone := _arc(i * .1 + .004, i * .1 + .096, .927)
		zone.append_array(_arc(i * .1 + .096, i * .1 + .004, .725))
		_pen.draw_colored_polygon(zone, Color("991d15") if i == 8 else EMBER)


func _ticks() -> void:
	for i: int in 37:
		var fraction: float = i / 36.
		var major: bool = i % 4 == 0
		var mid: bool = i % 2 == 0
		var shade: Color = PALE if i < 24 else YELLOW
		if i >= 29:
			shade = INK if not major else Color("ffc27a")
		var k: float = .765 if major else .818 if mid else .859
		var width: float = 3.4 if major else 1.8 if mid else .96
		_pen.draw_line(_point(fraction, .907), _point(fraction, k), shade, width, true)
		if i % 8 == 0 and i > 0:
			var number: int = roundi(180. * fraction)
			var pos := _point(fraction, .653) - Vector2(15., -4.)
			_pen.draw_string(_face, pos, str(number), HORIZONTAL_ALIGNMENT_CENTER, 30, 12, PALE)


func _register() -> void:
	var mask: PackedVector2Array = [
		DIAL + Vector2(-111, -25),
		DIAL + Vector2(-18, -25),
		DIAL + Vector2(-29, 11),
		DIAL + Vector2(-122, 11)
	]
	_pen.draw_colored_polygon(mask, Color("07060c"))
	_pen.draw_polyline(mask, Color("653038"), 1., true)
	var label := Loc.t(&"EXIT04__KMH")
	_pen.draw_string(
		_face, DIAL + Vector2(21, 5), label, HORIZONTAL_ALIGNMENT_CENTER, 49., 13, YELLOW
	)
	_pen.draw_line(DIAL + Vector2(-132, 16), DIAL + Vector2(81, 16), INK, 2.)
