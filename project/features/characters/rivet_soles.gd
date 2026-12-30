class_name RivetSoles
extends RefCounted
## n43 halves: the supporting sole of Rivet's armed grids (data/tables/rivet_soles.json,
## tools/art/rivet_soles.py), so RivetPlant holds a boot still with a gun out as it does with the
## claw. P55 and P70: the bare grids'. Rows: facing rows 1, 2, 5, 6, two half-strides each; four
## cells a half stride on a run, two on a gun walk. `walks`: the other ten weapons' walks, planted
## behind `--guns-all-n45` (n45).

const TABLE: String = "res://data/tables/rivet_soles.json"
const SCHEMA: String = "gtai.rivet-soles/1"
## Signed sole midpoint from the centre of a cell, in texels toward the facing.
## Order is run 1, 2, 5, 6, then walk 1, 2, 5, 6. tools/film/foot_slide.py:sole_x on
## alpha >= 64, left-facing cells reversed, trailing on run 2 and 6, 0 for flight.
## Each Vector4 holds a single support.
const P55: Array[Vector4] = [
	Vector4(15.5, -6.0, -54.5, 0.0),
	Vector4(13.0, -12.0, -54.5, 0.0),
	Vector4(20.5, -11.0, -65.0, 0.0),
	Vector4(27.0, -8.5, -58.0, 0.0),
	Vector4(23.5, -6.0, -52.5, 0.0),
	Vector4(17.5, -7.5, -54.5, 0.0),
	Vector4(28.5, -1.5, -53.5, 0.0),
	Vector4(23.0, -4.5, -47.0, 0.0),
	Vector4(12.0, 4.5, -4.5, 9.5),
	Vector4(-33.0, 5.5, -4.0, -14.0),
	Vector4(18.0, 10.0, -4.5, -16.5),
	Vector4(17.5, 11.5, -5.0, -11.0),
	Vector4(23.5, 14.0, -0.5, -5.0),
	Vector4(26.0, 6.5, 2.0, -7.5),
	Vector4(25.5, 15.5, -1.5, -18.5),
	Vector4(29.5, 4.5, -0.5, -7.5),
]
const P70: Array[Vector4] = [
	Vector4(18.5, -9.5, -51.0, 0.0),
	Vector4(17.0, -17.5, -56.0, 0.0),
	Vector4(34.5, -10.0, -69.0, 0.0),
	Vector4(27.0, -17.5, -70.0, 0.0),
	Vector4(28.0, 0.0, -39.0, 0.0),
	Vector4(25.5, -2.5, -41.0, 0.0),
	Vector4(21.0, -26.5, -72.5, 0.0),
	Vector4(20.0, -24.0, -75.5, 0.0),
	Vector4(6.5, 14.0, -2.0, -17.0),
	Vector4(-36.5, -1.0, -2.0, -3.5),
	Vector4(19.5, -1.5, -2.5, -12.0),
	Vector4(21.5, 13.0, -6.5, -9.0),
	Vector4(-7.5, -7.0, -3.0, -17.0),
	Vector4(16.0, 12.5, -3.0, 13.5),
	Vector4(17.5, 15.5, -3.0, -17.0),
	Vector4(18.5, 15.5, -2.5, -12.5),
]
static var _grids: Dictionary[String, PackedVector4Array] = {}
static var _walks: Dictionary[String, PackedVector4Array] = {}  # n45 guns-all
static var _loaded: bool = false


## The eight rows of grid `path`; empty when it is not an armed grid that was measured.
static func of(path: String) -> PackedVector4Array:
	if not _loaded:
		_load()
	if RivetGlide.on() and _walks.has(path):
		return _walks[path]
	return _grids.get(path, PackedVector4Array())


static func _load() -> void:
	_loaded = true
	var t: DataTable = DataTable.open(TABLE, SCHEMA)
	_read(t, "grids", _grids)
	_read(t, "walks", _walks)


static func _read(t: DataTable, key: String, into: Dictionary[String, PackedVector4Array]) -> void:
	var arts: Dictionary = t.object(t.raw, key)
	for art: String in arts:
		var grids: Dictionary = t.object(arts, art)
		for grid: String in grids:
			var rows: PackedVector4Array = []
			for row: Array in t.array(grids, grid):
				var v: Vector4 = Vector4.ZERO
				for i: int in row.size():
					v[i] = float(str(row[i]))
				@warning_ignore("return_value_discarded")
				rows.append(v)
			into["%s%s/%s.png" % [RivetStrips.DIR, art, grid]] = rows
