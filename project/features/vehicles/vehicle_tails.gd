class_name VehicleTails
extends RefCounted
## n45 (render only): a car's tail lamps on the car as it is drawn. Under a tilt a car is a card of
## one of its views (VehicleCards), and a view's tail is not where the ground says: the lamps lay on
## the road behind it. The lenses and the drawing's end are measured on the atlas
## (data/tables/vehicle_tails.json, tools/art/vehicle_tails.py) and go through the card's own
## transform. Where the back is turned away only the glow on the road is there. Flat views, and a
## car without a card, keep the place on the hull.

const TABLE: String = "res://data/tables/vehicle_tails.json"
const SCHEMA: String = "gtai.vehicle_tails/1"
## The tail lamps in the car frame (m, nose along +x) and their size: flat views.
const FLAT_AT: Vector2 = Vector2(-2.22, 0.62)
const FLAT_SIZE_M: Vector2 = Vector2(0.16, 0.42)
const FLAT_BACK_M: float = 0.26
const PX_PER_M: float = VehicleViews.CELL_PX / VehicleCards.CELL_M
const LIT: float = 1.15  ## a lit lens is drawn this much larger than its own print
const ARC: int = 10

## Per view art, car and column: the drawing's end left and right of the axis (one x, y), then the
## lenses' corners; px from the cell's centre. Plain arrays: nothing to leak at the exit.
static var _tails: Dictionary[String, Array] = {}
static var _side_px: float = 30.0


## The tail of car `art` in column `col` of view art `key` (empty: not measured).
static func tail_of(key: String, art: int, col: int) -> Array[PackedVector2Array]:
	if _tails.is_empty():
		_read()
	var none: Array[PackedVector2Array] = []
	var rows: Array = _tails.get(key, [])
	if art < 0 or art >= rows.size():
		return none
	var row: Array = rows[art]
	return row[col] if col < row.size() else none


## The tail lamps of car `art` on `on` (world px). `at`: the place it is drawn at (m), its heading;
## `ink`: the lens's colour and its glow's; `glow_m`: the glow's two radii (inner, outer).
static func draw(
	on: CanvasItem, art: int, at: PackedVector2Array, ink: PackedColorArray, glow_m: Vector2
) -> void:
	var head: Vector2 = at[1]
	var tex: Texture2D = VehicleCards.atlas()
	var key: String = ViewMode.shared().art
	var a: float = rad_to_deg(atan2(head.y, head.x))
	var fine: bool = VehicleViews.fine_rows(VehicleViews.cols_of(tex), key).has(art)
	var pick: Vector3 = VehicleViews.view_of(a, fine)
	var tail: Array[PackedVector2Array] = tail_of(key if tex != null else "", art, int(pick.x))
	if tail.is_empty():
		_flat(on, at, ink, glow_m)
		return
	on.draw_set_transform_matrix(card_px(at[0], a, pick))
	var nose: Vector2 = Vector2.from_angle(deg_to_rad(VehicleViews.nose_deg(int(pick.x))))
	for i: int in 2:
		var side: float = _side_px * (i * 2 - 1)
		var end: Vector2 = nose * -tail[0][0][i] + Vector2(-nose.y, nose.x) * side
		for r: float in [glow_m.y, glow_m.x]:
			on.draw_colored_polygon(_half_disc(end, -nose, r * PX_PER_M), ink[1])
	for lens: PackedVector2Array in tail.slice(1):
		on.draw_colored_polygon(lens, ink[0])
	on.draw_set_transform_matrix(Transform2D.IDENTITY)


## From px round the centre of the drawn cell `pick` (VehicleViews.view_of) to world px: the card
## of a car at `pos` whose nose points along `a_deg`.
static func card_px(pos: Vector2, a_deg: float, pick: Vector3) -> Transform2D:
	var card: Transform2D = VehicleCards.card_xf(pos, wrapf(a_deg - pick.z, -180.0, 180.0))
	var k: float = 1.0 / VehicleViews.CELL_PX
	return card.scaled_local(Vector2(-k if pick.y > 0.5 else k, k))


## The half of a disc round `at` that lies toward `back`: the road behind, not the car.
static func _half_disc(at: Vector2, back: Vector2, r: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for i: int in ARC + 1:
		@warning_ignore("return_value_discarded")
		out.append(at + back.rotated(PI * (float(i) / ARC - 0.5)) * r)
	return out


static func _flat(
	on: CanvasItem, at: PackedVector2Array, ink: PackedColorArray, glow_m: Vector2
) -> void:
	var head: Vector2 = at[1]
	var ppm: float = SimConst.PX_PER_M
	on.draw_set_transform_matrix(Transform2D(head, Vector2(-head.y, head.x), at[0] * ppm))
	for side: float in [-1.0, 1.0]:
		var c: Vector2 = Vector2(FLAT_AT.x, FLAT_AT.y * side) * ppm
		var half: Vector2 = FLAT_SIZE_M * ppm * 0.5
		var back: Vector2 = Vector2(FLAT_BACK_M, 0.0) * ppm
		on.draw_circle(c - back, glow_m.y * ppm, ink[1])
		on.draw_circle(c - back * 0.5, glow_m.x * ppm, ink[1])
		on.draw_rect(Rect2(c - half, half * 2.0), ink[0])
	on.draw_set_transform_matrix(Transform2D.IDENTITY)


static func _read() -> void:
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	_side_px = t.num(t.raw, "side_px")
	var arts: Dictionary = t.raw.get("arts", {})
	for key: String in arts:
		var rows: Array[Array] = []
		for line: Array in arts[key]:
			var row: Array[Array] = []
			for cell: Dictionary in line:
				row.append(_tail(cell))
			rows.append(row)
		_tails[key] = rows
	if not t.ok():
		Log.error("vehicles", str(t.errors()))


static func _tail(cell: Dictionary) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var ends: Array = cell["edge"]
	var edge: PackedFloat64Array = PackedFloat64Array(ends)
	out.append(PackedVector2Array([Vector2(edge[0], edge[1])]))
	for numbers: Array in cell["lamps"]:
		var l: PackedFloat64Array = PackedFloat64Array(numbers)
		var at: Vector2 = Vector2(l[0], l[1])
		var a: Vector2 = Vector2(l[2], l[3]) * LIT
		var b: Vector2 = a.orthogonal().normalized() * l[4] * LIT
		out.append(PackedVector2Array([at + a + b, at + a - b, at - a - b, at - a + b]))
	return out
