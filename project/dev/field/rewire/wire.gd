class_name RewireWire09
extends RewirePrint09

var d: RewireClock09
var hand: RewireHand09
var board: RewireTheatre09


func _draw() -> void:
	if d.stage == STAGE.HAND and d.pick != d.END_TURN:
		_guide()
	elif d.stage == STAGE.PLAY and d.card == CARD.REWIRE:
		_bridge()


func _guide() -> void:
	var card: int = d.shoe.hand[d.pick]
	if (
		d.energy < d.COST[card]
		or not d.grid.legal(card, d.grid.hero)
		or board.circuit.hover != d.grid.EMPTY
	):
		return
	var direct: bool = RewireShoe09.attacks(card) or card in [CARD.REWIRE, CARD.MAGNET]
	var start: Vector2 = hand.focus
	var finish: Vector2 = board.project(board.courier.coat.global_position)
	if direct:
		finish = board.project(board.dealer.trunk.global_position + Vector3.UP * .365)
	if card == CARD.KEY:
		finish = board.project(board.vault.wheel.global_position)
	var direction: float = signf(finish.x - start.x)
	var bend: float = clampf(absf(finish.x - start.x) * .42, 61., 197.)
	var pole: Vector2 = finish + Vector2(-direction * bend, 107.)
	if card == CARD.KEY:
		pole = finish + Vector2(-direction * minf(43., bend * .51), 123.)
	var origin: Vector2 = start + Vector2(direction * 32, -114.)
	var pts := PackedVector2Array()
	for i: int in 29:
		var pos: Vector2 = start.bezier_interpolate(origin, pole, finish, i / 28.)
		@warning_ignore("return_value_discarded")
		pts.append(pos)
	_guideline(pts, GOLD if card == CARD.KEY else MINT)
	_sight(finish, true)


func _guideline(points: PackedVector2Array, tint: Color) -> void:
	draw_polyline(points, Color(INK, .74), 8., true)
	draw_polyline(points, Color(tint, .854), 4., true)
	var offset: float = 0. if board.calm else fmod(.24 * d.tick, 5.)
	for i: int in range(0, 25, 5):
		var n: float = i + offset
		var point: Vector2 = points[floori(n)].lerp(points[floori(n) + 1], n - floorf(n))
		disc(point, 5., PALE)


func _bridge() -> void:
	var start: Vector2 = board.project(board.courier.fist())
	var end: Vector2 = board.project(board.dealer.trunk.global_position + Vector3.UP * .322)
	var progress: float = smoothstep(15., 43., d.age) * (1. - smoothstep(68., 84., d.age))
	if progress <= .01:
		return
	var pts := PackedVector2Array()
	for i: int in 54:
		var u: float = progress * i / 53.
		var point: Vector2 = start.lerp(end, u)
		point.y += sin(PI * u) * (.336 * (d.age - 43.) + 7. * sin(d.age * .359 + 21. * u))
		@warning_ignore("return_value_discarded")
		pts.append(point)
	draw_polyline(pts, BLACK, 16., true)
	_tube(pts, MINT)
	if progress > .969:
		_sight(end)


func _tube(points: PackedVector2Array, col: Color) -> void:
	for i: int in 5:
		draw_polyline(points, Color(col, .089), 14. + 7. * i, true)
	draw_polyline(points, TURQ, 10., true)
	draw_polyline(points, col, 8., true)
	draw_polyline(points, PAPER, 4., true)
	var n: int = (d.tick >> 1) % points.size()
	disc(points[n], 5.4, PAPER)


func _sight(end: Vector2, pin: bool = false) -> void:
	var angle: float = .306 if board.calm else .022 * d.tick
	if pin:
		var gap: float = 22. + (0. if board.calm else 2. * sin(d.tick * .114))
		for i: int in 4:
			var center: float = PI * .5 * i + .21 * sin(angle)
			draw_arc(end, gap, center - .4, center + .4, 9, INK, 8., true)
			draw_arc(end, gap, center - .4, center + .4, 9, MINT, 4., true)
		return
	var r: float = 23. + 1.9 * sin(d.tick * .083)
	for i: int in 4:
		var axis: float = angle + PI * .5 * i
		var ray := Vector2.from_angle(axis)
		draw_arc(end, r, axis + .11, axis + 1.446, 14, Color(MINT, .37), 12., true)
		draw_arc(end, r, axis + .11, axis + 1.446, 14, PAPER, 4., true)
		draw_line(end + ray * 14., end + ray * 33., TURQ, 8., true)
		draw_line(end + ray * 14., end + ray * 33., PAPER, 4., true)
