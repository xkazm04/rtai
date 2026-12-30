class_name FallMiddles
extends RefCounted
## Where the ink lies in each cell of the sheets a fallen person shows (fall_middles.json, written
## by tools/art/fall_middles.py): where a drawing has its body, whatever its anchor.

const TABLE: String = "res://data/tables/fall_middles.json"
const SCHEMA: String = "gtai.fall_middles/1"

static var _shipped: FallMiddles = null

## "<art>/<sheet>" -> one x, y per cell, row by row (px from the cell's middle).
var _cells: Dictionary[String, PackedVector2Array] = {}


static func shipped() -> FallMiddles:
	if _shipped == null:
		_shipped = from_table(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func from_table(t: DataTable) -> FallMiddles:
	var out: FallMiddles = FallMiddles.new()
	var arts: Dictionary = t.object(t.raw, "sheets")
	for art: String in arts:
		var sheets: Dictionary = t.object(arts, art)
		for sheet: String in sheets:
			var cells: PackedVector2Array = []
			for row: Array in t.array(sheets, sheet):
				for i: int in range(0, row.size(), 2):
					var x: float = row[i]
					var y: float = row[i + 1]
					cells.append_array([Vector2(x, y)])
			out._cells[art + "/" + sheet] = cells
	if not t.ok():
		Log.error("bodies", "; ".join(t.errors()))
	return out


## The middle of what `s` shows, in the world (px); INF for a sheet that is not in the table.
func of(s: Sprite2D) -> Vector2:
	if s == null or s.texture == null:
		return Vector2.INF
	var path: String = s.texture.resource_path
	var key: String = path.get_base_dir().get_file() + "/" + path.get_file().get_basename()
	var cells: PackedVector2Array = _cells.get(key, PackedVector2Array())
	if s.frame >= cells.size() or cells.size() != s.hframes * s.vframes:
		return Vector2.INF
	var ink: Vector2 = cells[s.frame]
	if s.flip_h:
		ink.x = -ink.x
	if not s.centered:
		ink += s.texture.get_size() / Vector2(s.hframes, s.vframes) * 0.5
	return s.global_transform * (s.offset + ink)
