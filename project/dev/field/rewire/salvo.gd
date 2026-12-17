class_name RewireSalvo09
extends "res://dev/field/rewire/charge.gd"
## Each ticket reaches the exact receiver on its hit tick. Reflected tickets
## follow a continuous loop, with a colour change as they turn back.
const FLIGHT: int = 19
var origin: Vector2


func update() -> void:
	_dir = 1. if board.dealer.position.x >= board.courier.position.x else -1.
	_point = board.project(board.courier.coat.global_position) + Vector2(8 * _dir, 0)
	_other = board.project(board.dealer.visor.global_position) + Vector2(-8 * _dir, 0)
	if d.stage == STAGE.PLAY and d.card == CARD.ROLL and d.age == d.contact - 20:
		origin = board.project(board.courier.cannon.muzzle())
	if d.stage == STAGE.REPLY and d.age == d.contact - FLIGHT - 1:
		origin = board.project(board.dealer.held.global_position)
	queue_redraw()


func _draw() -> void:
	if d.stage == STAGE.REPLY:
		var dt: int = d.age - d.contact
		for i: int in d.HITS[d.index()]:
			if d.dealer > 0 and d.hp > 0 and d.vault < 3:
				_throw(dt - i * d.AGAIN, i)
	elif d.stage == STAGE.PLAY and d.card == CARD.ROLL:
		_dice()
	_benefits()
	if d.stage == STAGE.PLAY and d.card in [CARD.DASH, CARD.PUNCH, CARD.BREAKER]:
		_dash()
		if d.card == CARD.BREAKER:
			_shove()
	elif d.stage == STAGE.PLAY and d.card == CARD.MAGNET:
		_coil()


func _at(t: float, index: int) -> Vector2:
	var high: Vector2 = origin + Vector2(-97 * _dir, -72)
	var low: Vector2 = _point + Vector2(107 * _dir, 83)
	if d.flipped:
		var u: float = 1. - absf(2. * t - 1.)
		var arc: Vector2 = Vector2(
			-sin(t * PI) * minf(335., maxf(127., origin.x - 42.)),
			sin(t * TAU) * (61. + index * 22.)
		)
		return origin.lerp(_other, t) + arc + Vector2.UP * 29. * u
	var point: Vector2 = origin.bezier_interpolate(high, low, _point, t)
	point.y += sin(t * PI) * (index - 1) * 65.
	return point


func _throw(dt: int, index: int) -> void:
	if dt < -FLIGHT or dt > 0:
		return
	var t: float = 1. + float(dt) / FLIGHT
	var p: Vector2 = _at(t, index)
	var color: Color = MINT if d.flipped and t >= .5 else GOLD
	var count: int = 4 if board.calm else 13
	for i: int in range(count, 0, -1):
		var a: Vector2 = _at(maxf(0., t - (i - 1) * .019), index)
		var b: Vector2 = _at(maxf(0., t - i * .019), index)
		var intensity: float = 1. - float(i) / count
		draw_line(a, b, Color(color, .37 * intensity), 28. * intensity + 1., true)
		draw_line(a, b, Color(PAPER, .64 * intensity), 7. * intensity + 1., true)
	var size: float = .79 + .61 * sin(PI * t)
	draw_set_transform(p, -.156 - t * TAU * (1. if board.calm else 2.), Vector2.ONE * size)
	var rect := Rect2(-21, -29, 42, 58)
	panel(rect.grow(3.), BLACK, 4.)
	panel(rect, INK, 4., color, 3.)
	bolt(Vector2.ZERO, 18., color)
	draw_set_transform(Vector2.ZERO)


func _dice() -> void:
	var t: float = 1. + (d.age - d.contact) / 20.
	if t < 0. or t > 1.:
		return
	var angle: float = (origin.direction_to(_other)).angle()
	if t < .28:
		var flash: float = 1. - t / .28
		disc(origin, 34 * flash, Color(GOLD, .3))
		for i: int in 8:
			var dir := Vector2.from_angle(angle + i * .785)
			draw_line(origin, origin + dir * flash * (36 if i % 2 else 66), PAPER, 5. * flash, true)
	for j: float in [-1., 1.]:
		var color: Color = GOLD if j > 0 else MINT
		var point: Vector2 = _slug(t, j)
		for n: int in 7:
			var s: float = 1. - float(n) / 7
			var a: Vector2 = _slug(maxf(0., t - n * .037), j)
			var b: Vector2 = _slug(maxf(0., t - (n + 1) * .037), j)
			draw_line(a, b, Color(color, .39 * s), 29. * s, true)
			draw_line(a, b, Color(PAPER, .98 * s), 11. * s, true)
		var spin: float = t * TAU * j * (.35 if board.calm else .861)
		draw_set_transform(point, spin, Vector2.ONE * (.67 + .26 * sin(t * PI)))
		panel(Rect2(-21, -21, 42, 42), BLACK, 6., PALE, 2.)
		panel(Rect2(-18, -18, 36, 36), INK, 6., color, 3.)
		for dot: int in 6:
			disc(Vector2((dot % 2) * 14 - 7, (dot >> 1) * 9 - 9), 2.72, PAPER)
		draw_set_transform(Vector2.ZERO)


func _slug(t: float, side: float) -> Vector2:
	var bend: Vector2 = origin.direction_to(_other).orthogonal() * side * 33.
	return origin.lerp(_other, t) + (bend + Vector2.UP * 29.) * sin(t * PI)


func _dash() -> void:
	var tail: float = sin(PI * smoothstep(-22, 8, d.age - d.contact))
	if tail < .02 or board.calm:
		return
	var start: Vector2 = board.project(board.courier.anchor)
	var axis: Vector2 = start.direction_to(board.project(board.dealer.position))
	if axis.is_zero_approx():
		return
	var normal: Vector2 = axis.orthogonal()
	for i: int in 13:
		var n: float = sin(i * 3.179 + 1.394)
		var from: Vector2 = _point + normal * n * 48. - axis * (47. + 63. * absf(n))
		var to: Vector2 = from - axis * (61. + 51. * sin(i * 15.)) * tail
		var col: Color = GOLD if i % 3 == 0 else MINT
		draw_line(from, to, Color(col, .55 * tail), 6., true)
		draw_line(from, to, Color(PAPER, .93 * tail), 2., true)


func _shove() -> void:
	var age: int = d.age - d.contact
	if board.calm or age < 1 or age >= 26:
		return
	var jam: bool = d.grid.contact == d.grid.EMPTY
	var point: Vector2 = board.project(board.dealer.position) - Vector2(0, 7.)
	var axis: Vector2 = board.project(board.courier.anchor).direction_to(point)
	var normal: Vector2 = axis.orthogonal()
	var strength: float = 1. - smoothstep(2., 26., age)
	var u: float = age * .056
	for i: int in 19:
		var side: float = cos(2.398 * i)
		var t: float = sin(.89 + i * 4.118)
		var ray: Vector2 = axis * t + normal * side if jam else normal * side * .56 - axis
		var block: Vector2 = normal * (58. * side)
		var end: Vector2 = point + block + ray * u * (58. + 39. * t)
		end.y += (122. * u - 103. - 52. * t) * u
		var tint: Color = HEAT if i % 3 == 0 else GOLD
		var tip: Vector2 = end + ray * strength * 29.
		draw_line(end, tip, Color(tint, .36 * strength), 11., true)
		draw_line(end, tip, Color(tint, .92 * strength), 4., true)
		draw_line(end, tip, Color(PAPER, strength), 1.7, true)


func _coil() -> void:
	var t: float = float(d.age - d.contact)
	var charge: float = smoothstep(-39., -5., t) * (1. - smoothstep(11., 27., t))
	if charge < .02:
		return
	var end: Vector2 = board.project(board.dealer.trunk.global_position + Vector3.UP * .32)
	for i: int in 2:
		var start: Vector2 = board.project(
			board.courier.gloves[i].to_global(Vector3(0, -.49, .064))
		)
		var normal: Vector2 = start.direction_to(end).orthogonal()
		var tint: Color = SKY if i else MINT
		var points := PackedVector2Array()
		for j: int in 38:
			var u: float = j / 37.
			var wave: float = sin(u * TAU * 3. + .21 * t) * (3. if board.calm else 14.)
			var p: Vector2 = start.lerp(end, u) + normal * (2 * i - 1) * (wave + 11.) * sin(PI * u)
			@warning_ignore("return_value_discarded")
			points.append(p)
		draw_polyline(points, Color(tint, .32 * charge), 18., true)
		draw_polyline(points, Color(tint, .91 * charge), 6.7, true)
		draw_polyline(points, Color(PAPER, .95 * charge), 3., true)
		if not board.calm:
			disc(points[37 - ((d.age + 9 * i) * 2) % 38], 7. * charge, PAPER)
