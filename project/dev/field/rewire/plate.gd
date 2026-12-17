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


func _side(p: Vector2, accent: Color) -> void:
	draw_set_transform(p + Vector2(0, 12), 0, PLATE)
	draw_colored_polygon(PackedVector2Array(SHAPE), BLACK)
	draw_polyline(PackedVector2Array(SHAPE), BLACK, 4., true)
	draw_set_transform(p + Vector2(0, 8), 0, PLATE)
	draw_colored_polygon(PackedVector2Array(SHAPE), DEEP)
	draw_line(Vector2(-70, 20), Vector2(0, 40), SLATE, 4., true)
	draw_line(Vector2(-64, 23), Vector2(-29, 33), accent, 2., true)
	draw_line(Vector2(24, 34), Vector2(55, 25), Color(accent, .68), 2., true)


func _face(face: Color, strip: Color, can: bool) -> void:
	draw_colored_polygon(PackedVector2Array(SHAPE), DEEP)
	var rim := PackedVector2Array()
	var edge := PackedVector2Array()
	for point: Vector2 in SHAPE:
		@warning_ignore("return_value_discarded")
		rim.append(point * .932)
		@warning_ignore("return_value_discarded")
		edge.append(point * .822)
	draw_colored_polygon(rim, face)
	draw_polyline(rim, strip, 2.4 if can else 1.65, true)
	draw_polyline(edge, Color(BLACK, .32), 1.2, true)
	var facet := PackedVector2Array([edge[0], edge[1], Vector2(59, 0), Vector2(12, 12), edge[5]])
	draw_colored_polygon(facet, Color(PAPER, .061))
	for side: int in [-1, 1]:
		var pin := Vector2(side * 55, 0)
		disc(pin, 2.9, Color(BLACK, .57))
		disc(pin - Vector2(0, .84), 1.43, Color(PALE, .62))
		draw_line(Vector2(side * 53, -20), Vector2(side * 9, -32), Color(PALE, .62), 1.52, true)


# Registered factory markings, guide grooves and a few missing chips.
# The same plate is identifiable on returning to a cell.
func _etch(tile: Vector2i, threat: bool) -> void:
	var n: int = tile.x + 7 * tile.y
	var accent := Color(PALE, .19)
	var shade := Color(DEEP, .284)
	for side: int in [-1, 1]:
		var lead := Vector2(side * 43, -17)
		var tail := Vector2(side * 27, -21)
		draw_line(lead, tail, shade, 2., true)
		draw_line(lead + Vector2.DOWN * 2, tail + Vector2.DOWN * 2, accent, 1., true)
		for j: int in 3:
			var p := Vector2(side * (42 - j * 5), 11)
			var q := p + Vector2(-3, 4)
			draw_line(p, q, shade, 2., true)
	if threat:
		draw_line(Vector2(-34, -9), Vector2(-23, -9), Color(GOLD, .73), 2., true)
		draw_line(Vector2(23, -9), Vector2(34, -9), Color(GOLD, .73), 2., true)
	for j: int in 7:
		var chip := Vector2(sin(j * 2.7 + n) * 47., cos(j * 5.9 + n) * 12.)
		var t: float = 2. + sin(n * 3.1 + j) * 1.1
		draw_line(chip, chip + Vector2(t, -t * .678), accent if j % 2 else shade, 1., true)
