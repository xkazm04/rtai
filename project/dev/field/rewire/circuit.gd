class_name RewireCircuit09
extends "res://dev/field/rewire/plate.gd"
## Projected axial board. Reprint only when a rule, hover or range changes.
const ORIGIN := Vector2(640, 319)
const SIZE := Vector2(72, 35)
var hover := RewireGrid09.EMPTY
var grid: RewireGrid09
var legal: bool
var can_shoot: bool
var step: float = -1.
var _stamp: Array[Variant]
var _game: RewireClock09
var _choosing: bool
var _finish: bool
var _attack: int = -1


static func cell(at: Vector2i) -> Vector2:
	return ORIGIN + Vector2((at.x * 2 + at.y) * SIZE.x, at.y * 1.5 * SIZE.y)


static func pick(g: RewireGrid09, screen: Vector2) -> Vector2i:
	for p: Vector2i in g.tiles:
		var v: Vector2 = (screen - cell(p)).abs()
		if v.x <= SIZE.x and v.y <= SIZE.y - v.x * (SIZE.y * .5 / SIZE.x):
			return p
	return g.EMPTY


func update(d: RewireClock09) -> void:
	_game = d
	grid = d.grid
	step = float(d.age) / grid.STRIDE if d.stage == STAGE.STEP else -1.
	_choosing = d.stage == STAGE.HAND
	_finish = d.stage == STAGE.END
	_attack = -1
	if (
		_choosing
		and d.pick != d.END_TURN
		and d.COST[d.shoe.hand[d.pick]] <= d.energy
		and (RewireShoe09.attacks(d.shoe.hand[d.pick]) or d.shoe.hand[d.pick] == CARD.MAGNET)
	):
		_attack = d.shoe.hand[d.pick]
	can_shoot = _attack >= 0 and _attack != CARD.MAGNET
	legal = grid.legal(_attack, hover if grid.order(hover) >= 0 else grid.hero)
	var k: Array[Variant] = [
		d.grid.hero,
		d.grid.house,
		d.grid.left,
		d.grid.zones,
		d.grid.anchor,
		_choosing,
		_finish,
		_attack,
		hover,
		d.flipped,
		d.shoe.night
	]
	if k != _stamp:
		_stamp = k
		queue_redraw()


func _draw() -> void:
	if not _game:
		return
	var g: RewireGrid09 = _game.grid
	for p: Vector2i in g.tiles:
		var center: Vector2 = cell(p)
		draw_set_transform(center + Vector2(0, 19), 0, Vector2(1.09, 1.08))
		draw_colored_polygon(PackedVector2Array(SHAPE), Color(BLACK, .55))
	for p: Vector2i in g.tiles:
		_tile(g, p)
	draw_set_transform(Vector2.ZERO)
	if _choosing and hover != g.EMPTY:
		_plot(g)
	if _attack in [CARD.BREAKER, CARD.MAGNET]:
		_landing(g)


func _tile(g: RewireGrid09, p: Vector2i) -> void:
	var center: Vector2 = cell(p)
	var threat: bool = not _finish and g.exposed(p) and not _game.flipped
	var can: bool = g.order(p) >= 0 and _choosing
	var port: bool = g.PORTS.has(p)
	var active: bool = hover == p and can
	var ink: Color = HEAT if threat else BLUE
	var base: Color = STEEL if _game.shoe.night else Color("374d75")
	var face: Color = base.lerp(COPPER, .71) if threat else base
	var strip: Color = MINT if can else ink
	if _finish:
		face = base.lerp(DEEP, .32)
	elif p == g.hero:
		face = TEAL
		strip = MINT
	elif p == g.house:
		face = RED
		strip = HEAT
	elif active:
		face = MINT
		strip = PAPER
	elif can:
		face = face.lerp(TEAL, .21)
	if port and not _finish and not active and not p in [g.hero, g.house]:
		face = Color("805032")
	_side(center, strip)
	draw_set_transform(center, 0, PLATE)
	_face(face, strip, can)
	_etch(p, threat)
	if not _finish:
		_print_tile(g, p, threat, active)


func _print_tile(g: RewireGrid09, p: Vector2i, threat: bool, active: bool) -> void:
	var port: bool = g.PORTS.has(p)
	var can: bool = g.order(p) >= 0 and _choosing
	var target: bool = can_shoot and g.legal(_attack, p)
	var ink: Color = INK if active else MINT
	if threat and p != g.house:
		for i: int in range(-2, 3):
			var x: float = i * 8.
			draw_line(
				Vector2(x - 2, 24 - absf(i) * 2), Vector2(x + 2, 18 - absf(i) * 2), GOLD, 3.8, true
			)
	if p in [g.house, g.hero]:
		if port:
			for side: int in [-1, 1]:
				var pin := Vector2(side * 54, 4)
				disc(pin, 12., BLACK)
				bolt(pin, 10.3, GOLD)
		return
	if port:
		disc(Vector2.ZERO, 17., Color(BLACK, .76))
		bolt(Vector2.ZERO, 13., HONEY)
	elif can:
		disc(Vector2.ZERO, 4., ink)
	if can and target:
		for dir: float in [-1., 1.]:
			var q := Vector2(29 * dir, 0)
			draw_line(q - Vector2(6 * dir, 6), q, ink, 2.6, true)
			draw_line(q - Vector2(6 * dir, -6), q, ink, 2.6, true)


func _landing(g: RewireGrid09) -> void:
	var point: Vector2i = hover if g.order(hover) >= 0 else g.hero
	if not g.legal(_attack, point):
		return
	var end: Vector2i = g.displacement(_attack, point)
	var at: Vector2 = cell(g.house)
	var arrive: Vector2 = cell(end)
	if end == g.house:
		if _attack == CARD.BREAKER:
			draw_arc(at, 35., .0, TAU, 22, GOLD, 3.1, true)
		return
	var axis: Vector2 = at.direction_to(arrive)
	var perp: Vector2 = axis.orthogonal()
	var tint: Color = GOLD if _attack == CARD.BREAKER else MINT
	for i: int in 2:
		var middle: Vector2 = at.lerp(arrive, .57 + .182 * i)
		var a: Vector2 = middle - axis * 7. + perp * 9.
		var b: Vector2 = middle + axis * 3.
		var c: Vector2 = middle - axis * 7. - perp * 9.
		draw_polyline([a, b, c], BLACK, 7., true)
		draw_polyline([a, b, c], tint, 3.3, true)
	draw_arc(arrive, 13., .0, TAU, 22, BLACK, 6., true)
	draw_arc(arrive, 13., .0, TAU, 22, tint, 2.7, true)


func _plot(g: RewireGrid09) -> void:
	var path: Array[Vector2i] = g.route(hover)
	for i: int in range(1, path.size()):
		var a: Vector2 = cell(path[i - 1])
		var b: Vector2 = cell(path[i])
		draw_line(a, b, INK, 9., true)
		draw_line(a, b, PAPER, 4., true)
		disc(b, 9., INK)
		disc(b, 5., MINT)
