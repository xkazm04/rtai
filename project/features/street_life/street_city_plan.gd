class_name StreetCityPlan
extends RefCounted
## The places along the city's south faces (n43 street): each building ChunkLift stands up over an
## open pavement is cut into fronts about SPAN_M wide, with the openings its wall strip really
## draws there (StreetCityWalls). Feet keep to the two metres at the wall,
## clear of props, corners and the crossings, which start at the kerb four metres further out.

const PX: float = SimConst.PX_PER_M
const SPAN_M: float = 9.0
const EDGE_M: float = 1.0
const WALL_M: float = 0.45
const DEEP_M: float = 1.7
## Of the fronts, how many hold a scene.
const SHARE: float = 0.62
const PROP_HALF_PX: float = 26.0

var _t: StreetLifeTable
var _lift: ChunkLift
var _res: CityResidency
var _walls: StreetCityWalls


func _init(table: StreetLifeTable, lift: ChunkLift, res: CityResidency) -> void:
	_t = table
	_lift = lift
	_res = res
	_walls = StreetCityWalls.new(table, lift)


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
	var bays: Array[StreetLifeTable.Opening] = _walls.openings(t, body)
	var n: int = maxi(1, roundi(body.size.x / (SPAN_M * PX)))
	var w: float = body.size.x / n
	for i: int in n:
		var x: float = left + w * i
		var feet: Rect2 = Rect2(x, base + WALL_M * PX, w, (DEEP_M - WALL_M) * PX)
		feet = feet.grow_individual(-EDGE_M * PX, 0.0, -EDGE_M * PX, 0.0)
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
	var spots: Array = [0.1, 0.5, 0.9]
	return spots.any(
		func(fx: float) -> bool:
			var at: Vector2 = Vector2(r.position.x + r.size.x * fx, base + 0.6 * PX)
			return cell(at / PX) == SimConst.C_PROP
	)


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
	var front: StreetLifeTable.Front = _t.fronts[&"city"]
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
