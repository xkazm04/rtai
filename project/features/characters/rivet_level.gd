class_name RivetLevel
extends RefCounted
## n44 stand: one metal for Rivet, bare and armed, and one size for the bare one
## (data/tables/rivet_level.json, by tools/art/rivet_level.py and rivet_armed.py). His sheets were
## painted in different bronzes, the walk and run even in one per facing, so he changed colour as he
## turned, stopped, struck or drew a gun.

const TABLE: String = "res://data/tables/rivet_level.json"
const SCHEMA: String = "gtai.rivet-level/1"

static var _sheets: Dictionary[String, Sheet] = {}


## The factor that brings `frame` of sheet `path` to his metal; `plain` for a sheet not measured or
## with the lane off.
static func gain(path: String, frame: int, plain: Color = Color.WHITE) -> Color:
	var sheet: Sheet = _sheet(path)
	if sheet == null:
		return plain
	@warning_ignore("integer_division")
	return sheet.gain[mini(frame / sheet.by, sheet.gain.size() - 1)]


## How much larger than his run a cell of `path` is drawn (a strip's own RivetFit is in it); `plain`
## when nothing says so.
static func size(path: String, frame: int, plain: float = 1.0) -> float:
	var sheet: Sheet = _sheet(path)
	if sheet == null or sheet.size.is_empty():
		return plain
	@warning_ignore("integer_division")
	return sheet.size[mini(frame / sheet.by, sheet.size.size() - 1)]


## True for a sheet drawn in his one metal.
static func knows(path: String) -> bool:
	return _sheet(path) != null


## Radians the upper body of a cell turns about the collar on running legs (RivetHalves.join).
static func turn(path: String, frame: int) -> float:
	var sheet: Sheet = _sheet(path)
	return deg_to_rad(sheet.turn[frame]) if sheet != null and frame < sheet.turn.size() else 0.0


static func _sheet(path: String) -> Sheet:
	if not RivetStand.on():
		return null
	_load()
	return _sheets.get(RivetArmedBody.drawn(path))


static func _load() -> void:
	if not _sheets.is_empty():
		return
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	var rows: Dictionary = t.object(t.raw, "sheets")
	for name: String in rows:
		var row: Dictionary = t.object(rows, name)
		var sheet: Sheet = Sheet.new()
		sheet.by = t.integer(row, "by")
		for rgb: Array in t.array(row, "gain"):
			@warning_ignore("return_value_discarded")
			sheet.gain.append(_color(rgb))
		sheet.size = _numbers(t.array(row, "size") if row.has("size") else [])
		sheet.turn = _numbers(t.array(row, "turn") if row.has("turn") else [])
		_sheets["%s%s.png" % [RivetStrips.DIR, name]] = sheet


static func _numbers(from: Array) -> PackedFloat32Array:
	var out: PackedFloat32Array = []
	for k: Variant in from:
		@warning_ignore("return_value_discarded")
		out.append(float(str(k)))
	return out


static func _color(rgb: Array) -> Color:
	return Color(float(str(rgb[0])), float(str(rgb[1])), float(str(rgb[2])))


class Sheet:
	extends RefCounted
	var by: int = 1
	var gain: PackedColorArray = []
	var size: PackedFloat32Array = []
	var turn: PackedFloat32Array = []
