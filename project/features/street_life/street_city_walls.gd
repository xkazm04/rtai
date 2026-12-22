class_name StreetCityWalls
extends RefCounted
## Where a city building's south wall shows windows, doors and gates (n43 street): the same bay
## picks and storeys FacadeStrips and FacadeStoreys draw, over the sheets street_life.json marks.

const PX: float = SimConst.PX_PER_M
const TABLE: String = "res://data/tables/city_facades.json"
const ART: String = "p70"


class Style:
	extends RefCounted
	var sheet: StreetLifeTable.Sheet = null
	var bays: int = 1
	var bay_px: float = 1.0
	var upper_h: float = 0.0
	var ground_h: float = 1.0
	var cell_w: float = 1.0


var _t: StreetLifeTable
var _lift: ChunkLift
var _styles: Array[Style] = []
var _strips: FacadeStrips = FacadeStrips.new()


func _init(table: StreetLifeTable, lift: ChunkLift) -> void:
	_t = table
	_lift = lift
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(TABLE)) != OK:
		return
	var d: Dictionary = parser.data
	var rows: Dictionary = d["styles"]
	var fallback: Dictionary = d["art_fallback"]
	var names: Array[String] = []
	for id: String in rows:
		names.append(id)
		var row: Dictionary = rows[id]
		_strips.add_style(row, ART, fallback)
		_styles.append(_style(row))
	_strips.link_alts(names)


func _style(row: Dictionary) -> Style:
	var out: Style = Style.new()
	var by_art: Dictionary = row.get("storeys", {})
	var wall: Dictionary = by_art.get(ART, {})
	if wall.is_empty():
		return out
	var bay_m: float = wall["bay_m"]
	out.bay_px = bay_m * PX
	out.bays = row["bays"]
	out.upper_h = wall["upper_h"]
	out.ground_h = wall["ground_h"]
	var art: String = wall["art"]
	out.sheet = _t.sheets.get(StringName(art.get_file().get_basename().trim_prefix("facade_")))
	if out.sheet != null:
		out.cell_w = (load(art) as Texture2D).get_width() / float(out.sheet.cells)
	return out


## Every opening the wall of building texture `t` shows, in world px. `body`: position = the
## ground centre, size = the footprint (px).
func openings(t: int, body: Rect2) -> Array[StreetLifeTable.Opening]:
	var out: Array[StreetLifeTable.Opening] = []
	var at: Vector2 = body.position
	var tall: float = -_lift.lift_of(t).y
	var s: Style = _styles[_strips.style_at(_lift.style_of[t], at)]
	if s.sheet == null or tall < 1.0:
		return out
	var n: int = maxi(1, roundi(body.size.x / s.bay_px))
	var w: float = body.size.x / n
	var k: float = w / s.cell_w
	var floors: int = FacadeStoreys.upper_count(tall, s.ground_h * k, s.upper_h * k)
	var scale: Vector2 = Vector2(k, tall / (s.ground_h + s.upper_h * floors))
	var high: int = absi(roundi(at.x * 0.73 + at.y * 0.19))
	for i: int in n:
		var x: float = at.x - body.size.x * 0.5 + w * i
		var y: float = at.y + body.size.y * 0.5 - s.ground_h * scale.y
		var pick: int = FacadeStrips.bay_pick(at, i, n, s.bays)
		_cell(out, s, Vector2i(pick, 0), Vector2(x, y - s.upper_h * scale.y), scale)
		for f: int in floors:
			y -= s.upper_h * scale.y
			var bay: int = ((high + i) % s.bays + f) % s.sheet.cells
			_cell(out, s, Vector2i(bay, 1), Vector2(x, y), scale)
	return out


## Cell `pick.x`'s ground row (pick.y 0) or upper row (1), its sheet's top left at `origin`.
static func _cell(
	out: Array[StreetLifeTable.Opening], s: Style, pick: Vector2i, origin: Vector2, scale: Vector2
) -> void:
	var from: Vector2 = Vector2(s.cell_w * pick.x, 0.0)
	for o: StreetLifeTable.Opening in s.sheet.openings:
		var c: Vector2 = o.rect.get_center()
		if (c.y < s.upper_h) != (pick.y == 1) or floori(c.x / s.cell_w) != pick.x:
			continue
		var made: StreetLifeTable.Opening = StreetLifeTable.Opening.new()
		made.kind = o.kind
		made.rect = Rect2(origin + (o.rect.position - from) * scale, o.rect.size * scale)
		out.append(made)
