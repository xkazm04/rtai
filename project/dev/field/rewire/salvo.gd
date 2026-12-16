class_name RewireSalvo09
extends RewirePrint09
## Each ticket reaches the exact receiver on its hit tick. Reflected tickets
## follow a continuous loop, with a colour change as they turn back.
const FLIGHT: int = 19
var d: RewireClock09
var board: RewireTheatre09
var origin: Vector2
var _point: Vector2
var _other: Vector2


func update() -> void:
	_point = board.project(board.courier.coat.global_position) + Vector2(36, 0)
	_other = board.project(board.dealer.visor.global_position) + Vector2(-16, 0)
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
	if d.block > 0 and d.stage != STAGE.END:
		_protect()
	if d.stage == STAGE.PLAY and d.card in [CARD.DASH, CARD.PUNCH, CARD.BREAKER]:
		_dash()


func _at(t: float, index: int) -> Vector2:
	var high: Vector2 = origin + Vector2(-214, -168)
	var low: Vector2 = _point + Vector2(196, 133)
	if d.flipped:
		var u: float = 1. - absf(2. * t - 1.)
		var arc: Vector2 = Vector2(-sin(t * PI) * 471., sin(t * TAU) * (93. + index * 32.))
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
	var t: float = smoothstep(d.contact - 25, d.contact, d.age)
	if t <= 0. or d.age > d.contact:
		return
	var p: Vector2 = board.project(board.courier.fist()).lerp(_other, t)
	p.y -= 118. * sin(PI * t)
	for j: float in [-1., 1.]:
		var move := Vector2(j * 21, j * 17) * sin(PI * t)
		draw_set_transform(p + move, t * TAU * j, Vector2.ONE)
		panel(Rect2(-19, -19, 38, 38), INK, 6., GOLD, 3.)
		for dot: int in 6:
			disc(Vector2((dot % 2) * 16 - 8, (dot >> 1) * 10 - 10), 3.1, PAPER)
	draw_set_transform(Vector2.ZERO)


func _protect() -> void:
	var plate: Vector2 = _point + Vector2(49, 4)
	var color: Color = MINT if d.thorn else SKY
	draw_set_transform(plate, 0., Vector2(.59, 1.))
	shield(Vector2.ZERO, 56., Color(color, .35), Color(INK, .24))
	for i: int in 3:
		draw_arc(Vector2.ZERO, 67. + i * 8., -.94, .94, 26, Color(color, .636 - i * .2), 4., true)
	draw_set_transform(Vector2.ZERO)


func _dash() -> void:
	var tail: float = sin(PI * smoothstep(-22, 8, d.age - d.contact))
	if tail < .02 or board.calm:
		return
	for i: int in 13:
		var n: float = sin(i * 3.179 + 1.394)
		var from: Vector2 = _point + Vector2(-94. - 108. * absf(n), n * 83.)
		var to: Vector2 = from + Vector2(-88. - 109. * sin(i * 15.), 9.) * tail
		var col: Color = GOLD if i % 3 == 0 else MINT
		draw_line(from, to, Color(col, .55 * tail), 6., true)
		draw_line(from, to, Color(PAPER, .93 * tail), 2., true)
