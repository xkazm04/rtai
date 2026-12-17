class_name RelayDashboard02
extends Control
## Rivet's segmented battery dial, integrity strip and original service badge.
const INK := Color("0d1426")
const WHITE := Color("fffcf3")
const CELL := Color("52ffdb")
const EMPTY := Color("435579")
const ALERT := Color("ff754a")
const GOLD := Color("ffcf55")
const WASH := Color(.018, .04, .109, .89)
const RIVET := preload("res://features/characters/art/view/p55/rivet_bust_card.png")

var state: RelayRun02
var bold := FontVariation.new()
var tags: int
var chain: int
var layers: int
var tether: bool


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 1.62
	bold.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-.18, 1.), Vector2.ZERO)


func sync() -> void:
	# Freeze only the confirmed-target counters for the bolt's travel. The actual
	# mission keeps advancing, including when a rendered frame is skipped.
	if RelayCurrent02.in_flight(state):
		return
	tags = state.tagged
	chain = state.combo
	layers = state.course.flights[-1].layers
	tether = state.link.live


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
	if (
		size.aspect() < 1.55
		or state.cells <= 2
		or state.vent > 0
		or PlayerSettings.shared().reduced_motion
	):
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
	draw_circle(p, 43., INK, true, -1., true)
	draw_circle(p, 39., WHITE, false, 2., true)
	draw_circle(p, 37., EMPTY, true, -1., true)
	draw_arc(p, 35., .45, PI - .45, 32, accent, 2., true)
	var alert := state.hurt > 0
	var tint := Color("ff9868") if alert else Color.WHITE
	var frame := 1 if absf(state.slide) > 3.14 else 0
	var side := -1. if state.slide < 0. else 1.
	var offset := 0. if PlayerSettings.shared().reduced_motion else state.hurt * .143
	var center := p + Vector2(0, -8. + offset)
	draw_set_transform(center, .0, Vector2(side, 1.))
	draw_texture_rect_region(
		RIVET, Rect2(-31., -42., 62., 83.), Rect2(121. * frame, 0, 121, 162), tint
	)
	draw_set_transform(Vector2.ZERO)


func _gauge(p: Vector2) -> void:
	var filling := state.vent > 0
	var color := ALERT if filling else CELL
	if state.rewind.armed:
		color = GOLD
	draw_circle(p, 74., INK, true, -1., true)
	draw_circle(p, 70., WHITE, false, 2., true)
	draw_circle(p, 45., WASH, true, -1., true)
	var cells := (
		floori((1. - state.vent / float(RelayRun02.VENT)) * 10.) if filling else state.cells
	)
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
	var ready := relay.position.z >= -RelayRoute02.RANGE
	var tone := CELL if tags >= RelayRoute02.NEED else GOLD
	var count := str(tags) + "/" + str(RelayRoute02.NEED)
	var action := tr(&"RELAY__TAG")
	if tags >= RelayRoute02.NEED:
		action = tr(&"RELAY__READY")
		count = str(tags)
	if ready:
		action = tr(&"RELAY__FETCH")
		count = str(RelayRoute02.RELAY_LAYERS - layers) + "/" + str(RelayRoute02.RELAY_LAYERS)
	if tether:
		action = tr(&"RELAY__RETURN")
		count = "%d%%" % roundi(state.link.progress * 100. / RelayRetrieval02.TICKS)
	var p := Vector2(x - 134., 21.)
	_strip(p, 268., 37., WASH)
	_strip(p + Vector2(-8, 37), 268., 4., EMPTY)
	_strip(p + Vector2(-8, 37), maxf(1., 268. * state.meters / RelayRoute02.FINISH), 4., tone)
	_label(action, Vector2(x - 39., 46.), 17, WHITE)
	_label(count, Vector2(x + 87., 47.), 22, tone)


func _sight(p: Vector2) -> void:
	var locked := state.focus != null
	var tone := CELL if locked else WHITE
	var radius := 26. if locked else 39.
	var recent := (
		state.cooldown > 6 and state.struck != null and not RelayCurrent02.in_flight(state)
	)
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
