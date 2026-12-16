class_name RewireTickets09
extends RewirePrint09
## The dealer's foil backs, with a different stamp for each family of intent.
var d: RewireClock09
var calm: bool


func _draw() -> void:
	if d.stage == STAGE.REPLY:
		_showdown()
	elif d.stage == STAGE.END:
		_close()


func _showdown() -> void:
	var rel: float = smoothstep(0., 19., d.age) * (1. - smoothstep(-22., 0., d.age - d.duration()))
	var spread: float = .36 + .64 * rel if not calm else 1.
	var color: Color = MINT if d.flipped else GOLD
	for side: float in [-1., 1.]:
		for i: int in 2:
			var index: float = 2. - i
			var x: float = 645. + side * index * 174. * spread
			var y: float = 573. + index * 21. + (1. - rel) * 149.
			var rot: float = side * index * .105 * spread
			draw_set_transform(Vector2(x, y), rot, Vector2.ONE * (.864 + .1 * rel))
			_back(color, side)
	draw_set_transform(Vector2.ZERO)
	var sheet := Rect2(522, 418, 246, 316)
	halo(sheet, color, 21., 3.2)
	panel(sheet, INK, 21., PALE, 5.)
	panel(sheet.grow(-8.), SLATE, 16., color, 3.)
	panel(sheet.grow(-14.), DARK, 11.)
	var slot := Rect2(546, 571, 198, 121)
	panel(slot, INK, 11., color, 1.8)
	for s: float in [-1., 1.]:
		bolt(Vector2(645. + 91. * s, 451.), 11., color)
		bolt(Vector2(645. + 91. * s, 702.), 11., color)
	if d.flipped:
		_counter(color)


func _back(color: Color, side: float) -> void:
	panel(Rect2(-86, -121, 172, 251), SHADOW, 17.)
	var rect := Rect2(-86, -123, 172, 246)
	panel(rect, PALE, 18., BLACK, 5.)
	panel(rect.grow(-7.), DARK, 12.)
	panel(rect.grow(-14.), INK, 9., color, 2.)
	for i: float in [-1., 1.]:
		for j: float in [-1., 1.]:
			bolt(Vector2(j * 52., i * 87.), 13., color)
		draw_line(Vector2(-31, i * 92), Vector2(29, i * 92), color, 2., true)
		draw_line(Vector2(-22, i * 84), Vector2(22, i * 84), color, 2., true)
	for i: int in 8:
		var ray := Vector2.from_angle(PI * i * .25 + side * .176)
		draw_line(ray * 38., ray * 55., SLATE, 9., true)
	disc(Vector2.ZERO, 44., SLATE)
	draw_arc(Vector2.ZERO, 43., 0, TAU, 33, color, 2., true)
	disc(Vector2.ZERO, 35., DARK)
	bolt(Vector2.ZERO, 29., color)


func _counter(color: Color) -> void:
	var center := Vector2(645, 486)
	var angle: float = d.tick * .052
	bolt(center, 22., color)
	for i: int in 2:
		var dir: float = angle + i * PI
		draw_arc(center, 33., dir, dir + 2.42, 24, color, 5., true)
		var heading := Vector2.from_angle(dir)
		var p: Vector2 = center + heading * 33.
		var a: Vector2 = heading * 8.
		var b: Vector2 = heading.orthogonal() * 11.
		draw_colored_polygon(PackedVector2Array([p + a, p - a, p - b]), PAPER)


func _close() -> void:
	var cash: bool = d.vault >= 3
	if d.hp <= 0:
		return
	var count: int = 16 if calm else 60
	for i: int in count:
		var t: float = d.age - (i % 11) * 2.
		if t <= 0:
			continue
		var p: Vector2 = _pop(i, t)
		var angle: float = .67 * i + .171 * t
		draw_set_transform(p, angle, Vector2(maxf(.057, absf(sin(angle))), 1.))
		if cash:
			disc(Vector2.ZERO, 14., HEAT)
			disc(Vector2.ZERO, 11., GOLD)
			bolt(Vector2.ZERO, 8., PALE)
		else:
			var colors: Array[Color] = [GOLD, MINT, HEAT, PAPER, SKY]
			draw_rect(Rect2(-4, -9, 8, 18), colors[i % colors.size()])
	draw_set_transform(Vector2.ZERO)


func _pop(i: int, t: float) -> Vector2:
	var high: float = 10. + absf(sin(i * 1.389)) * 11.
	var along: float = .589 + cos(i * 2.761) * 12.
	if calm:
		high *= .55
		along *= .56
	var start := Vector2(280. if i % 2 else 998., 362.)
	return start + Vector2(along * t, -high * t + .171 * t * t)
