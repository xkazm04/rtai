extends Control
## Retain dial commands and change the three readouts independently. The needle
## follows the unrounded speed even when the displayed integer has not changed.
const INK := Color("180b17")
const GOLD := Color("ffbf30")
const LIME := Color("bdfd35")
const RED := Color("ff360a")
const WHITE := Color("fff5d5")
const PINK := Color("ff2565")
const DIAL := Vector2(1149, 735)
const ZERO := PI * .997
const SWEEP := PI * .785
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
	_stamp(value, Vector2(184, 52), 23., RED if _seconds < 10 else WHITE)


func _draw() -> void:
	_paint(self, _gauge)


func _gauge() -> void:
	var frame := PackedVector2Array()
	for i: int in 47:
		var ray := Vector2.from_angle(ZERO + SWEEP * i / 46.)
		var arc := Vector2(ray.x * 132., ray.y * 109.)
		@warning_ignore("return_value_discarded")
		frame.append(DIAL + arc)
	frame.append_array([DIAL + Vector2(106, -53), DIAL + Vector2(79, 14), DIAL + Vector2(-136, 14)])
	_pen.draw_colored_polygon(frame, Color(.083, .012, .026, .87))
	@warning_ignore("return_value_discarded")
	frame.append(frame[0])
	_pen.draw_polyline(frame, INK, 7., true)
	_pen.draw_polyline(frame, GOLD, 2., true)
	for i: int in 23:
		var ray := Vector2.from_angle(ZERO + SWEEP * i / 23.)
		var hue: Color = WHITE if i < 13 else (RED if i >= 18 else GOLD)
		var arc := Vector2(ray.x * 123., ray.y * 99.)
		var outer := DIAL + arc
		var thick: float = 6. if i >= 18 else 3.
		_pen.draw_line(outer, outer - ray * (21. if i % 2 == 0 else 10.), hue, thick, true)


func _needle() -> void:
	var needle := Vector2.from_angle(ZERO + SWEEP * _speed / 49.)
	var tip := DIAL + needle * 97.
	var side := needle.orthogonal() * 6.
	_pen.draw_line(DIAL, tip, Color(1., .139, .004, .37), 12., true)
	_pen.draw_colored_polygon([DIAL - side, DIAL + side, tip], RED)
	_pen.draw_line(DIAL, tip, GOLD, 2., true)
	_pen.draw_circle(DIAL, 11., RED, true, -1., true)
	_pen.draw_circle(DIAL, 8., INK, true, -1., true)


func _speed_text() -> void:
	_stamp(str(_kmh), DIAL + Vector2(-55, 4), 26., WHITE)


func _boost() -> void:
	for i: int in 12:
		var q := DIAL + Vector2(-132 + i * 17.77, 29)
		var edge := Vector2(6, -14)
		var w := Vector2(8, 0)
		var shape: PackedVector2Array = [q - w, q + w, q + w + edge, q - w + edge]
		var color: Color = _accent if i < _lit else Color("481331")
		_pen.draw_colored_polygon(shape, color)
		@warning_ignore("return_value_discarded")
		shape.append(shape[0])
		_pen.draw_polyline(shape, INK, 2.1, true)


func _stamp(value: String, p: Vector2, height: float, tint: Color) -> void:
	_figures.write(_pen, value, p + Vector2(-1., 2.8), height, INK)
	_figures.write(_pen, value, p, height, tint)
