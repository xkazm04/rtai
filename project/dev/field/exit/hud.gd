extends Control
## Painted rally instruments. Needle and progress use simulation values, never wall time.
const INK := Color("121b37")
const NAVY := Color("243657")
const PLATE := Color("34466b")
const STEEL := Color("7588a3")
const MILK := Color("fff3d4")
const MINT := Color("4affce")
const GOLD := Color("ffb627")
const HOT := Color("ff521c")
const SPEED := Vector2(1141, 663)
const CLOCK := Vector2(640, 38)
var chase: ExitChase04
var road: ExitRoad04
var _chart := preload("res://dev/field/exit/chart.gd").new()
var _numbers := preload("res://dev/field/exit/digits.gd").new()
var _label := FontVariation.new()
var _prompt := preload("res://dev/field/exit/prompts.gd").new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_label.base_font = ThemeDB.fallback_font
	_label.variation_transform = Transform2D(Vector2(1., 0), Vector2(-.194, 1.), Vector2.ZERO)
	_label.variation_embolden = .73
	_prompt.bind_actions()


func sync() -> void:
	_prompt.sync(chase)
	queue_redraw()


func _draw() -> void:
	if not chase:
		return
	var unit: float = minf(size.x / 1280., size.y / 800.)
	draw_set_transform((size - Vector2(1280, 800) * unit) * .5, 0., Vector2.ONE * unit)
	_clock()
	_chart.draw(self, chase, road)
	_speed()
	_counter()
	_tip()


func _clock() -> void:
	for i: float in [-1., 1.]:
		for j: int in 2:
			_slash(CLOCK + Vector2(i * (114 + j * 13.), 2), Vector2(11, 28), -i * .68, GOLD)
	var p: PackedVector2Array = [
		Vector2(527, 15), Vector2(753, 15), Vector2(723, 60), Vector2(557, 60)
	]
	_panel(p, NAVY)
	draw_line(CLOCK + Vector2(-82, 17), CLOCK + Vector2(82, 17), PLATE, 3., true)
	var c: Vector2 = CLOCK + Vector2(-72, -2)
	draw_arc(c, 12., 0., TAU, 40, MILK, 3.8, true)
	draw_line(c + Vector2.UP * 17, c + Vector2.UP * 9, MILK, 5., true)
	var r: float = TAU * (chase.tick % 60) / 60. - 1.57
	draw_line(c, c + Vector2.from_angle(r) * 8., MILK, 2.4, true)
	draw_circle(c, 2.5, MILK)
	var left: int = maxi(0, ExitChase04.TIME - chase.tick)
	var value: String = (
		"%d:%02d.%02d"
		% [floori(left / 3600.), floori(left / 60.) % 60, floori(left / 60. * 100.) % 100]
	)
	_digit(value, CLOCK + Vector2(11, 10), 22, HOT if left < 600 else MILK)
	var ratio: float = clampf(chase.s / ExitRoad04.FINISH, 0., 1.)
	draw_line(Vector2(557, 59), Vector2(557 + 166 * ratio, 59), MINT, 3.2, true)


func _speed() -> void:
	var p: Vector2 = SPEED
	var a: float = .797 * PI
	var sweep: float = PI * 1.203
	var kmh: float = chase.speed * 3.6
	var limit: float = kmh / 180.
	var face: PackedVector2Array = []
	for i: int in 64:
		@warning_ignore("return_value_discarded")
		face.append(p + Vector2.from_angle(a + sweep * i / 63.) * 113.)
	face.append_array([p + Vector2(113, 28), p + Vector2(71, 99), p + Vector2(-59, 99)])
	_panel(face, NAVY)
	draw_arc(p, 107., a, TAU, 80, MILK, 3.4, true)
	draw_arc(p, 84., a, TAU, 80, INK, 34., true)
	for i: int in 10:
		var low: float = a + sweep * i * .1 + .009
		var hue: Color = GOLD.lerp(HOT, pow(i * .111, 1.42))
		draw_arc(p, 85., low, low + sweep * .096, 14, hue, 29., true)
	for j: int in 41:
		var pos: Vector2 = Vector2.from_angle(a + sweep * j / 40.)
		var d: float = 86. if j % 4 else 101.
		draw_line(p + pos * 66., p + pos * d, INK, 1.9, true)
	_needle(p, a + limit * sweep)
	_digit(str(roundi(kmh)), p + Vector2(31, 48), 34, MILK)
	_meter(p)


func _needle(p: Vector2, angle: float) -> void:
	draw_line(p + Vector2(-84, 97), p, INK, 10., true)
	draw_line(p, p + Vector2(110, 0), INK, 10., true)
	draw_line(p + Vector2(-84, 97), p, MILK, 4., true)
	draw_line(p, p + Vector2(110, 0), MILK, 4., true)
	var ray := Vector2.from_angle(angle)
	var wing: Vector2 = ray.orthogonal() * 8.
	var point: Vector2 = p + ray * 105.
	var tip: PackedVector2Array = [p + wing, point, p - wing]
	draw_polyline(tip, INK, 6., true)
	draw_colored_polygon(tip, GOLD)
	draw_line(p + wing * .39, point, MILK, 3., true)
	draw_circle(p, 15., INK, true, -1., true)
	draw_circle(p, 12., GOLD, false, 3., true)
	draw_circle(p, 4., MILK, true, -1., true)


func _meter(p: Vector2) -> void:
	var bar: PackedVector2Array = [
		p + Vector2(-46, 56), p + Vector2(94, 56), p + Vector2(71, 92), p + Vector2(-71, 92)
	]
	_panel(bar, INK)
	var fuel: float = maxf(chase.charge, chase.dash / 84.)
	for i: int in 8:
		var c: Color = PLATE
		if i < 8. * fuel:
			c = MINT if i < 6 else GOLD
		_slash(p + Vector2(-47 + i * 16.36, 74), Vector2(12.65, 22), .6, c)


func _counter() -> void:
	var count: int = chase.collected
	var ratio: float = chase.truck - chase.s
	var gold: Color = MINT if count >= ExitChase04.PACKETS else GOLD
	var gap: Color = MINT if ratio <= ExitChase04.TAIL else (HOT if ratio > 65. else MILK)
	var parcels: String = "%02d / %02d" % [count, ExitChase04.PACKETS]
	if count > ExitChase04.PACKETS:
		parcels = "%d +%02d" % [ExitChase04.PACKETS, count - ExitChase04.PACKETS]
	var block: Color = PLATE if chase.caught > 21 else NAVY
	var loc := Vector2(98, 43)
	_score(loc, parcels, gold, block)
	_slash(loc - Vector2(42., 0), Vector2(20, 19), .116, gold)
	_slash(loc - Vector2(42., 4), Vector2(5, 11), .116, INK)
	var lead: String = tr(&"EXIT04__LEAD").format({"n": ceili(ratio)})
	loc = Vector2(1181, 43)
	_score(loc, lead, gap, NAVY)
	var q: Vector2 = loc - Vector2(43., 0)
	draw_rect(Rect2(q - Vector2(13, 9), Vector2(17, 14)), gap)
	draw_rect(Rect2(q + Vector2(5, -4), Vector2(8, 9)), gap)
	for offset: float in [-8., 8.]:
		draw_circle(q + Vector2(offset, 6.), 3.8, INK, true, -1., true)
		draw_circle(q + Vector2(offset, 6.), 2., gap, true, -1., true)


func _score(p: Vector2, words: String, ink: Color, bg: Color) -> void:
	_slash(p, Vector2(141., 44.), .4, INK)
	_slash(p, Vector2(134., 37.), .4, bg)
	draw_string(_label, p + Vector2(-28., 6.), words, HORIZONTAL_ALIGNMENT_CENTER, 84., 18, ink)


func _tip() -> void:
	var label: String = _prompt.message(chase)
	if not label.is_empty():
		var pt: int = 18
		var extent: float = _label.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
		if extent > 684.:
			pt = floori(pt * 684. / extent)
			extent = _label.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
		_strip(Vector2(640, 764), extent + 61., label, pt)


func _strip(p: Vector2, span: float, words: String, pt: int) -> void:
	_slash(p, Vector2(span + 7., 42.), .396, INK)
	_slash(p, Vector2(span, 36.), .396, NAVY)
	_slash(p + Vector2(-span * .5 + 7., 0), Vector2(5., 29.), .396, MILK)
	draw_string(
		_label, p + Vector2(-span * .5, 6.), words, HORIZONTAL_ALIGNMENT_CENTER, span, pt, MILK
	)


func _slash(c: Vector2, area: Vector2, shear: float, tint: Color) -> void:
	var offset := Vector2(-shear, 1.) * area.y * .5
	var w: Vector2 = Vector2.RIGHT * area.x * .5
	draw_colored_polygon([c - w - offset, c + w - offset, c + w + offset, c - w + offset], tint)


func _panel(points: PackedVector2Array, tint: Color) -> void:
	draw_colored_polygon(points, tint)
	@warning_ignore("return_value_discarded")
	points.append(points[0])
	draw_polyline(points, INK, 5., true)


func _digit(text: String, pos: Vector2, pt: int, tint: Color) -> void:
	_numbers.write(self, text, pos, float(pt), tint)
