extends RewirePrint09
## Enamel, rim and engraved seams. The overlay supplies rule-dependent colours.
const PLATE := Vector2(1., .875)
const SHAPE: Array[Vector2] = [
	Vector2(0, -40),
	Vector2(72, -20),
	Vector2(72, 20),
	Vector2(0, 40),
	Vector2(-72, 20),
	Vector2(-72, -20),
	Vector2(0, -40)
]
const COPPER := Color("bd5036")
const HONEY := Color("ffcb64")
const BLUE := Color("4a6f98")
const STEEL := Color("293753")
const DEEP := Color("10192f")

var tile: Vector2i
var center: Vector2
var active: bool
var finish: bool
var can: bool
var threat: bool
var target: bool
var enemy: bool
var occupied: bool
var port: bool
var _face_stamp: Array[Variant]
var _stamp: Array[Variant]
var _face_color: Color
var _edge_color: Color
var _detail := RewirePrint09.new()
var _marks := RewirePrint09.new()


func _ready() -> void:
	port = RewireGrid09.PORTS.has(tile)
	@warning_ignore("return_value_discarded")
	_detail.draw.connect(_engrave)
	@warning_ignore("return_value_discarded")
	_marks.draw.connect(_icons)
	add_child(_detail)
	add_child(_marks)


# Retain the three command lists independently. Changing a card may
# change its reach marks but never the enamel or the etched factory lines.
func update(d: RewireClock09, hover: Vector2i, attack: int) -> void:
	var g: RewireGrid09 = d.grid
	finish = d.stage == STAGE.END
	var border: bool = not finish and g.exposed(tile) and not d.flipped
	if border != threat:
		threat = border
		_detail.queue_redraw()
	enemy = tile == g.house
	occupied = tile == g.hero or enemy
	can = d.stage == STAGE.HAND and g.order(tile) >= 0
	active = can and hover == tile
	target = can and attack >= 0 and attack != CARD.MAGNET and g.legal(attack, tile)
	var key: Array[Variant] = [finish, threat, enemy, occupied, can, active, target]
	if _stamp != key:
		_stamp = key
		_marks.queue_redraw()
	_tone(d, g)


func _tone(d: RewireClock09, g: RewireGrid09) -> void:
	var ink: Color = HEAT if threat else BLUE
	var base: Color = STEEL if d.shoe.night else Color("374d75")
	var face: Color = base.lerp(COPPER, .71) if threat else base
	var strip: Color = MINT if can else ink
	if finish:
		face = base.lerp(DEEP, .32)
	elif tile == g.hero:
		face = TEAL
		strip = MINT
	elif tile == g.house:
		face = RED
		strip = HEAT
	elif active:
		face = MINT
		strip = PAPER
	elif can:
		face = face.lerp(TEAL, .21)
	if port and not finish and not active and not occupied:
		face = Color("805032")
	var colors: Array[Variant] = [face, strip, can]
	if _face_stamp != colors:
		_face_stamp = colors
		_face_color = face
		_edge_color = strip
		queue_redraw()


func _draw() -> void:
	_side(center, _edge_color)
	draw_set_transform(center, 0, PLATE)
	_face(_face_color, _edge_color, can)


func _side(p: Vector2, accent: Color) -> void:
	draw_set_transform(p + Vector2(0, 12), 0, PLATE)
	draw_colored_polygon(PackedVector2Array(SHAPE), BLACK)
	draw_polyline(PackedVector2Array(SHAPE), BLACK, 4., true)
	draw_set_transform(p + Vector2(0, 8), 0, PLATE)
	draw_colored_polygon(PackedVector2Array(SHAPE), DEEP)
	draw_line(Vector2(-70, 20), Vector2(0, 40), SLATE, 4., true)
	draw_line(Vector2(-64, 23), Vector2(-29, 33), accent, 2., true)
	draw_line(Vector2(24, 34), Vector2(55, 25), Color(accent, .68), 2., true)


func _face(face: Color, strip: Color, reachable: bool) -> void:
	draw_colored_polygon(PackedVector2Array(SHAPE), DEEP)
	var rim := PackedVector2Array()
	var edge := PackedVector2Array()
	for point: Vector2 in SHAPE:
		@warning_ignore("return_value_discarded")
		rim.append(point * .932)
		@warning_ignore("return_value_discarded")
		edge.append(point * .822)
	draw_colored_polygon(rim, face)
	draw_polyline(rim, strip, 2.4 if reachable else 1.65, true)
	draw_polyline(edge, Color(BLACK, .32), 1.2, true)
	var facet := PackedVector2Array([edge[0], edge[1], Vector2(59, 0), Vector2(12, 12), edge[5]])
	draw_colored_polygon(facet, Color(PAPER, .061))


func _engrave() -> void:
	_detail.draw_set_transform(center, 0, PLATE)
	for side: int in [-1, 1]:
		var pin := Vector2(side * 55, 0)
		_detail.disc(pin, 2.9, Color(BLACK, .57))
		_detail.disc(pin - Vector2(0, .84), 1.43, Color(PALE, .62))
		_detail.draw_line(
			Vector2(side * 53, -20), Vector2(side * 9, -32), Color(PALE, .62), 1.52, true
		)
	_etch()


# Registered factory markings, guide grooves and a few missing chips.
# The same plate is identifiable on returning to a cell.
func _etch() -> void:
	var n: int = tile.x + 7 * tile.y
	var accent := Color(PALE, .19)
	var shade := Color(DEEP, .284)
	for side: int in [-1, 1]:
		var lead := Vector2(side * 43, -17)
		var tail := Vector2(side * 27, -21)
		_detail.draw_line(lead, tail, shade, 2., true)
		_detail.draw_line(lead + Vector2.DOWN * 2, tail + Vector2.DOWN * 2, accent, 1., true)
		for j: int in 3:
			var p := Vector2(side * (42 - j * 5), 11)
			var q := p + Vector2(-3, 4)
			_detail.draw_line(p, q, shade, 2., true)
	if threat:
		_detail.draw_line(Vector2(-34, -9), Vector2(-23, -9), Color(GOLD, .73), 2., true)
		_detail.draw_line(Vector2(23, -9), Vector2(34, -9), Color(GOLD, .73), 2., true)
	for j: int in 7:
		var chip := Vector2(sin(j * 2.7 + n) * 47., cos(j * 5.9 + n) * 12.)
		var t: float = 2. + sin(n * 3.1 + j) * 1.1
		_detail.draw_line(chip, chip + Vector2(t, -t * .678), accent if j % 2 else shade, 1., true)


func _icons() -> void:
	if finish:
		return
	_marks.draw_set_transform(center, 0, PLATE)
	var ink: Color = INK if active else MINT
	if threat and not enemy:
		for i: int in range(-2, 3):
			var x: float = i * 8.
			_marks.draw_line(
				Vector2(x - 2, 24 - absf(i) * 2), Vector2(x + 2, 18 - absf(i) * 2), GOLD, 3.8, true
			)
	if occupied:
		if port:
			for side: int in [-1, 1]:
				var pin := Vector2(side * 54, 4)
				_marks.disc(pin, 12., BLACK)
				_marks.bolt(pin, 10.3, GOLD)
		return
	if port:
		_marks.disc(Vector2.ZERO, 17., Color(BLACK, .76))
		_marks.bolt(Vector2.ZERO, 13., HONEY)
	elif can:
		_marks.disc(Vector2.ZERO, 4., ink)
	if can and target:
		for dir: float in [-1., 1.]:
			var q := Vector2(29 * dir, 0)
			_marks.draw_line(q - Vector2(6 * dir, 6), q, ink, 2.6, true)
			_marks.draw_line(q - Vector2(6 * dir, -6), q, ink, 2.6, true)
