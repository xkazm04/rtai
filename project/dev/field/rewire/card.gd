class_name RewireCard09
extends RewirePrint09
## The face is printed once per value change. Moving and fanning the card only
## changes its node transform, preserving crisp text and the illustrated panel.
const PANELS = preload("res://dev/field/rewire/panels.png")
const RECT := Rect2(-94, -129, 188, 258)
var face: int = -1
var value: int
var play: bool
var selected: bool
var draft: bool


func show_face(id: int, metric: int, active: bool, focus: bool, reward: bool = false) -> void:
	var same: bool = face == id and metric == value and active == play and focus == selected
	if same and draft == reward:
		return
	face = id
	value = metric
	play = active
	selected = focus
	draft = reward
	queue_redraw()


func _draw() -> void:
	if face < 0:
		return
	var edge: Color = MINT if play else RED
	panel(Rect2(-89, -114, 188, 258), SHADOW, 17.)
	panel(Rect2(-95, -123, 190, 258), BLACK, 17.)
	if selected:
		halo(RECT, edge, 16., 4.7)
	panel(RECT, PALE, 16., edge if selected else BLACK, 4.)
	panel(RECT.grow(-8.), INK, 11.)
	_illustration()
	_footer(edge)
	if selected or draft:
		title(tr(RewireShoe09.NAME[face]), Vector2(23, -102), 24, PAPER, 115.)
	if selected:
		panel(RECT.grow(1.), Color.TRANSPARENT, 16., PAPER, 1.9)
	_cost()
	if not play:
		panel(RECT.grow(-3.), Color(.042, .049, .112, .279), 14.)


func _illustration() -> void:
	var top: float = -82. if selected or draft else -121.
	var area := Rect2(-86., top, 172., 81. - top)
	var polygon: PackedVector2Array = cut(area, 10.)
	var uv := PackedVector2Array()
	var cell := Vector2(face % 4, face >> 2)
	var ratio := Vector2(4, 3)
	var shade: PackedColorArray = PackedColorArray([Color.WHITE])
	var fit: Vector2 = area.size / maxf(area.size.x, area.size.y)
	for p: Vector2 in polygon:
		var local: Vector2 = (p - area.get_center()) / area.size
		var point: Vector2 = (cell + Vector2(.5, .5) + local * fit * .977) / ratio
		@warning_ignore("return_value_discarded")
		uv.append(point)
	draw_polygon(polygon, shade, uv, PANELS)
	if selected or draft:
		draw_line(Vector2(-87., top), Vector2(87., top), PALE, 5., true)


func _cost() -> void:
	var cap := Rect2(-99, -132, 59, 57)
	panel(cap.grow(3.), PALE, 15., BLACK, 2.)
	panel(cap, RED if not play else HEAT, 13., BLACK, 3.)
	var sheen := PackedVector2Array(
		[
			Vector2(-96, -118),
			Vector2(-85, -129),
			Vector2(-55, -129),
			Vector2(-44, -118),
			Vector2(-44, -109),
			Vector2(-96, -101)
		]
	)
	draw_colored_polygon(sheen, Color(1., .75, .14, .255))
	number(RewireShoe09.COST[face], Vector2(-69., -104), 39, PAPER, 5)


func _footer(edge: Color) -> void:
	panel(Rect2(-91, 58, 182, 68), PALE, 16.)
	panel(Rect2(-86, 64, 172, 57), INK, 13.)
	var col: Color = edge if selected else PALE
	var point := Vector2(-22, 92)
	match face:
		CARD.ROLL:
			draw_arc(point, 13., 0, TAU, 24, col, 3., true)
			disc(point, 4., col)
			for i: int in 4:
				var dir := Vector2.from_angle(PI * i * .5)
				draw_line(point + dir * 9, point + dir * 19, col, 3., true)
			number(value, Vector2(22, 91), 32)
		CARD.PUNCH, CARD.BREAKER:
			_blade(point, 16., col)
			number(value, Vector2(22, 91), 32)
		CARD.GUARD, CARD.PRISM, CARD.MAGNET:
			shield(point, 17., col)
			number(value, Vector2(22, 91), 32)
		CARD.REWIRE:
			_circuit(col)
		CARD.REPAIR:
			plus(point, 14., col)
			number(value, Vector2(22, 91), 32)
		CARD.DASH:
			chevrons(Vector2(0, 93), 23., col)
		CARD.CELL:
			bolt(point, 19., col)
			number(value, Vector2(22, 91), 32)
		CARD.TURBO:
			label(tr(&"REWIRE__DOUBLE"), Vector2(0, 91), 26, col)
		CARD.KEY:
			_key(col)


func _blade(p: Vector2, s: float, col: Color) -> void:
	stamp(
		p,
		s,
		PackedVector2Array(
			[
				Vector2(-.49, .14),
				Vector2(.47, -.805),
				Vector2(1., -1.),
				Vector2(.823, -.47),
				Vector2(-.138, .506)
			]
		),
		col
	)
	draw_line(p + s * Vector2(-.81, .004), p + s * Vector2(.021, .791), col, 4., true)
	draw_line(p + s * Vector2(-.92, .93), p + s * Vector2(-.459, .428), col, 5., true)


func _circuit(col: Color) -> void:
	var p := Vector2(0, 93)
	bolt(p, 22., col)
	for s: float in [-1., 1.]:
		var point: Vector2 = p + Vector2(37 * s, 0)
		disc(point, 10., col)
		disc(point, 5., INK)
		draw_line(point - Vector2(9 * s, 0), point - Vector2(23 * s, 0), col, 5., true)


func _key(col: Color) -> void:
	disc(Vector2(-19, 93), 15., col)
	disc(Vector2(-19, 93), 8., INK)
	draw_line(Vector2(-6, 93), Vector2(31, 93), col, 7., true)
	for i: int in 2:
		var point := Vector2(12 + i * 13, 94)
		draw_line(point, point + Vector2.DOWN * 10., col, 7., true)
