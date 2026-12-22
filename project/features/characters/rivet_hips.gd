class_name RivetHips
extends RefCounted
## n43 halves: where Rivet's drawn cells part at the hips (data/tables/rivet_hips.json, cut by
## tools/art/rivet_hips.py along the ink between his painted parts). A walk or run cell gives its
## legs, an action cell everything above them. Both name the hazard collar's centre: the point the
## two halves share. Read once; an outline is triangulated the first time it is drawn.

const TABLE: String = "res://data/tables/rivet_hips.json"
const SCHEMA: String = "gtai.rivet-hips/1"
const LEGS: String = "legs"
const UPPER: String = "upper"
## How dark an arm across the thighs is drawn: a shape in the shadow, not an arm.
const SHADE: float = 0.7
## A sheet's metal is moved this far at most.
const TONE: float = 0.3

static var _sheets: Dictionary[String, Sheet] = {}
static var _starts: Dictionary[String, PackedFloat32Array] = {}
static var _loaded: bool = false


## The cut of `path`'s cell `frame` for `half`, null when the sheet or the cell has none.
static func cut(half: String, path: String, frame: int) -> Cut:
	warm()
	var sheet: Sheet = _sheets.get(half + ":" + path)
	return sheet.cut(frame) if sheet != null else null


## True when `path` has cuts for `half`.
static func has(half: String, path: String) -> bool:
	warm()
	return _sheets.has(half + ":" + path)


## How much larger than his run the action cell is painted; 1 for a sheet without a row.
static func size(path: String, frame: int) -> float:
	warm()
	var sheet: Sheet = _sheets.get(UPPER + ":" + path)
	return sheet.sizes[frame] if sheet != null and frame < sheet.sizes.size() else 1.0


## How much larger than his run the strip `path` is painted where an action can start from it,
## facing octant `o`; 0 for any other sheet.
static func starts(path: String, o: int) -> float:
	warm()
	var by_oct: PackedFloat32Array = _starts.get(path, PackedFloat32Array())
	return 0.0 if by_oct.is_empty() else by_oct[o if by_oct.size() > 1 else 0]


## Reads the table once (a carried weapon's warm-up, RivetStripWarm, or the first cut asked for).
static func warm() -> void:
	if _loaded:
		return
	_loaded = true
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	var from: Dictionary = t.object(t.raw, "starts")
	for name: String in from:
		_starts["%s%s.png" % [RivetStrips.DIR, name]] = _numbers(t.array(from, name))
	for half: String in [LEGS, UPPER]:
		var rows: Dictionary = t.object(t.raw, half)
		for name: String in rows:
			var sheet: Sheet = Sheet.new()
			var row: Dictionary = t.object(rows, name)
			sheet.table = t
			sheet.cells = t.object(row, "cells")
			sheet.cols = t.integer(row, "cols")
			sheet.bronze = t.array(row, "bronze")
			sheet.head = t.array(row, "head") if row.has("head") else []
			sheet.to = t.array(row, "to") if row.has("to") else []
			sheet.sizes = _numbers(t.array(row, "size") if row.has("size") else [])
			for at: String in sheet.cells:  # a borrowed cell's grid is loaded here, not mid-stride
				if t.object(sheet.cells, at).has("sheet"):
					@warning_ignore("return_value_discarded")
					sheet.cut(int(at))
			_sheets["%s:%s%s.png" % [half, RivetStrips.DIR, name]] = sheet


static func _numbers(from: Array) -> PackedFloat32Array:
	var out: PackedFloat32Array = []
	for k: Variant in from:
		@warning_ignore("return_value_discarded")
		out.append(float(str(k)))
	return out


static func _metal(rows: Array, at: int) -> Color:
	if at >= rows.size():
		return Color.BLACK
	var rgb: Array = rows[at]
	return Color(float(str(rgb[0])), float(str(rgb[1])), float(str(rgb[2])))


class Sheet:
	extends RefCounted
	var table: DataTable
	var cells: Dictionary
	var cols: int = 1
	var bronze: Array = []
	var head: Array = []
	var to: Array = []
	var sizes: PackedFloat32Array = []
	var _cuts: Dictionary[int, Cut] = {}

	func cut(frame: int) -> Cut:
		if not _cuts.has(frame):
			_cuts[frame] = _read(frame) if cells.has(str(frame)) else null
		return _cuts[frame]

	func _read(frame: int) -> Cut:
		var row: Dictionary = table.object(cells, str(frame))
		var out: Cut = Cut.new()
		out.at = table.vec(row, "at")
		out.frame = table.integer(row, "from") if row.has("from") else frame
		@warning_ignore("integer_division")
		var r: int = frame / cols
		out.bronze = RivetHips._metal(bronze, r)
		out.head = RivetHips._metal(head, r)
		out.to = RivetHips._metal(to, 0)
		out.to_head = RivetHips._metal(to, 1)
		if row.has("sheet"):
			out.bronze = RivetHips._metal([row["bronze"]], 0)
			out.sheet = load("%s%s.png" % [RivetStrips.DIR, table.text(row, "sheet")])
		if row.has("shade"):  # under the rest: the arm that hid his thighs, as dark metal
			for line: String in table.array(row, "shade"):
				out.add(line.split_floats(" "))
			out.dark = out.points.size()
		for line: String in table.array(row, "cut"):
			out.add(line.split_floats(" "))
		return out


## One half of one cell, in the cell's texels.
class Cut:
	extends RefCounted
	## The collar's centre.
	var at: Vector2
	## The cell the texels come from (a legs cell may borrow its twin's).
	var frame: int
	## The grid the texels come from when it is not the card's own (a sibling of the same layout).
	var sheet: Texture2D
	var points: PackedVector2Array = []
	var triangles: PackedInt32Array = []
	## The first `dark` points are an arm kept as shade.
	var dark: int = 0
	## The metal of this half in this row (0-255), and of a legs sheet's helmet.
	var bronze: Color
	var head: Color
	## The armed run's legs and helmet, for a reload or a blade (black: none).
	var to: Color
	var to_head: Color

	## The factor that brings this half's metal to `metal`.
	func tone(metal: Color) -> Color:
		return Color(
			_level(metal.r, bronze.r), _level(metal.g, bronze.g), _level(metal.b, bronze.b)
		)

	static func _level(want: float, have: float) -> float:
		return clampf(want / maxf(have, 1.0), 1.0 - TONE, 1.0 + TONE)

	func colors(tint: Color) -> PackedColorArray:
		var out: PackedColorArray = []
		for i: int in points.size():
			@warning_ignore("return_value_discarded")
			out.append(tint.darkened(SHADE) if i < dark else tint)
		return out

	func add(flat: PackedFloat64Array) -> void:
		var line: PackedVector2Array = []
		for i: int in range(0, flat.size() - 1, 2):
			@warning_ignore("return_value_discarded")
			line.append(Vector2(flat[i], flat[i + 1]) + Vector2(0.5, 0.5))
		var from: int = points.size()
		for i: int in Geometry2D.triangulate_polygon(line):
			@warning_ignore("return_value_discarded")
			triangles.append(from + i)
		points.append_array(line)
