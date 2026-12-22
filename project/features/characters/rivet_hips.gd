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

static var _sheets: Dictionary[String, Sheet] = {}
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


## Reads the table once (a carried weapon's warm-up, RivetStripWarm, or the first cut asked for).
static func warm() -> void:
	if _loaded:
		return
	_loaded = true
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	for half: String in [LEGS, UPPER]:
		var rows: Dictionary = t.object(t.raw, half)
		for name: String in rows:
			var sheet: Sheet = Sheet.new()
			var row: Dictionary = t.object(rows, name)
			sheet.table = t
			sheet.cells = t.object(row, "cells")
			sheet.cols = t.integer(row, "cols")
			sheet.tones = t.array(row, "tone") if row.has("tone") else []
			_sheets["%s:%s%s.png" % [half, RivetStrips.DIR, name]] = sheet


class Sheet:
	extends RefCounted
	var table: DataTable
	var cells: Dictionary
	var cols: int = 1
	var tones: Array = []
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
		var tone: Color = Color.WHITE
		if r < tones.size():
			var k: Array = tones[r]
			tone = Color(float(str(k[0])), float(str(k[1])), float(str(k[2])))
		if row.has("shade"):  # under the rest: the arm that hid his thighs, as dark metal
			for line: String in table.array(row, "shade"):
				out.add(line.split_floats(" "), tone.darkened(SHADE))
		for line: String in table.array(row, "cut"):
			out.add(line.split_floats(" "), tone)
		return out


## One half of one cell, in the cell's texels.
class Cut:
	extends RefCounted
	## The collar's centre.
	var at: Vector2
	## The cell the texels come from (a legs cell may borrow its twin's).
	var frame: int
	var points: PackedVector2Array = []
	var triangles: PackedInt32Array = []
	var colors: PackedColorArray = []

	func add(flat: PackedFloat64Array, tone: Color) -> void:
		var line: PackedVector2Array = []
		for i: int in range(0, flat.size() - 1, 2):
			@warning_ignore("return_value_discarded")
			line.append(Vector2(flat[i], flat[i + 1]) + Vector2(0.5, 0.5))
		var from: int = points.size()
		for i: int in Geometry2D.triangulate_polygon(line):
			@warning_ignore("return_value_discarded")
			triangles.append(from + i)
		points.append_array(line)
		for i: int in line.size():
			@warning_ignore("return_value_discarded")
			colors.append(tone)
