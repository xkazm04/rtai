class_name RivetHips
extends RefCounted
## n43 halves: where Rivet's drawn cells part at the hips (data/tables/rivet_hips.json, cut by
## tools/art/rivet_hips.py along the ink between his painted parts). A walk or run cell gives its
## legs, an action cell everything above them. Both name the hazard collar's centre: the point the
## two halves share. Read once; an outline is triangulated the first time it is drawn.
## n45 whole-body (`--whole-body-n45`): the eight raised-claw cells whose point the tool had missed
## join at the collar (off: the row's `shipped` point, as before), and a cell without a measured
## point is never cut: the whole drawn figure shows. A row's `mend` outlines put back hips the
## cut had taken, where a stride would show a slit at the waist.

const TABLE: String = "res://data/tables/rivet_hips.json"
const SCHEMA: String = "gtai.rivet-hips/1"
const LEGS: String = "legs"
const UPPER: String = "upper"
const FLAG: String = "--whole-body-n45"
const Cut = preload("rivet_hip_cut.gd")  ## One half of one cell.

static var _sheets: Dictionary[String, Sheet] = {}
static var _starts: Dictionary[String, PackedFloat32Array] = {}
static var _loaded: bool = false


## The cut of `path`'s cell `frame` for `half`, null when the sheet or the cell has none.
static func cut(half: String, path: String, frame: int) -> Cut:
	warm()
	var body: String = half + ":" + RivetArmedBody.drawn(path)  # n45: a reload in his own helmet
	var sheet: Sheet = _sheets.get(body if _sheets.has(body) else half + ":" + path)
	var out: Cut = sheet.cut(frame) if sheet != null else null
	if out == null or (out.measured() and out.mended == null) or not LaunchArgs.on(FLAG):
		return out
	if not out.measured():
		return null
	return out.mended as Cut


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
			sheet.upper = half == UPPER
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
	var upper: bool = false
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
		var out: Cut = _outline(_base(row, frame), row, false)
		if row.has("mend"):
			out.mended = _outline(_base(row, frame), row, true)
		return out

	## The cell's point and metals, no outline yet.
	func _base(row: Dictionary, frame: int) -> Cut:
		var out: Cut = Cut.new()
		if row.has("at"):
			out.true_at = table.vec(row, "at")
		out.shipped = table.vec(row, "shipped") if row.has("shipped") else out.true_at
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
		return out

	## Drawn in this order: the dark under-parts (an arm that hid his thighs, mended hips under
	## legs), the cut itself, the mended waist of an upper half.
	func _outline(out: Cut, row: Dictionary, mend: bool) -> Cut:
		if mend and not upper:
			_add(out, row, "mend")
		if row.has("shade"):
			_add(out, row, "shade")
		out.dark = out.points.size()
		_add(out, row, "cut")
		if mend and upper:
			_add(out, row, "mend")
		return out

	func _add(out: Cut, row: Dictionary, key: String) -> void:
		for line: String in table.array(row, key):
			out.add(line.split_floats(" "))
