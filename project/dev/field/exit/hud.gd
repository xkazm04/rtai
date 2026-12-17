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
var _prompt := preload("res://dev/field/exit/prompts.gd").new()
var _comic := preload("res://dev/field/exit/comic.gd").new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.base_font = ThemeDB.fallback_font
	_label.variation_transform = Transform2D(Vector2(1., 0), Vector2(-.157, 1.), Vector2.ZERO)
	_label.variation_embolden = .72
	_prompt.bind_actions()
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
	_chart.draw(self, chase)
	_horn()
	if chase.tick >= 52 or (chase.tick >= 10 and chase.grip.throttle < .42):
		_tip()
	_comic.draw(self, _label)


func _horn() -> void:
	var pos := Vector2(63, 89)
	var ready: float = 1. - float(chase.crowd.horn) / chase.crowd.RELOAD
	var color: Color = MINT if ready >= 1. else GOLD
	_slash(pos, Vector2(80, 34), .32, NAVY)
	_slash(pos + Vector2(-45. + 40. * ready, 17), Vector2(maxf(.1, 80. * ready), 2.), .32, color)
	draw_string(
		_label, pos - Vector2(29, -6), _prompt.horn_key, HORIZONTAL_ALIGNMENT_CENTER, 21., 16, MILK
	)
	var p := pos + Vector2(1, 0)
	_slash(p, Vector2(8, 10), 0., color)
	draw_colored_polygon(
		[p + Vector2(1, -5), p + Vector2(11, -11), p + Vector2(11, 11), p + Vector2(1, 5)], color
	)
	for k: int in 2:
		draw_arc(p + Vector2(7, 0), 10. + k * 5., -.65, .65, 9, color, 2., true)


func _counter() -> void:
	var count: int = chase.collected
	var gold: Color = MINT if count >= ExitChase04.PACKETS else GOLD
	var rank: Color = MINT if chase.rivals.place == 1 else MILK
	var pos := Vector2(133, 41)
	_plate(pos, 206., HOT)
	var place: String = "%d" % chase.rivals.place
	draw_string(_label, Vector2(43., 58.), place, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, rank)
	draw_string(_label, Vector2(84., 55.), "/ 3", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, MILK)
	draw_line(Vector2(122, 57), Vector2(135, 25), STEEL, 3., true)
	var tally := Vector2(1176, 41)
	_plate(tally, 154., gold)
	var text: String = "%02d / %02d" % [count, ExitChase04.PACKETS]
	draw_string(_label, tally + Vector2(-29, 9), text, HORIZONTAL_ALIGNMENT_CENTER, 91., 23, gold)
	_crown(tally - Vector2(47, 0), gold)


func _plate(pos: Vector2, width: float, accent: Color) -> void:
	_slash(pos + Vector2(1, 2), Vector2(width + 5., 54.), .32, SHADOW)
	_slash(pos, Vector2(width, 50.), .32, NAVY)
	_slash(pos + Vector2(-7, 24), Vector2(width, 3.), .32, accent)
	_slash(pos + Vector2(7, -24), Vector2(width, 2.), .32, STEEL)


func _crown(p: Vector2, tint: Color) -> void:
	var f: float = 1. + maxf(.0, (chase.caught - 20.) * .019)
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
