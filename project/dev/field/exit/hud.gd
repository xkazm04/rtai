extends Control
## Painted rally instruments. Needle and progress use simulation values, never wall time.
const INK := Color("180911")
const NAVY := Color(.079, .012, .031, .89)
const STEEL := Color("863247")
const MILK := Color("fff3d4")
const MINT := Color("befe30")
const GOLD := Color("ffbb28")
const HOT := Color("ff1463")
const SHADOW := Color(.022, .007, .012, .374)
var chase: ExitChase04
var _chart := preload("res://dev/field/exit/chart.gd").new()
var _dash := preload("res://dev/field/exit/dash.gd").new()
var _label := FontVariation.new()
var _figures := preload("res://dev/field/exit/digits.gd").new()
var _prompt := preload("res://dev/field/exit/prompts.gd").new()
var _comic := preload("res://dev/field/exit/comic.gd").new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.base_font = ThemeDB.fallback_font
	_label.variation_transform = Transform2D(Vector2(1., 0), Vector2(-.157, 1.), Vector2.ZERO)
	_label.variation_embolden = .72
	_prompt.bind_actions()
	add_child(preload("res://dev/field/exit/bezel.gd").new())
	add_child(_dash)


func sync() -> void:
	_prompt.sync(chase)
	_comic.sync(chase)
	_dash.sync(chase)
	queue_redraw()


func _draw() -> void:
	if not chase:
		return
	var unit: float = minf(size.x / 1280., size.y / 800.)
	draw_set_transform((size - Vector2(1280, 800) * unit) * .5, 0., Vector2.ONE * unit)
	_counter()
	_chart.draw(self, chase, _label)
	_horn()
	_interval()
	if chase.tick >= 52 or (chase.tick >= 10 and chase.grip.throttle < .42):
		_tip()
	_comic.draw(self, _label)


func _horn() -> void:
	var pos := Vector2(67, 103)
	var ready: float = 1. - float(chase.crowd.horn) / chase.crowd.RELOAD
	var nearby: bool = chase.crowd.horn_window(chase, 36.)
	var color: Color = MINT if nearby else MILK if ready >= 1. else GOLD
	_slash(pos + Vector2(-38. + 34. * ready, 14), Vector2(maxf(.1, 68. * ready), 2.), .32, color)
	var key := pos + Vector2(-18.5, .0)
	_slash(key + Vector2.DOWN * 1.62, Vector2(19., 18.), .11, STEEL)
	_slash(key, Vector2(19., 18.), .11, MINT if nearby else MILK)
	var width := _label.get_string_size(_prompt.horn_key, HORIZONTAL_ALIGNMENT_CENTER, -1, 16).x
	var pt: int = clampi(floori(16. * 16. / maxf(1., width)), 7, 16)
	var dim := _label.get_string_size(_prompt.horn_key, HORIZONTAL_ALIGNMENT_LEFT, -1, pt)
	draw_string(
		_label,
		key + Vector2(-minf(8.5, dim.x * .5), pt * .35),
		_prompt.horn_key,
		HORIZONTAL_ALIGNMENT_LEFT,
		18,
		pt,
		INK
	)
	var p := pos + Vector2(1, 0)
	_slash(p, Vector2(8, 10), 0., color)
	draw_colored_polygon(
		[p + Vector2(1, -5), p + Vector2(11, -11), p + Vector2(11, 11), p + Vector2(1, 5)], color
	)
	var waves: int = 3 if nearby else 2 if ready >= 1. else 1
	for k: int in waves:
		draw_arc(p + Vector2(7, 0), 10. + k * 4.7, -.65, .65, 9, color, 2., true)


## Signed distance to the leading opponent. The tiny rear panel carries the
## opponent's livery, including the two different tail-light arrangements.
func _interval() -> void:
	var field := chase.rivals
	var delta: float = chase.s - maxf(field.pink, field.cyan)
	var cyan: bool = field.cyan > field.pink
	var warn: bool = delta < -78. and chase.collected < ExitChase04.PACKETS
	var tint: Color = MINT if delta >= .0 else HOT if warn else MILK
	var paint := Color("49d8ff") if cyan else HOT
	var value := "%.1f" % absf(delta) if absf(delta) < .99 else str(roundi(absf(delta)))
	var amount := ("+" if delta >= .0 else "−") + value
	var label := tr(&"EXIT04__METRES").format({"n": amount})
	var p := Vector2(135., 102.)
	_slash(p + Vector2.UP * 4., Vector2(17., 7.), .08, paint)
	_slash(p + Vector2.UP * 4., Vector2(13., 4.), .08, INK)
	_slash(p + Vector2.DOWN * 3., Vector2(26., 9.), .08, paint)
	_slash(p + Vector2.DOWN * 3., Vector2(25., 5.), .08, INK)
	for side: int in [-1, 1]:
		var light := p + Vector2(8. * side, 3.)
		if cyan:
			draw_circle(light, 1.84, MILK, false, 1.285, true)
		else:
			draw_line(light - Vector2.RIGHT * 3., light + Vector2.RIGHT * 3., MILK, 1.8, true)
		_slash(light + Vector2(side, 5.), Vector2(4., 3.2), .08, paint)
	draw_string(_label, Vector2(150., 109.), label, HORIZONTAL_ALIGNMENT_CENTER, 76., 18, tint)


func _counter() -> void:
	var count: int = chase.collected
	var gold: Color = MINT if count >= ExitChase04.PACKETS else GOLD
	var rank: Color = MINT if chase.rivals.place == 1 else MILK
	var place: String = "%d" % chase.rivals.place
	_figures.write(self, place, Vector2(60., 64.), 34., rank)
	draw_line(Vector2(81., 63.), Vector2(92., 35.), HOT, 3.8, true)
	_figures.write(self, str(1 + chase.rivals.roll.size()), Vector2(104., 60.), 21., MILK)
	var tally := Vector2(1091, 49)
	var coin: float = 1. + maxf(.0, (chase.caught - 20.) * .013)
	draw_circle(tally, 21. * coin, INK, true, -1., true)
	draw_circle(tally, 18. * coin, gold, false, 1.25, true)
	draw_arc(tally, 20. * coin, -1.91, -.56, 14, MILK, 1.6, true)
	_crown(tally, gold)
	_figures.write(self, "%02d" % count, Vector2(1157., 58.), 24., gold)
	_figures.write(self, str(ExitChase04.PACKETS), Vector2(1214., 56.), 18., MILK)
	draw_line(Vector2(1181., 57.), Vector2(1191., 35.), STEEL, 2.1, true)
	for j: int in ExitChase04.PACKETS:
		var tint: Color = gold if count > j else Color("793529")
		var pos := Vector2(1133. + j * 4.29, 65)
		draw_line(pos, pos + Vector2(1.3, -4.5), tint, 3., true)


func _crown(p: Vector2, tint: Color) -> void:
	var f: float = .764 + maxf(.0, (chase.caught - 20.) * .011)
	var crown: PackedVector2Array = [
		Vector2(-16, -9),
		Vector2(-7, -3),
		Vector2(0, -13),
		Vector2(7, -3),
		Vector2(16, -9),
		Vector2(12, 7),
		Vector2(-12, 7)
	]
	draw_colored_polygon(Transform2D(.0, Vector2.ONE * f, .0, p) * crown, tint)
	draw_line(p + Vector2(-11, 11) * f, p + Vector2(11, 11) * f, tint, 3., true)


func _tip() -> void:
	var words: String = _prompt.message(chase)
	if words.is_empty():
		return
	var pt: int = 17
	var width: float = _extent(words, pt)
	if width > 600.:
		pt = maxi(11, floori(pt * 600. / width))
		width = _extent(words, pt)
	var span: float = width + 55.
	var p := Vector2(648, 753)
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
