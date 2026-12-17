class_name RewireCircuit09
extends RewirePrint09
## Projected axial board. Reprint only when a rule, hover or range changes.
const PLATE = preload("res://dev/field/rewire/plate.gd")
const ORIGIN := Vector2(640, 319)
const SIZE := Vector2(72, 35)
var hover := RewireGrid09.EMPTY
var grid: RewireGrid09
var legal: bool
var can_shoot: bool
var step: float = -1.
var _stamp: Array[Variant]
var _cells: Array[PLATE] = []
var _choosing: bool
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
	grid = d.grid
	step = float(d.age) / grid.STRIDE if d.stage == STAGE.STEP else -1.
	_choosing = d.stage == STAGE.HAND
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
		d.stage == STAGE.END,
		_attack,
		hover,
		d.flipped,
		d.shoe.night
	]
	if k != _stamp:
		_stamp = k
		if _cells.is_empty():
			_build()
		for plate: PLATE in _cells:
			plate.update(d, hover, _attack)
		queue_redraw()


# Keep the original painter order. Shadows and tiles sit behind the
# parent, which draws the route and push/pull arrows last.
func _build() -> void:
	var shadow := Node2D.new()
	shadow.show_behind_parent = true
	@warning_ignore("return_value_discarded")
	shadow.draw.connect(_shadows.bind(shadow))
	add_child(shadow)
	for p: Vector2i in grid.tiles:
		var plate := PLATE.new()
		plate.show_behind_parent = true
		plate.tile = p
		plate.center = cell(p)
		_cells.append(plate)
		add_child(plate)


func _shadows(shadow: Node2D) -> void:
	var shape := PackedVector2Array(PLATE.SHAPE)
	for p: Vector2i in grid.tiles:
		shadow.draw_set_transform(cell(p) + Vector2(0, 19), 0, Vector2(1.09, 1.08))
		shadow.draw_colored_polygon(shape, Color(BLACK, .55))


func _draw() -> void:
	if not grid:
		return
	if _choosing and hover != grid.EMPTY:
		_plot(grid)
	if _attack in [CARD.BREAKER, CARD.MAGNET]:
		_landing(grid)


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
