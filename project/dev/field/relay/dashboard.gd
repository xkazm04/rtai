extends Control
## Rivet's segmented battery dial, integrity strip and twin-antenna portrait.
const Run := preload("run.gd")
const Route := preload("route.gd")
const INK := Color("0d1426")
const WHITE := Color("fffcf3")
const CELL := Color("52ffdb")
const EMPTY := Color("435579")
const ALERT := Color("ff754a")
const GOLD := Color("ffcf55")
const WASH := Color(.018, .04, .109, .89)
const FACE := Color("a6aec1")

var state: Run
var bold := FontVariation.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 1.62
	bold.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-.18, 1.), Vector2.ZERO)


func _draw() -> void:
	var center := size * .5
	var bot := size.y - 58.
	if (
		state.hurt > 0
		and PlayerSettings.shared().hit_reaction
		and not PlayerSettings.shared().reduced_motion
	):
		var heat := Color(ALERT, state.hurt * .005)
		draw_rect(Rect2(Vector2.ZERO, size), heat)
		draw_rect(Rect2(Vector2.ZERO, size), Color(ALERT, heat.a * 3.), false, 32.)
	_integrity(Vector2(62, bot))
	_gauge(size - Vector2(94, 94))
	_sight(center)
	_task(center.x)


func _integrity(p: Vector2) -> void:
	var edge := PackedVector2Array(
		[
			p + Vector2(0, -29),
			p + Vector2(119, -29),
			p + Vector2(144, -2),
			p + Vector2(248, -2),
			p + Vector2(264, 16),
			p + Vector2(249, 33),
			p + Vector2(0, 33),
			p + Vector2(0, -29)
		]
	)
	draw_colored_polygon(edge, INK)
	draw_polyline(edge, INK, 7., true)
	draw_polyline(edge, WHITE, 2., true)
	var color := CELL if state.hp > 35 else ALERT
	_label(str(state.hp), p + Vector2(84, 4), 29, WHITE)
	for i: int in 10:
		var q := p + Vector2(44. + 20. * i, 8.)
		_strip(q, 18.3, 17., EMPTY)
		var hp := clampf(state.hp * .1 - i, 0., 1.)
		if hp > 0.:
			_strip(q, 18.3 * hp, 17., color)
	_face(p, color)


func _face(p: Vector2, accent: Color) -> void:
	draw_circle(p, 41., INK, true, -1., true)
	draw_circle(p, 37., WHITE, false, 2., true)
	draw_circle(p, 35., EMPTY, true, -1., true)
	for s: float in [-1., 1.]:
		var antenna := p + Vector2(19 * s, -52)
		for thickness: float in [7., 2.]:
			var tone := INK if thickness > 3. else FACE
			draw_line(p + Vector2(13 * s, -26), antenna, tone, thickness, true)
		draw_circle(antenna, 6., INK, true, -1., true)
		draw_circle(antenna, 3., GOLD, true, -1., true)
		draw_circle(p + Vector2(26 * s, 5), 9., INK)
		draw_circle(p + Vector2(26 * s, 5), 6., FACE)
	draw_circle(p + Vector2.UP * 4., 23., FACE, true, -1., true)
	draw_rect(Rect2(p - Vector2(18, 3), Vector2(36, 24)), FACE)
	draw_rect(Rect2(p + Vector2(-23, -13), Vector2(46, 27)), INK)
	draw_rect(Rect2(p + Vector2(-19, -11), Vector2(38, 23)), Color("22344d"))
	draw_line(p - Vector2(13, 0), p + Vector2(13, 0), accent, 6., true)
	draw_rect(Rect2(p + Vector2(-9, -25), Vector2(18, 10)), WHITE)
	draw_rect(Rect2(p + Vector2(-5, -23), Vector2(10, 6)), EMPTY)
	draw_line(p + Vector2(-13, 21), p + Vector2(13, 21), INK, 4., true)


func _gauge(p: Vector2) -> void:
	var filling := state.vent > 0
	var color := ALERT if filling else CELL
	if state.rewind.armed:
		color = GOLD
	draw_circle(p, 74., INK, true, -1., true)
	draw_circle(p, 70., WHITE, false, 2., true)
	draw_circle(p, 45., WASH, true, -1., true)
	var cells := floori((1. - state.vent / float(Run.VENT)) * 10.) if filling else state.cells
	for i: int in 10:
		var angle := PI * .5 + i * TAU * .1
		var shade := color if i < cells else EMPTY
		draw_arc(p, 56., angle + .021, angle + .606, 14, shade, 16., true)
	var at := p + Vector2.UP * 22.
	draw_colored_polygon(
		PackedVector2Array(
			[
				at + Vector2(-3, -13),
				at + Vector2(8, -13),
				at + Vector2(1, -2),
				at + Vector2(10, -2),
				at + Vector2(-6, 15),
				at + Vector2(-2, 3),
				at + Vector2(-11, 3)
			]
		),
		color
	)
	_label("%02d" % state.cells, p + Vector2.DOWN * 25., 34, WHITE)


func _task(x: float) -> void:
	var relay := state.course.flights[-1]
	var ready := relay.position.z >= -Route.RANGE
	var tone := CELL if state.tagged >= Route.NEED else GOLD
	var count := str(state.tagged) + "/" + str(Route.NEED)
	var action := tr(&"RELAY__TAG")
	if state.tagged >= Route.NEED:
		action = tr(&"RELAY__READY")
		count = str(state.tagged)
	if ready:
		action = tr(&"RELAY__FETCH")
		count = str(Route.RELAY_LAYERS - relay.layers) + "/" + str(Route.RELAY_LAYERS)
	if state.link.live:
		action = tr(&"RELAY__RETURN")
		count = "%d%%" % roundi(state.link.progress * 100. / Run.Retrieval.TICKS)
	var p := Vector2(x - 134., 21.)
	_strip(p, 268., 37., WASH)
	_strip(p + Vector2(-8, 37), 268., 4., EMPTY)
	_strip(p + Vector2(-8, 37), maxf(1., 268. * state.meters / Route.FINISH), 4., tone)
	_label(action, Vector2(x - 39., 46.), 17, WHITE)
	_label(count, Vector2(x + 87., 47.), 22, tone)


func _sight(p: Vector2) -> void:
	var locked := state.focus != null
	var tone := CELL if locked else WHITE
	var radius := 26. if locked else 39.
	var recent := state.cooldown > 6 and state.struck != null
	draw_circle(p, 5.6, Color(INK, .45), true, -1., true)
	draw_circle(p, 3.8, CELL, true, -1., true)
	for i: int in 4:
		var a := i * PI * .5
		var direction := Vector2.from_angle(a)
		var outer := radius + 6.
		var inner := radius - 6.
		draw_line(p + direction * inner, p + direction * outer, Color(INK, .63), 4., true)
		draw_line(p + direction * inner, p + direction * outer, tone, 2., true)
		draw_arc(p, radius, a + .19, a + 1.36, 12, Color(INK, .34), 2.71, true)
		draw_arc(p, radius, a + .19, a + 1.36, 12, Color(tone, .75), 1.25, true)
		if recent:
			var diag := direction.rotated(PI * .25)
			draw_line(p + diag * 10., p + diag * 21., WHITE, 3., true)


func _label(text: String, p: Vector2, px: int, color: Color) -> void:
	var width := bold.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_string(bold, p - Vector2(width * .5, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)


func _strip(p: Vector2, w: float, h: float, tone: Color) -> void:
	var a := Vector2(w, 0)
	var b := Vector2(-h * .2, h)
	draw_colored_polygon(PackedVector2Array([p, p + a, p + a + b, p + b]), tone)
