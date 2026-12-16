extends RefCounted
## Cut enamel speedometer and stopwatch. All artwork uses a 1280 by 800 design grid.
const INK := Color("131a32")
const NAVY := Color("222f4d")
const STEEL := Color("526689")
const GLINT := Color("fff3d4")
const MINT := Color("39ffc8")
const GOLD := Color("ffac13")
const HOT := Color("ff4518")
const DIAL := Vector2(1132, 661)
const ZERO := PI * .786
const SWEEP := TAU - ZERO
const GLASS := Color(.87, .914, 1., .092)
const SHADOW := Color(.033, .052, .118, .374)

var _pen: Control
var _figures := preload("res://dev/field/exit/digits.gd").new()


func draw(screen: Control, race: ExitChase04) -> void:
	_pen = screen
	_clock(race)
	_gauge(race)


func _clock(race: ExitChase04) -> void:
	for dir: float in [-1., 1.]:
		var pin := Vector2(640 + dir * 118., 37)
		_slash(pin, Vector2(31, 32), dir * .743, INK)
		_slash(pin, Vector2(24, 27), dir * .743, Color("f97e11"))
		_slash(pin - Vector2(dir * 4, 0), Vector2(3, 27), dir * .743, INK)
		_slash(pin + Vector2(dir * 10, -8), Vector2(21, 3), dir * .743, GOLD)
	var panel: PackedVector2Array = [
		Vector2(522, 21),
		Vector2(526, 15),
		Vector2(754, 15),
		Vector2(758, 21),
		Vector2(730, 56),
		Vector2(724, 59),
		Vector2(556, 59),
		Vector2(550, 56)
	]
	_plate(panel, NAVY)
	var bevel: PackedVector2Array = [
		Vector2(526, 24), Vector2(555, 56), Vector2(725, 56), Vector2(754, 24)
	]
	_pen.draw_polyline(bevel, STEEL, 4., true)
	_pen.draw_line(Vector2(533, 18), Vector2(747, 18), GLASS, 2., true)
	_watch(Vector2(568, 35), race.tick)
	var t: int = maxi(0, ExitChase04.TIME - race.tick)
	var value: String = (
		"%d:%02d.%02d" % [floori(t / 3600.), floori(t / 60.) % 60, floori(t * 100. / 60.) % 100]
	)
	_stamp(value, Vector2(661, 46), 22., HOT if t < 600 else GLINT)


func _watch(p: Vector2, tick: int) -> void:
	_pen.draw_circle(p + Vector2(0, 1), 20., INK, true, -1., true)
	_pen.draw_circle(p, 17., NAVY, true, -1., true)
	_pen.draw_arc(p, 14., 0., TAU, 54, GLINT, 3.8, true)
	for i: int in [-1, 0, 1]:
		var v := Vector2.from_angle(-PI * .5 + i * .867)
		var d: float = 21. if i == 0 else 17.1
		var len: float = 4.8 if i == 0 else 2.8
		_pen.draw_line(p + v * 13., p + v * d, GLINT, 3.5, true)
		var side := v.orthogonal() * len
		_pen.draw_line(p + v * d - side, p + v * d + side, GLINT, 3.2, true)
	var ray := Vector2.from_angle((tick % 60) / 60. * TAU - PI * .5)
	_pen.draw_line(p, p + ray * 10., GLINT, 2., true)
	_pen.draw_circle(p, 2.38, GLINT, true, -1., true)


func _gauge(race: ExitChase04) -> void:
	var shape := PackedVector2Array()
	for i: int in 70:
		@warning_ignore("return_value_discarded")
		shape.append(DIAL + Vector2.from_angle(ZERO + SWEEP * i / 69.) * 125.)
	shape.append_array(
		[
			DIAL + Vector2(125, 10),
			DIAL + Vector2(95, 83),
			DIAL + Vector2(82, 104),
			DIAL + Vector2(72, 109),
			DIAL + Vector2(-78, 109),
			DIAL + Vector2(-88, 102),
			DIAL + Vector2(-101, 89)
		]
	)
	_plate(shape, NAVY)
	_pen.draw_arc(DIAL, 120., ZERO, TAU, 96, GLINT, 3.7, true)
	_pen.draw_arc(DIAL, 122., 3.973, 5.324, 48, Color("fff9e8"), 2., true)
	for i: int in 14:
		var y: float = -68. + i * 5.
		var w: float = sqrt(79. * 79. - y * y)
		_pen.draw_line(DIAL + Vector2(-w, y), DIAL + Vector2(w, y), Color(.81, .75, .73, .079), 1.)
	_pen.draw_arc(DIAL, 99.5, ZERO, TAU, 96, INK, 37., true)
	for i: int in 10:
		var start: float = ZERO + SWEEP * i * .1 + .01
		var hue: Color = GOLD.lerp(HOT, pow(i / 9., 1.63))
		_pen.draw_arc(DIAL, 99.5, start, start + SWEEP * .096, 18, hue, 31., true)
		_pen.draw_arc(DIAL, 112., start, start + SWEEP * .096, 18, GLASS, 4., true)
		_tick(i)
	_face()
	_needle(ZERO + SWEEP * race.speed / 50.)
	_stamp(str(roundi(race.speed * 3.6)), DIAL + Vector2(34, 54), 40., GLINT)
	_boost(race)


func _tick(i: int) -> void:
	var ray := Vector2.from_angle(ZERO + SWEEP * i * .1)
	var half := Vector2.from_angle(ZERO + SWEEP * (i + .5) * .1)
	_pen.draw_line(DIAL + half * 85., DIAL + half * 93., NAVY, 1., true)
	_pen.draw_line(DIAL + ray * 83., DIAL + ray * 114., NAVY, 1.66, true)
	_pen.draw_line(DIAL + ray * 75., DIAL + ray * 81., Color("f7991d"), 3.1, true)


func _face() -> void:
	var rim: PackedVector2Array = [
		DIAL + Vector2(-98, 92),
		DIAL + Vector2(-23, 9),
		DIAL + Vector2(-16, 4),
		DIAL + Vector2(118, 4),
		DIAL + Vector2(125, 10)
	]
	_pen.draw_polyline(rim, INK, 9., true)
	_pen.draw_polyline(rim, GLINT, 4., true)
	_pen.draw_polyline(
		[
			DIAL + Vector2(-98, 93),
			DIAL + Vector2(-83, 105),
			DIAL + Vector2(-76, 107),
			DIAL + Vector2(72, 107),
			DIAL + Vector2(82, 101),
			DIAL + Vector2(104, 66)
		],
		GLINT,
		3.,
		true
	)
	_pen.draw_line(DIAL + Vector2(-62, 73), DIAL + Vector2(-80, 99), STEEL, 5., true)


func _needle(angle: float) -> void:
	var ray := Vector2.from_angle(angle)
	var wing := ray.orthogonal() * 8.7
	var end := DIAL + ray * 126.
	var tip: PackedVector2Array = [DIAL + wing, end, DIAL - wing]
	_pen.draw_polyline(tip, INK, 6., true)
	_pen.draw_colored_polygon(tip, GOLD)
	_pen.draw_colored_polygon([DIAL + wing, end, DIAL - wing * .7], GLINT)
	_pen.draw_circle(DIAL, 16.3, INK, true, -1., true)
	_pen.draw_circle(DIAL, 14.7, GOLD, true, -1., true)
	_pen.draw_circle(DIAL, 10.8, NAVY, true, -1., true)
	_pen.draw_circle(DIAL, 3.8, GLINT, true, -1., true)
	_pen.draw_arc(DIAL, 13., 3.7, 5.61, 12, GLINT, 1.3, true)


func _boost(race: ExitChase04) -> void:
	var bar: PackedVector2Array = [
		DIAL + Vector2(-54, 63),
		DIAL + Vector2(102, 63),
		DIAL + Vector2(79, 101),
		DIAL + Vector2(-75, 101)
	]
	_pen.draw_colored_polygon(bar, INK)
	var trim: Color = MINT if race.charged() else (GOLD if race.dash > 0 else STEEL)
	_pen.draw_line(bar[0], bar[1], trim, 3.8, true)
	var fuel: float = race.charge if race.drifting else race.dash / 84.
	for i: int in 8:
		var c: Color = Color("374967")
		if i < 8. * fuel:
			c = MINT if i < 6 else GOLD
			if race.drifting and not race.charged():
				c = Color("75abc9")
		var q := DIAL + Vector2(-49 + i * 17.82, 82)
		_slash(q, Vector2(15., 25.), .516, c)
		_slash(q + Vector2(4.4, -9), Vector2(14., 4.), .516, GLASS)


func _slash(c: Vector2, area: Vector2, shear: float, tint: Color) -> void:
	var offset := Vector2(-shear, 1.) * area.y * .5
	var w := Vector2(area.x * .5, 0.)
	_pen.draw_colored_polygon(
		[c - w - offset, c + w - offset, c + w + offset, c - w + offset], tint
	)


func _plate(points: PackedVector2Array, tint: Color) -> void:
	_pen.draw_colored_polygon(Transform2D(0., Vector2(0, 5)) * points, SHADOW)
	_pen.draw_colored_polygon(points, tint)
	@warning_ignore("return_value_discarded")
	points.append(points[0])
	_pen.draw_polyline(points, INK, 5.1, true)


func _stamp(value: String, p: Vector2, height: float, tint: Color) -> void:
	_figures.write(_pen, value, p + Vector2(-1., 2.8), height, INK)
	_figures.write(_pen, value, p, height, tint)
