class_name RewirePulse09
extends RewirePrint09


## Contact values retain their own origin and lifetime across multi-hit replies.
class Pop:
	var tick: int
	var point: Vector2
	var value: int
	var paint: Color
	var radius: float
	var guard: bool


var d: RewireClock09
var board: RewireTheatre09
var _notes: Array[Pop] = []
var _right: Vector2
var _left: Vector2
var _locks: int


func update() -> void:
	while not _notes.is_empty() and _notes[0].tick + 39 < d.tick:
		_notes.remove_at(0)
	_left = board.project(board.courier.coat.global_position) + Vector2(23, -2)
	_right = board.project(board.dealer.visor.global_position) - Vector2(23, 0)
	var dt: int = d.age - d.contact
	if d.stage == STAGE.PLAY and dt == 0:
		_player()
	if d.stage == STAGE.REPLY and dt >= 0 and dt % d.AGAIN == 0:
		if dt < d.HITS[d.index()] * d.AGAIN:
			_dealer()
	if _locks != d.vault:
		_locks = d.vault
		var point: Vector2 = board.project(board.vault.lights[_locks - 1].global_position)
		_add(point, 0, GOLD, .54)
	queue_redraw()


func _add(
	point: Vector2, value: int, col: Color, scale_factor: float = 1., guard: bool = false
) -> void:
	var note := Pop.new()
	note.tick = d.tick
	note.point = point
	note.value = value
	note.paint = col
	note.radius = scale_factor
	note.guard = guard
	_notes.append(note)


func _player() -> void:
	if RewireShoe09.attacks(d.card):
		var point: Vector2 = _right
		if d.card != CARD.ROLL:
			point = board.project(board.courier.fist())
		if d.change > 0:
			_add(point, -d.change, GOLD, 1.227 if d.card == CARD.BREAKER else 1.)
		if d.mark > 0:
			_add(point + Vector2(65, 2), -d.mark, SKY, .71, true)
	elif d.card == CARD.REWIRE:
		_add(_right + Vector2(0, 68), 0, MINT, .91)
	elif d.card in [CARD.CELL, CARD.TURBO]:
		_add(_left, 0, GOLD, .805)
	else:
		var amount: int = d.preview(d.card, d.precise)
		if d.card == CARD.MAGNET:
			amount = d.block
		_add(_left + Vector2(21, 8), amount, SKY, .773, true)
		if d.gain:
			_add(_left - Vector2(54, 0), d.gain, MINT, .8)


func _dealer() -> void:
	if d.flipped:
		if d.change or d.mark:
			_add(_right, -d.change if d.change else -d.mark, MINT, .904, d.change == 0)
	elif d.change > 0 or d.absorbed > 0:
		var point: Vector2 = _left + Vector2(27, 0)
		if d.absorbed > 0:
			_add(point, -d.absorbed, SKY, .756, true)
			point.x -= 88
		if d.change > 0:
			_add(point, -d.change, HEAT)
		if d.backfire:
			_add(_right, -d.backfire, MINT, .871)


func _draw() -> void:
	for note: Pop in _notes:
		var age: int = d.tick - note.tick
		if age < 21:
			_burst(note, age)
		if note.value:
			_amount(note, age)


func _amount(note: Pop, age: int) -> void:
	var u: float = float(age) / 39.
	var size: float = 1. - smoothstep(.767, 1., u)
	var path: float = 1. - (1. - u) * (1. - u)
	var p: Vector2 = note.point - Vector2(0., 24. + 91. * path)
	p.x += (-1. if p.x < 640. else 1.) * 47. * u
	if note.point.x > 700:
		p.x -= 173.
	p.y = maxf(121., p.y)
	var pop: float = 1. + .139 * sin(smoothstep(0., .39, u) * PI)
	draw_set_transform(p, .063 * sin(u * PI), Vector2.ONE * size * pop * note.radius)
	var size_px: int = 33 if note.guard else 39
	if note.guard:
		shield(Vector2(-36, 0), 16., note.paint)
	number(note.value, Vector2.ZERO, size_px, note.paint, 6)
	draw_set_transform(Vector2.ZERO)


func _burst(note: Pop, age: int) -> void:
	var t: float = float(age) / 21.
	var p: Vector2 = note.point
	var size: float = note.radius * (.66 if board.calm else 1.)
	var col := Color(note.paint, 1. - t)
	if t < .343:
		disc(p, 31. * size * (1. - t), Color(PAPER, .94 - t))
		disc(p, 53. * size * (1. - t), Color(col, .372 - t))
	var r: float = (.6 * t + .192) * 112. * size
	draw_arc(p, r, -.61, 4.35, 44, col, 6.6 * (1. - t) + .01, true)
	var count: int = 6 if board.calm else 15
	for i: int in count:
		var ray := Vector2.from_angle(2.4 * i + note.tick * .841)
		var trail: float = size * (1. - t) * (.6 + absf(sin(i * 1.398)))
		var head: Vector2 = p + ray * (11. + t * (94. + sin(i) * 51.)) * size
		var peak: Vector2 = head + ray * trail * 44.
		var side: Vector2 = ray.orthogonal() * trail * 5.
		draw_colored_polygon(PackedVector2Array([head + side, peak, head - side]), col)
		draw_line(head, peak, Color(PAPER, 1. - t), trail * 2. + .1, true)
