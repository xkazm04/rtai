class_name MailGauges
extends RefCounted
## Flight instruments. The altitude tape reads from the harbor's chart datum.

const JADE := Color("55ffe0")
const WHITE := Color("fffefa")
const OJ := Color("ffb420")
const SALMON := Color("ff6745")
const INK := Color("11264c")
const DARK := Color(.028, .074, .183, .84)
const HAZE := Color(.027, .051, .117, .59)
const REGIONS: Array[StringName] = [&"MAIL__PORT", &"MAIL__BAY", &"MAIL__SORT"]

var panel: Control
var type := FontVariation.new()


func setup(canvas: Control) -> void:
	panel = canvas
	type.base_font = ThemeDB.fallback_font
	type.variation_embolden = 1.366
	type.variation_transform = Transform2D(Vector2.RIGHT, Vector2(.168, 1.), Vector2.ZERO)


func text(copy: String, p: Vector2, px: int, tone: Color, shadow: bool = true) -> void:
	var x := type.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x * .5
	var at := p - Vector2(x, 0.)
	if shadow:
		panel.draw_string_outline(type, at, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, 3, HAZE)
	panel.draw_string(type, at, copy, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tone)


func bar(p: Vector2, width: float, height: float, tone: Color) -> void:
	var x := Vector2.RIGHT * width
	var y := Vector2(-.245, 1.) * height
	panel.draw_colored_polygon(PackedVector2Array([p, p + x, p + x + y, p + y]), tone)


func corner(f: MailFlight) -> void:
	var area := clampi(floori(f.index / float(MailChart.SIZE)), 0, 2)
	if f.index in [8, 16] and f.flash > 12:
		area -= 1
	var count := f.index - area * MailChart.SIZE
	var icon := Vector2(49., 40.)
	var path := PackedVector2Array(
		[Vector2(0, 0), Vector2(279, 0), Vector2(239, 75), Vector2(0, 75)]
	)
	panel.draw_colored_polygon(path, Color(.044, .094, .236, .74))
	var rule := PackedVector2Array([Vector2(17, 69), Vector2(219, 69), Vector2(231, 60)])
	panel.draw_polyline(rule, WHITE, 2., true)
	for i: int in MailChart.SIZE:
		var a: float = i * PI * .25 - PI * .5
		var tone := JADE if i < count else Color(.39, .852, .91, .66)
		panel.draw_arc(icon, 18., a + .083, a + PI * .25 - .08, 12, tone, 4.2, true)
	panel.draw_circle(icon, 3., JADE)
	_number(Vector2(82., 21.), count, 34.)
	panel.draw_line(Vector2(143, 56), Vector2(165, 21), OJ, 6., true)
	_number(Vector2(177., 29.), MailChart.SIZE, 26.)
	bar(Vector2(2., 74.), 207., 28., DARK)
	text(tr(REGIONS[area]), Vector2(81., 94.), 14, WHITE, false)
	for i: int in 3:
		bar(Vector2(149. + i * 15., 81.), 11., 12., OJ if i <= area else Color("506288"))


func _number(at: Vector2, value: int, height: float) -> void:
	var size := height / 34.
	_zero(at, size)
	if value == 0:
		_zero(at + Vector2.RIGHT * 31. * size, size)
	else:
		text(str(value), at + Vector2(43., 34.) * size, roundi(height * 1.35), WHITE, false)


func _zero(at: Vector2, k: float) -> void:
	var rim := PackedVector2Array(
		[Vector2(9., 3.), Vector2(26., 3.), Vector2(21., 31.), Vector2(3., 31.), Vector2(9., 3.)]
	)
	for i: int in rim.size():
		rim[i] = at + rim[i] * k
	panel.draw_polyline(rim, WHITE, k * 6.3, true)
	panel.draw_line(rim[3], rim[1], WHITE, k * 3.1, true)


func bank(f: MailFlight) -> void:
	var p := Vector2(30., panel.size.y - 105.)
	bar(p, 250., 79., DARK)
	var seconds := (f.DEADLINE - f.tick) / 60.
	var clock := "%02d.%01d" % [floori(seconds), int(floorf(seconds * 10.)) % 10]
	text(tr(&"MAIL__TIME"), p + Vector2(27., 29.), 14, WHITE, false)
	text(clock, p + Vector2(91., 29.), 26, SALMON if seconds < 9. else WHITE, false)
	for i: int in f.MAX_HULL:
		var bright := SALMON if f.hull == 1 else JADE
		var ink := bright if i < f.hull else Color("42537c")
		var pos := p + Vector2(141. + i * 23., 13.)
		bar(pos, 18., 16., ink)
		panel.draw_polyline(
			PackedVector2Array([pos, pos + Vector2(6., 9.), pos + Vector2(18., 0.)]), INK, 1.8, true
		)
	for i: int in 15:
		var at := p + Vector2(4. + 14.67 * i, 48.)
		var tone := OJ if f.heat > 0 else JADE
		var fill := clampf(15. * f.energy - i, 0., 1.)
		bar(at, 12.64, 16., Color("3c527d"))
		if fill > .01:
			bar(at, 12.64 * fill, 16., tone)
	var x := p + Vector2(234., 55.)
	panel.draw_colored_polygon(
		PackedVector2Array(
			[
				x + Vector2(-5, -11),
				x + Vector2(6, -11),
				x + Vector2(0, -2),
				x + Vector2(8, -2),
				x + Vector2(-7, 12),
				x + Vector2(-2, 3),
				x + Vector2(-9, 3)
			]
		),
		OJ
	)


func altimeter(f: MailFlight) -> void:
	var altitude := roundi(1000. + f.p.y * 5.48)
	var mid := Vector2(panel.size.x - 87., panel.size.y * .396)
	var low := floori(altitude / 25.) * 25
	var scale_y := panel.size.y * .00091
	panel.draw_line(
		mid - Vector2.DOWN * 250. * scale_y, mid + Vector2.DOWN * 250. * scale_y, OJ, 3., true
	)
	for n: int in range(low - 225, low + 251, 25):
		var pos := mid + Vector2.DOWN * (altitude - n) * scale_y
		var major := n % 100 == 0
		panel.draw_line(pos, pos + Vector2.RIGHT * (14. if major else 6.), OJ, 2., true)
		if major and absf(pos.y - mid.y) > 31.:
			text(_feet(n), pos + Vector2(48, 6), 15, WHITE)
	var p := mid + Vector2(-8., 0.)
	panel.draw_colored_polygon(
		PackedVector2Array(
			[
				p,
				p + Vector2(15, -15),
				p + Vector2(100, -15),
				p + Vector2(100, 15),
				p + Vector2(15, 15)
			]
		),
		OJ
	)
	text(_feet(altitude), p + Vector2(46., 8.), 22, INK, false)


func _feet(alt: int) -> String:
	return str(floori(alt / 1000.)) + "," + "%03d" % (alt % 1000)


func pitch(f: MailFlight, silhouette: float) -> void:
	var v := rad_to_deg(atan2(f.velocity.y, f.speed))
	for n: int in range(-50, 51, 10):
		if not n:
			continue
		var p := panel.size * .5 + Vector2.DOWN * (v - n) * panel.size.y * .0134
		if p.y < 39. or p.y > silhouette or absf(p.y - panel.size.y * .5) < 62.:
			continue
		var dir := 1. if n > 0 else -1.
		panel.draw_line(p, p + Vector2.RIGHT * dir * 11., HAZE, 3., true)
		panel.draw_line(p, p + Vector2.RIGHT * dir * 11., WHITE, 1.5, true)
		text("%+d" % n, p + Vector2(dir * 29., 4.), 13, WHITE)
