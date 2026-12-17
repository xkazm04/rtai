extends RefCounted
## Cutaway tachometer at the bottom right. The red lens uses true road speed.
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


func draw(screen: Control, race: ExitChase04) -> void:
	_pen = screen
	_gauge(race)
	_boost(race)
	_clock(race)


func _clock(race: ExitChase04) -> void:
	var t: int = maxi(0, ExitChase04.TIME - race.tick) + 59
	var value: String = "%d:%02d" % [floori(t / 3600.), floori(t / 60.) % 60]
	_stamp(value, Vector2(184, 52), 23., RED if t < 600 else WHITE)


func _gauge(race: ExitChase04) -> void:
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
	var needle := Vector2.from_angle(ZERO + SWEEP * race.speed / 49.)
	var tip := DIAL + needle * 97.
	var side := needle.orthogonal() * 6.
	_pen.draw_line(DIAL, tip, Color(1., .139, .004, .37), 12., true)
	_pen.draw_colored_polygon([DIAL - side, DIAL + side, tip], RED)
	_pen.draw_line(DIAL, tip, GOLD, 2., true)
	_pen.draw_circle(DIAL, 11., RED, true, -1., true)
	_pen.draw_circle(DIAL, 8., INK, true, -1., true)
	_stamp(str(roundi(race.speed * 3.6)), DIAL + Vector2(-55, 4), 26., WHITE)


func _boost(race: ExitChase04) -> void:
	var fuel: float = race.charge if race.drifting else race.dash / 84.
	var trim: Color = LIME if race.charged() else (GOLD if race.dash else PINK)
	for i: int in 12:
		var q := DIAL + Vector2(-132 + i * 17.77, 29)
		var edge := Vector2(6, -14)
		var w := Vector2(8, 0)
		var shape: PackedVector2Array = [q - w, q + w, q + w + edge, q - w + edge]
		var color: Color = trim if i < fuel * 12. else Color("481331")
		_pen.draw_colored_polygon(shape, color)
		@warning_ignore("return_value_discarded")
		shape.append(shape[0])
		_pen.draw_polyline(shape, INK, 2.1, true)


func _stamp(value: String, p: Vector2, height: float, tint: Color) -> void:
	_figures.write(_pen, value, p + Vector2(-1., 2.8), height, INK)
	_figures.write(_pen, value, p, height, tint)
