extends Control
## Painted rally instruments. Needle and progress use simulation values, never wall time.
const INK := Color("121b37")
const NAVY := Color("222f4d")
const PLATE := Color("34466b")
const STEEL := Color("53668a")
const MILK := Color("fff3d4")
const MINT := Color("4affce")
const GOLD := Color("ffb627")
const HOT := Color("ff521c")
const SHADOW := Color(.033, .052, .118, .374)
var chase: ExitChase04
var road: ExitRoad04
var _chart := preload("res://dev/field/exit/chart.gd").new()
var _dash := preload("res://dev/field/exit/dash.gd").new()
var _label := FontVariation.new()
var _prompt := preload("res://dev/field/exit/prompts.gd").new()
var _comic := preload("res://dev/field/exit/comic.gd").new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.base_font = ThemeDB.fallback_font
	_label.variation_transform = Transform2D(Vector2(1., 0), Vector2(-.157, 1.), Vector2.ZERO)
	_label.variation_embolden = .72
	_prompt.bind_actions()


func sync() -> void:
	_prompt.sync(chase)
	_comic.sync(chase)
	queue_redraw()


func _draw() -> void:
	if not chase:
		return
	var unit: float = minf(size.x / 1280., size.y / 800.)
	draw_set_transform((size - Vector2(1280, 800) * unit) * .5, 0., Vector2.ONE * unit)
	_dash.draw(self, chase)
	_chart.draw(self, chase, road)
	if chase.tick >= 42 or chase.collected > 0:
		_counter()
	if chase.tick >= 52 or (chase.tick >= 10 and chase.grip.throttle < .42):
		_tip()
	_comic.draw(self, _label)


func _counter() -> void:
	var count: int = chase.collected
	var ratio: float = chase.truck - chase.s
	var gold: Color = MINT if count >= ExitChase04.PACKETS else GOLD
	var gap: Color = MINT if ratio <= ExitChase04.TAIL else (HOT if ratio > 65. else MILK)
	var parcels: String = "%02d / %02d" % [count, ExitChase04.PACKETS]
	if count > ExitChase04.PACKETS:
		parcels = "%d +%02d" % [ExitChase04.PACKETS, count - ExitChase04.PACKETS]
	var block: Color = PLATE if chase.caught > 21 else NAVY
	var loc := Vector2(102, 40)
	_score(loc, parcels, gold, block, float(count) / ExitChase04.PACKETS)
	_box(loc - Vector2(45., 0))
	var lead: String = tr(&"EXIT04__LEAD").format({"n": maxi(0, ceili(ratio))})
	loc = Vector2(1178, 40)
	_score(loc, lead, gap, NAVY, (ExitChase04.LOST - ratio) / (ExitChase04.LOST - ExitChase04.TAIL))
	_truck(loc - Vector2(44., 0), gap)


func _truck(q: Vector2, gap: Color) -> void:
	_slash(q - Vector2(6, 4), Vector2(19, 14), .18, gap)
	draw_colored_polygon(
		[
			q + Vector2(6, -6),
			q + Vector2(12, -6),
			q + Vector2(16, 0),
			q + Vector2(15, 6),
			q + Vector2(3, 6)
		],
		gap
	)
	_slash(q + Vector2(9, -2), Vector2(4, 4), .18, INK)
	_slash(q + Vector2(-2, 5), Vector2(30, 3), .18, gap)
	for offset: float in [-10., 9.]:
		draw_circle(q + Vector2(offset, 6.), 5., INK, true, -1., true)
		draw_circle(q + Vector2(offset, 6.), 2.9, gap, true, -1., true)


func _box(p: Vector2) -> void:
	draw_colored_polygon(
		[p + Vector2(-11, -9), p + Vector2(2, -13), p + Vector2(13, -8), p + Vector2(0, -4)],
		Color("ffdc6b")
	)
	draw_colored_polygon(
		[p + Vector2(-11, -8), p + Vector2(-1, -3), p + Vector2(-2, 12), p + Vector2(-12, 7)],
		Color("ed7311")
	)
	draw_colored_polygon(
		[p + Vector2(1, -3), p + Vector2(13, -7), p + Vector2(12, 7), p + Vector2(-1, 12)], GOLD
	)
	draw_polyline([p + Vector2(-5, -11), p + Vector2(7, -6), p + Vector2(7, 1)], INK, 3., true)
	_slash(p + Vector2(-7, 3), Vector2(5, 4), .119, MILK)


func _score(p: Vector2, words: String, ink: Color, bg: Color, progress: float) -> void:
	_slash(p + Vector2(0, 3.), Vector2(148., 47.), .376, SHADOW)
	_slash(p, Vector2(149., 46.), .376, INK)
	_slash(p, Vector2(143., 40.), .376, bg)
	_slash(p + Vector2(5, -18.), Vector2(140., 2.), .376, STEEL)
	_slash(p + Vector2(-5, 17.), Vector2(139., 3.), .376, STEEL)
	var end: float = clampf(progress, .0, 1.) * 139.
	if end > 0.:
		_slash(p + Vector2(-74.5 + end * .5, 17.), Vector2(end, 3.), .376, ink)
	draw_string(_label, p + Vector2(-27., 7.), words, HORIZONTAL_ALIGNMENT_CENTER, 86., 20, ink)


func _tip() -> void:
	var words: String = _prompt.message(chase)
	if words.is_empty():
		return
	var pt: int = 17
	var width: float = _extent(words, pt)
	if width > 670.:
		pt = maxi(11, floori(pt * 670. / width))
		width = _extent(words, pt)
	var span: float = width + 55.
	var p := Vector2(640, 763)
	_slash(p + Vector2(0, 4), Vector2(span + 7., 40.), .396, SHADOW)
	_slash(p, Vector2(span + 7., 41.), .396, INK)
	_slash(p, Vector2(span, 35.), .396, NAVY)
	_slash(p + Vector2(3, -16), Vector2(span - 3., 2.), .396, STEEL)
	for dir: float in [-1., 1.]:
		for i: int in 2:
			_slash(p + Vector2(dir * (span * .5 - 5. - i * 6.), 0), Vector2(4.5, 30.), .396, GOLD)
	var cursor := p + Vector2(-width * .5, 6)
	for segment: String in words.split("[", false):
		var close: int = segment.find("]")
		if close >= 0:
			var token: String = segment.substr(0, close)
			var extent: float = _extent("[%s]" % token, pt)
			_slash(cursor + Vector2(extent * .5, -6.5), Vector2(extent - 1, 24.), .155, MILK)
			draw_string(_label, cursor, token, HORIZONTAL_ALIGNMENT_CENTER, extent, pt - 1, INK)
			cursor.x += extent
			segment = segment.substr(close + 1)
		draw_string(_label, cursor, segment, HORIZONTAL_ALIGNMENT_LEFT, -1, pt, MILK)
		cursor.x += _extent(segment, pt)


func _extent(words: String, pt: int) -> float:
	return _label.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x


func _slash(c: Vector2, area: Vector2, shear: float, tint: Color) -> void:
	var offset := Vector2(-shear, 1.) * area.y * .5
	var w: Vector2 = Vector2.RIGHT * area.x * .5
	draw_colored_polygon([c - w - offset, c + w - offset, c + w + offset, c - w + offset], tint)
