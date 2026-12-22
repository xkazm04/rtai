class_name StreetCityPlan
extends RefCounted
## The places along the city's south faces (n43 street): each building ChunkLift stands up over an
## open pavement is cut into fronts about SPAN_M wide, with the openings its wall strip really
## draws there (the same bay picks as FacadeStrips). Feet keep to the two metres at the wall,
## clear of props, corners and the crossings, which start at the kerb four metres further out.

const PX: float = SimConst.PX_PER_M
const TABLE: String = "res://data/tables/city_facades.json"
const SPAN_M: float = 9.0
const EDGE_M: float = 1.0
const WALL_M: float = 0.45
const DEEP_M: float = 1.7
const FRONT: StringName = &"city"
## Of the fronts, how many hold a scene.
const SHARE: float = 0.62
const PROP_HALF_PX: float = 26.0


class Style:
	extends RefCounted
	var sheet: StreetLifeTable.Sheet = null
	var bays: int = 1
	var bay_px: float = 1.0
	var upper_h: float = 0.0
	var ground_h: float = 1.0


var _t: StreetLifeTable
var _lift: ChunkLift
var _res: CityResidency
var _styles: Array[Style] = []
var _strips: FacadeStrips = FacadeStrips.new()


func _init(table: StreetLifeTable, lift: ChunkLift, res: CityResidency) -> void:
	_t = table
	_lift = lift
	_res = res
	var parser: JSON = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(TABLE)) != OK:
		return
	var d: Dictionary = parser.data
	var rows: Dictionary = d["styles"]
	var names: Array[String] = []
	for id: String in rows:
		names.append(id)
		var row: Dictionary = rows[id]
		_strips.add_style(row, "p70", d["art_fallback"] as Dictionary)
		_styles.append(_style(row))
	_strips.link_alts(names)


func _style(row: Dictionary) -> Style:
	var out: Style = Style.new()
	var by_art: Dictionary = row.get("storeys", {})
	var wall: Dictionary = by_art.get("p70", {})
	if wall.is_empty():
		return out
	var bay_m: float = wall["bay_m"]
	out.bay_px = bay_m * PX
	out.bays = row["bays"]
	out.upper_h = wall["upper_h"]
	out.ground_h = wall["ground_h"]
	var art: String = wall["art"]
	out.sheet = _t.sheets.get(StringName(art.get_file().get_basename().trim_prefix("facade_")))
	return out


## The fronts of one resident chunk.
func places(chunk: CityChunk) -> Array[StreetPlace]:
	var out: Array[StreetPlace] = []
	if chunk == null or _lift == null or ViewMode.shared().art != "p70":
		return out
	for k: int in chunk.command_count():
		var o: int = k * CityChunk.XF_STRIDE
		var t: int = chunk.tex[k]
		if not _lift.is_building_tex(t) or chunk.xf[o + 3] > 0.5:
			continue
		var at: Vector2 = Vector2(chunk.xf[o], chunk.xf[o + 1]) * PX
		_building(out, t, Rect2(at, _lift.extent(t, chunk.xf[o + 2])))
	return out


## `body`: position = the ground centre, size = the footprint (px).
func _building(out: Array[StreetPlace], t: int, body: Rect2) -> void:
	var at: Vector2 = body.position
	var base: float = at.y + body.size.y * 0.5
	var left: float = at.x - body.size.x * 0.5
	var bays: Array[StreetLifeTable.Opening] = _openings(t, body)
	var n: int = maxi(1, roundi(body.size.x / (SPAN_M * PX)))
	var w: float = body.size.x / n
	for i: int in n:
		var x: float = left + w * i
		var feet: Rect2 = Rect2(
			x + EDGE_M * PX, base + WALL_M * PX, w - 2.0 * EDGE_M * PX, (DEEP_M - WALL_M) * PX
		)
		if feet.size.x < 2.0 * PX or not _open_ground(feet):
			continue
		var key: int = roundi(x) * 31 + roundi(base)
		var place: StreetPlace = StreetPlace.new(_t, key, feet.get_center(), feet)
		for o: StreetLifeTable.Opening in bays:
			var c: float = o.rect.get_center().x
			if c >= x and c < x + w and not _blocked(o.rect, base):
				place.open_wall(o.kind, o.rect)
		_props(place, feet)
		_people(place)
		out.append(place)


## Every opening the building's wall shows, in world px (FacadeStrips.draw, FacadeStoreys).
func _openings(t: int, body: Rect2) -> Array[StreetLifeTable.Opening]:
	var out: Array[StreetLifeTable.Opening] = []
	var at: Vector2 = body.position
	var tall: float = -_lift.lift_of(t).y
	var s: Style = _styles[_strips.style_at(_lift.style_of[t], at)]
	if s.sheet == null or tall < 1.0:
		return out
	var n: int = maxi(1, roundi(body.size.x / s.bay_px))
	var w: float = body.size.x / n
	var cell_w: float = (load(s.sheet.path) as Texture2D).get_width() / float(s.sheet.cells)
	var k: float = w / cell_w
	var floors: int = FacadeStoreys.upper_count(tall, s.ground_h * k, s.upper_h * k)
	var scale: Vector2 = Vector2(k, tall / (s.ground_h + s.upper_h * floors))
	var corner: Vector2 = Vector2(at.x - body.size.x * 0.5, at.y + body.size.y * 0.5)
	for i: int in n:
		var x: float = corner.x + w * i
		var y: float = corner.y - s.ground_h * scale.y
		var pick: int = FacadeStrips.bay_pick(at, i, n, s.bays)
		_cell(out, s, Vector2i(pick, 0), Vector2(x, y - s.upper_h * scale.y), scale)
		var high: int = (absi(roundi(at.x * 0.73 + at.y * 0.19)) + i) % s.bays
		for f: int in floors:
			y -= s.upper_h * scale.y
			_cell(out, s, Vector2i((high + f) % s.sheet.cells, 1), Vector2(x, y), scale)
	return out


## Cell `pick.x`'s ground row (pick.y 0) or upper row (1), its sheet's top left at `origin`.
static func _cell(
	out: Array[StreetLifeTable.Opening], s: Style, pick: Vector2i, origin: Vector2, scale: Vector2
) -> void:
	var cell_w: float = (load(s.sheet.path) as Texture2D).get_width() / float(s.sheet.cells)
	var from: Vector2 = Vector2(cell_w * pick.x, 0.0)
	for o: StreetLifeTable.Opening in s.sheet.openings:
		var c: Vector2 = o.rect.get_center()
		var high: bool = c.y < s.upper_h
		if high != (pick.y == 1) or floori(c.x / cell_w) != pick.x:
			continue
		var made: StreetLifeTable.Opening = StreetLifeTable.Opening.new()
		made.kind = o.kind
		made.rect = Rect2(origin + (o.rect.position - from) * scale, o.rect.size * scale)
		out.append(made)


## Pavement along the whole strip and a metre beyond it: no yard, no road.
func _open_ground(feet: Rect2) -> bool:
	for fx: float in [0.02, 0.35, 0.65, 0.98]:
		var x: float = feet.position.x + feet.size.x * fx
		var code: int = cell(Vector2(x, feet.end.y + PX) / PX)
		if code != SimConst.C_WALK and code != SimConst.C_PROP:
			return false
	return true


## A prop stands right before an opening: what is behind it stays as it is.
func _blocked(r: Rect2, base: float) -> bool:
	for fx: float in [0.1, 0.5, 0.9]:
		var at: Vector2 = Vector2(r.position.x + r.size.x * fx, base + 0.6 * PX)
		if cell(at / PX) == SimConst.C_PROP:
			return true
	return false


func _props(place: StreetPlace, feet: Rect2) -> void:
	var from: Vector2i = Vector2i((feet.position / PX).floor())
	var to: Vector2i = Vector2i((feet.end / PX).ceil())
	for ix: int in range(from.x, to.x):
		for iy: int in range(from.y, to.y + 1):
			if cell(Vector2(ix + 0.5, iy + 0.5)) == SimConst.C_PROP:
				place.block((ix + 0.5) * PX, PROP_HALF_PX)
				break


func _people(place: StreetPlace) -> void:
	if StreetEnv.unit(place.key, 31) > SHARE:
		return
	var front: StreetLifeTable.Front = _t.fronts[FRONT]
	var first: int = int(StreetEnv.unit(place.key, 30) * front.scenes.size())
	for n: int in front.scenes.size():
		var id: StringName = front.scenes[(first + n) % front.scenes.size()]
		if place.stage(_t.scenes[id], n):
			return


## The 1 m cell code at `m` (metres); C_VOID where nothing is loaded.
func cell(m: Vector2) -> int:
	var key: Vector2i = Vector2i((m / SimConst.CHUNK_M).floor())
	var chunk: CityChunk = _res.chunk_at(key)
	if chunk == null:
		return SimConst.C_VOID
	var at: Vector2i = Vector2i((m - Vector2(key) * SimConst.CHUNK_M).floor())
	return chunk.cells[at.y * SimConst.CHUNK_CELLS + at.x]
