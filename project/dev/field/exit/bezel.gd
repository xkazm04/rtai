extends Control
## Cut brass edges on black lacquer. Draw once, then animate the instruments
## on transparent control layers above the plates.
const INK := Color("110914")
const BLACK := Color("170d18ee")
const OXIDE := Color("703836")
const CHROME := Color("de9261")
const PALE := Color("ffe6bb")
const BRASS := Color("ffc254")
const HOT := Color("ff2763")
const CELL := Color("40182a")
const FLASH := Color("ffffff21")
var p: Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_behind_parent = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _draw() -> void:
	var unit: float = minf(size.x / 1280., size.y / 800.)
	draw_set_transform((size - Vector2(1280, 800) * unit) * .5, 0., Vector2.ONE * unit)
	p = self
	_panel(Vector2(143, 49), Vector2(220, 55), HOT)
	_panel(Vector2(1155, 49), Vector2(193, 55), BRASS)
	_panel(Vector2(136, 103), Vector2(220, 33), CHROME)
	_strike(Vector2(107., 103.), 22.)
	_panel(Vector2(163, 751), Vector2(267, 43), BRASS)
	_stopwatch(Vector2(151, 46))
	_strike(Vector2(125., 49.), 35.)
	_strike(Vector2(1122., 47.), 29.)
	_lap_flag(Vector2(275., 748.))
	p = null


func _panel(c: Vector2, d: Vector2, accent: Color) -> void:
	var v := Vector2(-d.y * .148, d.y * .5)
	var u := Vector2.RIGHT * d.x * .5
	var a := c - u - v
	var b := c + u - v
	var e := c - u + v
	var h := c + u + v
	var poly: PackedVector2Array = [
		a - Vector2(2, 0),
		b - Vector2(8, 0),
		b + Vector2(-2, 8),
		h,
		e + Vector2(8, 0),
		e + Vector2(1, -8)
	]
	p.draw_colored_polygon(poly, BLACK)
	@warning_ignore("return_value_discarded")
	poly.append(poly[0])
	p.draw_polyline(poly, INK, 7., true)
	p.draw_polyline(poly, OXIDE, 3.8, true)
	p.draw_polyline(poly, CHROME, 1.15, true)
	p.draw_line(a, b - Vector2(9, 0), PALE, 1.3, true)
	var split := a + Vector2(1., 3.)
	var flash := b + Vector2(-21., 3.)
	p.draw_colored_polygon([split, flash, flash + Vector2(-9, 6), split + Vector2(-1, 4)], FLASH)
	p.draw_line(e + Vector2(12., -2.), h - Vector2(2.4, 2.), accent, 2.3, true)
	for j: int in 3:
		var tick := b + Vector2(-8.1 - j * 4., 3.)
		p.draw_line(tick + Vector2(-3, 6), tick, accent, 1.9, true)
	var edge := a + Vector2(1, 1)
	p.draw_colored_polygon([edge, edge + Vector2(5, 0), edge + v * 1.7], accent)


func _strike(c: Vector2, h: float) -> void:
	var dir := Vector2(.146, -.5) * h
	p.draw_line(c - dir, c + dir, OXIDE, 4., true)
	p.draw_line(c - dir, c + dir, CHROME, 1.1, true)


func _stopwatch(c: Vector2) -> void:
	p.draw_circle(c, 9., INK, true, -1., true)
	p.draw_circle(c, 9., BRASS, false, 2., true)
	p.draw_line(c - Vector2(0, 8), c - Vector2(0, 13), BRASS, 2., true)
	p.draw_line(c - Vector2(3, 13), c + Vector2(3, -13), BRASS, 2., true)
	p.draw_line(c + Vector2(6, -6), c + Vector2(8, -9), BRASS, 2.4, true)
	p.draw_line(c, c + Vector2(4, 2), PALE, 1.6, true)
	p.draw_line(c, c + Vector2(0, -6), PALE, 1.6, true)
	p.draw_circle(c, 1.5, BRASS, true, -1., true)


func _lap_flag(c: Vector2) -> void:
	p.draw_line(c + Vector2(-9, 12), c + Vector2(-4, -12), CHROME, 2., true)
	for i: int in 4:
		for j: int in 3:
			var ink: Color = PALE if (i + j) % 2 == 0 else CELL
			var a := c + Vector2(i * 4. - 3. - j * .9, j * 4. - 10.)
			var u := Vector2(4., 0.)
			var v := Vector2(-.9, 4.)
			p.draw_colored_polygon([a, a + u, a + u + v, a + v], ink)
