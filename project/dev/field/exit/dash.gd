extends Control
## Retain dial commands and change the three readouts independently. The needle
## follows the unrounded speed even when the displayed integer has not changed.
const INK := Color("180b17")
const GOLD := Color("ffbf30")
const LIME := Color("bdfd35")
const RED := Color("ff360a")
const WHITE := Color("fff5d5")
const PINK := Color("ff2565")
const FACE := preload("res://dev/field/exit/meter_face.gd")
const DIAL := FACE.DIAL
var _plate := FACE.new()
var _pen: Control
var _figures := preload("res://dev/field/exit/digits.gd").new()
var _needle_layer: Control
var _speed_layer: Control
var _charge_layer: Control
var _time_layer: Control
var _speed: float = -1.
var _kmh: int = -1
var _seconds: int = -1
var _lit: int = -1
var _accent: Color


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_needle_layer = _layer(_needle)
	_speed_layer = _layer(_speed_text)
	_charge_layer = _layer(_boost)
	_time_layer = _layer(_clock)


func _layer(stroke: Callable) -> Control:
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	@warning_ignore("return_value_discarded")
	layer.draw.connect(_paint.bind(layer, stroke))
	return layer


func _paint(target: Control, stroke: Callable) -> void:
	_pen = target
	var unit: float = minf(size.x / 1280., size.y / 800.)
	_pen.draw_set_transform((size - Vector2(1280, 800) * unit) * .5, 0., Vector2.ONE * unit)
	stroke.call()


func sync(race: ExitChase04) -> void:
	var seconds: int = ceili(maxi(0, ExitChase04.TIME - race.tick) / 60.)
	var kmh: int = roundi(race.speed * 3.6)
	var fuel: float = race.charge if race.drifting else race.dash / 84.
	var lit: int = clampi(ceili(fuel * 12.), 0, 12)
	var accent: Color = LIME if race.charged() else (GOLD if race.dash else PINK)
	if _speed != race.speed:
		_speed = race.speed
		_needle_layer.queue_redraw()
	if _kmh != kmh:
		_kmh = kmh
		_speed_layer.queue_redraw()
	if _seconds != seconds:
		_seconds = seconds
		_time_layer.queue_redraw()
	if _lit != lit or _accent != accent:
		_lit = lit
		_accent = accent
		_charge_layer.queue_redraw()


func _clock() -> void:
	var value: String = "%d:%02d" % [floori(_seconds / 60.), _seconds % 60]
	_stamp(value, Vector2(209, 58), 24., RED if _seconds < 10 else WHITE)


func _draw() -> void:
	_paint(self, _gauge)


func _gauge() -> void:
	_plate.draw(_pen)


func _needle() -> void:
	var unit := Vector2.from_angle(FACE.ZERO + FACE.SWEEP * _speed / 50.)
	var tip := DIAL + unit * FACE.RADIUS * .89
	var side := (tip - DIAL).normalized().orthogonal() * 5.4
	_pen.draw_line(DIAL, tip, Color("ff4a083e"), 13., true)
	_pen.draw_colored_polygon([DIAL - side, DIAL + side, tip], RED)
	_pen.draw_line(DIAL, tip, GOLD, 2.3, true)
	_pen.draw_circle(DIAL, 13., INK, true, -1., true)
	_pen.draw_circle(DIAL, 10., Color("ff6632"), true, -1., true)
	_pen.draw_circle(DIAL, 7.7, Color("582527"), true, -1., true)
	_pen.draw_circle(DIAL + Vector2(0, -1), 5., INK, true, -1., true)
	_pen.draw_arc(DIAL, 6., PI * 1.08, PI * 1.63, 10, WHITE, 1., true)


func _speed_text() -> void:
	_stamp(str(_kmh), DIAL + Vector2(-72, 6), 26., WHITE)


func _boost() -> void:
	for i: int in 12:
		var q := DIAL + Vector2(-124 + i * 16.91, 29)
		var edge := Vector2(5, -11)
		var w := Vector2(7.43, 0)
		var shape: PackedVector2Array = [q - w, q + w, q + w + edge, q - w + edge]
		var color: Color = _accent if i < _lit else Color("511d30")
		_pen.draw_colored_polygon(shape, color)
		_pen.draw_line(q - w + edge, q + w + edge, color.lightened(.26), 1.2, true)
	var marker := DIAL + Vector2(-74., 34)
	_pen.draw_colored_polygon([marker, marker + Vector2(8, 0), marker + Vector2(4, -5)], LIME)


func _stamp(value: String, p: Vector2, height: float, tint: Color) -> void:
	_figures.write(_pen, value, p + Vector2(-1., 2.8), height, INK)
	_figures.write(_pen, value, p, height, tint)
