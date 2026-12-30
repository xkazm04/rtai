class_name StreetCityPlan
extends RefCounted
## The places along the city's south faces (n43 street): each building ChunkLift stands up over an
## open pavement is cut into fronts about SPAN_M wide, with the openings its wall strip really
## draws there (StreetCityWalls). Feet keep to the two metres at the wall, clear of props and the
## crossings, which start at the kerb four metres further out. The pavement north of a building
## gets people too, clear of its lifted roof: there the front faces away from the camera.

const PX: float = SimConst.PX_PER_M
const SPAN_M: float = 9.0
const EDGE_M: float = 0.5
const WALL_M: float = 0.45
const DEEP_M: float = 1.7
## Of the fronts, how many hold a scene.
const SHARE: float = 0.85
const KERB_M: Array[float] = [6.6, 7.6, 9.0, 11.0]
const NORTH_DEEP_M: float = 1.1
const NORTH_SHARE: float = 0.55
## How far somebody runs to a door that is not his own front's.
const REACH_M: float = 16.0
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
	return finish(begin(chunk))


## An empty draft of `chunk`; null where there is nothing to plan.
func begin(chunk: CityChunk) -> StreetCityDraft:
	if chunk == null or _lift == null or ViewMode.shared().art != "p70":
		return null
	return StreetCityDraft.new(chunk)


func finish(draft: StreetCityDraft) -> Array[StreetPlace]:
	while draft != null and not draft.done():
		work(draft)
	return draft.out if draft != null else ([] as Array[StreetPlace])


## The next building of the draft; once all stand, the people of the next few fronts.
func work(draft: StreetCityDraft) -> void:
	var k: int = draft.next_building(_lift)
	if k >= 0:
		var t: int = draft.chunk.tex[k]
		var from: int = k * CityChunk.XF_STRIDE
		var xf: PackedFloat32Array = draft.chunk.xf.slice(from, from + 3)
		_building(draft.out, t, Rect2(Vector2(xf[0], xf[1]) * PX, _lift.extent(t, xf[2])))
		return
	for _i: int in mini(StreetCityDraft.FILL, draft.out.size() - draft.filled):
		_fill(draft.out[draft.filled], draft.out)
		draft.filled += 1


## The people and the small things, once every door of the row is known.
func _fill(place: StreetPlace, row: Array[StreetPlace]) -> void:
	if place.south:
		_people(place, NORTH_SHARE)
		return
	for other: StreetPlace in row:
		if absf(other.strip.position.y - place.strip.position.y) < PX:
			place.exits.lend(other.exits, REACH_M * PX)
	if place.exits.any():
		_people(place, SHARE)
		StreetExtras.doorman(place, 0.25)
		StreetExtras.pass_by(place, 0.3)
	StreetExtras.breathe(place, 0.12)
	StreetExtras.roost(place, 0.25)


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
		if _kerb(x + w * 0.5, at.y - body.size.y * 0.5, -1.0):
			_north(out, x, w, at.y - body.size.y * 0.5 + _lift.lift_of(t).y)
		if feet.size.x < 2.0 * PX or not _open_ground(feet, feet.end.y + PX):
			continue
		if not _kerb(x + w * 0.5, base, 1.0):
			continue
		var key: int = roundi(x) * 31 + roundi(base)
		var place: StreetPlace = StreetPlace.new(_t, key, feet.get_center(), feet)
		for o: StreetLifeTable.Opening in bays:
			var c: float = o.rect.get_center().x
			if c >= x and c < x + w:
				place.open_wall(o.kind, o.rect)
		if i == 0:
			_corner(place, x - PX, base)
		if i == n - 1:
			_corner(place, x + w + PX, base)
		place.exits.kerb_y = _outer_lane(x + w * 0.5, base)
		_props(place, feet)
		out.append(place)


## Open ground beside the front at `x` (px): somebody can step round the corner.
func _corner(place: StreetPlace, x: float, base: float) -> void:
	for y: float in [-1.6, -0.5, 0.5]:
		if cell(Vector2(x / PX, base / PX + y)) != SimConst.C_WALK:
			return
	place.exits.corners.append(Vector2(x, base - 1.2 * PX))


## A metre in from the kerb below the wall at (x, base), in px.
func _outer_lane(x: float, base: float) -> float:
	var deep: float = 1.5
	while deep < 9.0 and cell(Vector2(x, base) / PX + Vector2(0.0, deep)) != SimConst.C_LANE:
		if cell(Vector2(x, base) / PX + Vector2(0.0, deep)) == SimConst.C_PARK:
			break
		deep += 0.5
	return base + maxf(deep - 1.5, 1.0) * PX


## The strip above a lifted roof whose top edge is at `edge`, x .. x + w (px).
func _north(out: Array[StreetPlace], x: float, w: float, edge: float) -> void:
	var feet: Rect2 = Rect2(x + 16.0, edge - (NORTH_DEEP_M + 0.2) * PX, w - 32.0, NORTH_DEEP_M * PX)
	if feet.size.x < 2.0 * PX or not _open_ground(feet, feet.position.y - 0.3 * PX):
		return
	if not _open_ground(feet, feet.end.y):
		return
	var place: StreetPlace = StreetPlace.new(
		_t, roundi(x) * 37 + roundi(edge), feet.get_center(), feet
	)
	place.south = true
	place.exits.face_away()
	_props(place, feet)
	out.append(place)


## A road runs past at `side` (1 south, -1 north) of the wall at (x, y): a street, not a yard,
## whose asphalt the cell map codes as walkway.
func _kerb(x: float, y: float, side: float) -> bool:
	for m: float in KERB_M:
		var code: int = cell(Vector2(x / PX, y / PX + side * m))
		if code == SimConst.C_LANE or code == SimConst.C_PARK:
			return true
	return false


## Pavement along the strip's width at `y`: no yard, no road.
func _open_ground(feet: Rect2, y: float) -> bool:
	for fx: float in [0.02, 0.35, 0.65, 0.98]:
		var x: float = feet.position.x + feet.size.x * fx
		var code: int = cell(Vector2(x, y) / PX)
		if code != SimConst.C_WALK and code != SimConst.C_PROP:
			return false
	return true


func _props(place: StreetPlace, feet: Rect2) -> void:
	var from: Vector2i = Vector2i((feet.position / PX).floor())
	var to: Vector2i = Vector2i((feet.end / PX).ceil())
	for ix: int in range(from.x, to.x):
		for iy: int in range(from.y, to.y + 1):
			if cell(Vector2(ix + 0.5, iy + 0.5)) == SimConst.C_PROP:
				place.block((ix + 0.5) * PX, PROP_HALF_PX)
				break


func _people(place: StreetPlace, share: float) -> void:
	if StreetEnv.unit(place.key, 31) > share:
		return
	var front: StreetLifeTable.Front = _t.fronts[&"city"]
	var first: int = int(StreetEnv.unit(place.key, 30) * front.scenes.size())
	for n: int in front.scenes.size():
		var s: StreetLifeTable.Scene = _t.scenes[front.scenes[(first + n) % front.scenes.size()]]
		if place.south and s.needs_wall():
			continue
		if place.stage(s, n):
			return


## The 1 m cell code at `m` (metres); C_VOID where nothing is loaded.
func cell(m: Vector2) -> int:
	var key: Vector2i = Vector2i((m / SimConst.CHUNK_M).floor())
	var chunk: CityChunk = _res.chunk_at(key)
	if chunk == null:
		return SimConst.C_VOID
	var at: Vector2i = Vector2i((m - Vector2(key) * SimConst.CHUNK_M).floor())
	return chunk.cells[at.y * SimConst.CHUNK_CELLS + at.x]
