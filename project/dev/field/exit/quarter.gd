extends "res://dev/field/exit/boot_lid.gd"
## Separate vented rear panels wrap the wheel shoulders. The opening
## radii, countersunk edges and black cavity sit above the underlying deck.
const GUARD := Color("bdab98")
const COLLAR := Color("92746a")
const SLOT := Color("171722")


func quarter(side: int) -> void:
	for length: int in 6:
		for width: int in 2:
			_opening_cell(side, width, length)
	_frame_edge(side)
	_lamp_cage(side)
	_tow_mount(side)


func _guard(side: int, u: float, v: float) -> Vector3:
	var z: float = 1.177 + 1.174 * v
	var x: float = lerpf(1.075, waist(z) + .032, u)
	var height: float = deck_y(x, z) + .052 + .029 * sin(u * PI)
	return Vector3(x * side, height, z)


func _opening_cell(side: int, width: int, length: int) -> void:
	var rows: Array[PackedVector3Array] = []
	for index: int in 5:
		var ring := PackedVector3Array()
		for j: int in 12:
			var a: float = TAU * j / 12.
			var xy := Vector2(cos(a), sin(a))
			var square: Vector2 = xy * .5 / maxf(absf(xy.x), absf(xy.y))
			var section := xy * (.193 + .036 * index)
			if index == 4:
				section = square
			var u: float = (width + .5 + section.x) * .5
			var v: float = (length + .5 + section.y) / 6.
			var p := _guard(side, u, v)
			if index == 0:
				p.y -= .036
			if index == 2:
				p.y += .008
			if index == 0:
				p = p.lerp(_guard(side, (width + .5) * .5, (length + .5) / 6.), .97)
				p.y -= .04
			@warning_ignore("return_value_discarded")
			ring.append(p)
		rows.append(ring)
	coat(Finish.RUBBER)
	skin([rows[0], rows[1]], SLOT, true, side < 0)
	coat(Finish.CHROME)
	skin([rows[1], rows[2], rows[3]], COLLAR, true, side < 0)
	_surface.set_uv2(Vector2(12., 0.))
	skin([rows[3], rows[4]], GUARD, true, side < 0)


func _frame_edge(side: int) -> void:
	for hand: int in [0, 1]:
		var inner := PackedVector3Array()
		var outer := PackedVector3Array()
		for j: int in 25:
			var p := _guard(side, hand, j / 24.)
			@warning_ignore("return_value_discarded")
			inner.append(p)
			@warning_ignore("return_value_discarded")
			outer.append(p - Vector3.UP * .096)
			if not j % 4:
				coat(Finish.CHROME)
				drum(p, .019, .036, TRIM)
		coat(Finish.RUBBER)
		skin([inner, outer], SLOT)
		coat(Finish.CHROME)
		pipe(inner, .017, TRIM)
		var rear := PackedVector3Array()
		for j: int in 9:
			@warning_ignore("return_value_discarded")
			rear.append(_guard(side, j / 8., hand))
		pipe(rear, .022, IRON)


func _lamp_cage(side: int) -> void:
	var center := Vector3(.874 * side, .836, 2.447)
	coat(Finish.ENAMEL)
	for j: int in range(-2, 3):
		var p := center + Vector3(.189 * j, 0, 0.)
		var arc := PackedVector3Array()
		for k: int in 9:
			var a: float = (k - 4) * .337
			var pos := p + Vector3(0, sin(a) * .222, .108 + .081 * cos(a))
			@warning_ignore("return_value_discarded")
			arc.append(pos)
		pipe(arc, .012, BLACK, 6)
	coat(Finish.CHROME)
	for outer: int in [-1, 1]:
		for top: int in [-1, 1]:
			var screw := center + Vector3(.442 * outer, top * .148, .118)
			drum(screw, .017, .041, STEEL, FACE)
		var bar := center + Vector3(.441 * outer, .0, .135)
		box(bar, Vector3(.027, .351, .019), TRIM, .006)


func _tow_mount(side: int) -> void:
	coat(Finish.CHROME)
	var p := Vector3(.568 * side, .483, 2.554)
	box(p, Vector3(.156, .158, .092), IRON, .026)
	for a: int in [-1, 1]:
		drum(p + Vector3(.048 * a, .0, .046), .022, .056, TRIM, FACE)
	var ring := PackedVector3Array()
	for i: int in 15:
		var a: float = TAU * i / 14.
		@warning_ignore("return_value_discarded")
		ring.append(p + Vector3(0, .073 * sin(a), .059 + .074 * cos(a)))
	pipe(ring, .017, STEEL)
