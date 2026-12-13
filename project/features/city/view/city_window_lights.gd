class_name CityWindowLights
extends RefCounted
## n39 gfx (--look-n39 on a lit grade, i.e. --sky-n39=dusk|rain): lit windows in the baked
## city. Its lamp posts and cars lit already; a street with neither was only a dimmer street.
## Every building wall is cut into windows about SEG_M wide; one facing open ground is lit one
## in LIT_OF (a hash of its place, so a street has dark fronts too) and spills a `window_spill`
## pool (lights.json) from just outside the wall over the pavement. The MAX nearest within
## RADIUS_M are held, re-picked when the focus moved REPICK_M (as CityPropLights does its lamps,
## which hold and update this). Printed into the ground (GroundLight) and lifting the grade: the
## day pavement shows under a lit window. Day, or the look off: not made, nothing held.

const KIND: StringName = &"window_spill"
const MAX: int = 6
const RADIUS_M: float = 26.0
const REPICK_M: float = 2.0
## A pool's centre this far outside its wall, and how far out a wall must be clear to count.
const OUT_M: float = 0.6
const CLEAR_M: float = 1.6
const LIT_OF: int = 2
## A wall is cut into windows about this wide (m).
const SEG_M: float = 6.0

var lights: LightLayer
var grades: PackedStringArray = PackedStringArray()
var held: int = 0
## building texture id -> its size in metres
var _size: Dictionary[int, Vector2] = {}
var _spots: Dictionary[Vector2i, PackedVector2Array] = {}
var _h: PackedInt32Array = PackedInt32Array()
var _picked_at: Vector2 = Vector2.INF


## The city view's window lights, or null when the look is off.
static func make(layer: LightLayer, textures_table: Dictionary) -> CityWindowLights:
	if not LookN39.on() or layer == null or not layer.kinds.has(KIND):
		return null
	var w: CityWindowLights = CityWindowLights.new()
	w.lights = layer
	var table: Dictionary = CityGen.read_json(CityPropLights.TABLE).get("prop_lights", {})
	var g: Array = table.get("grades", [])
	w.grades = PackedStringArray(g)
	var rows: Array = textures_table.get("textures", [])
	for t: Dictionary in rows:
		if t.get("class", "") != "building":
			continue
		var id: float = t["id"]
		var size: Array = t["size_m"]
		var sx: float = size[0]
		var sy: float = size[1]
		w._size[int(id)] = Vector2(sx, sy)
	@warning_ignore("return_value_discarded")
	w._h.resize(MAX)
	w._h.fill(-1)
	return w


## Holds the windows around `focus_m` from the resident chunks of `res` at sim tick `tick`.
func update(res: CityResidency, focus_m: Vector2, tick: int) -> void:
	var on: bool = grades.has(String(lights.grade))
	if not on and held == 0:
		return
	if on and focus_m.distance_to(_picked_at) < REPICK_M:
		return
	_picked_at = focus_m if on else Vector2.INF
	var near: PackedVector2Array = _nearest(res, focus_m) if on else PackedVector2Array()
	held = 0
	for c: int in MAX:
		_hold(c, near[c] if c < near.size() else Vector2.INF, tick)


func _nearest(res: CityResidency, focus_m: Vector2) -> PackedVector2Array:
	var cand: Array[Vector3] = []
	for key: Vector2i in _spots.keys():
		if not res.is_resident(key):
			@warning_ignore("return_value_discarded")
			_spots.erase(key)
	for key: Vector2i in res.resident_keys():
		if CityResidency.rect_dist(key, focus_m) > RADIUS_M:
			continue
		if not _spots.has(key):
			_spots[key] = spots_of(footprints(res.chunk_at(key), _size))
		for p: Vector2 in _spots[key]:
			var d: float = p.distance_to(focus_m)
			if d <= RADIUS_M:
				cand.append(Vector3(p.x, p.y, d))
	cand.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.z < b.z)
	var out: PackedVector2Array = PackedVector2Array()
	for c: Vector3 in cand.slice(0, MAX):
		@warning_ignore("return_value_discarded")
		out.append(Vector2(c.x, c.y))
	return out


func _hold(c: int, p: Vector2, tick: int) -> void:
	if p == Vector2.INF:
		if _h[c] >= 0:
			lights.remove(_h[c])
			_h[c] = -1
		return
	var pos_px: Vector2 = p * SimConst.PX_PER_M
	if _h[c] < 0:
		_h[c] = lights.add(KIND, pos_px, 0.0, tick)
	else:
		lights.move(_h[c], pos_px, 0.0)
	held += 1 if _h[c] >= 0 else 0


## The ground rectangle (m) of every building command of `chunk` (not its shadow commands).
static func footprints(chunk: CityChunk, sizes: Dictionary[int, Vector2]) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if chunk == null:
		return out
	for k: int in chunk.command_count():
		var o: int = k * CityChunk.XF_STRIDE
		if not sizes.has(chunk.tex[k]) or chunk.xf[o + 3] > 0.5:
			continue
		var size: Vector2 = sizes[chunk.tex[k]]
		if absf(sin(chunk.xf[o + 2])) > 0.5:
			size = Vector2(size.y, size.x)
		out.append(Rect2(Vector2(chunk.xf[o], chunk.xf[o + 1]) - size * 0.5, size))
	return out


## The lit window spots (m) of a chunk's building `rects`: each wall is cut into windows about
## SEG_M wide; a window with open ground before it (no other building within CLEAR_M) is lit one
## in LIT_OF by a hash of its place, so a long front has lit and dark windows.
static func spots_of(rects: Array[Rect2]) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for r: Rect2 in rects:
		var c: Vector2 = r.get_center()
		for n: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			var along: Vector2 = Vector2(absf(n.y), absf(n.x))  # the wall's direction
			var span: float = r.size.dot(along)
			var segs: int = maxi(1, roundi(span / SEG_M))
			for i: int in segs:
				var t: float = (i + 0.5) / segs - 0.5
				var wall: Vector2 = c + n * (r.size * 0.5) + along * span * t
				if not _covered(rects, wall + n * CLEAR_M) and lit(wall):
					@warning_ignore("return_value_discarded")
					out.append(wall + n * OUT_M)
	return out


static func _covered(rects: Array[Rect2], p: Vector2) -> bool:
	for r: Rect2 in rects:
		if r.has_point(p):
			return true
	return false


## True for the walls whose windows are lit: a fixed pick by place, about one in LIT_OF.
static func lit(wall: Vector2) -> bool:
	return posmod(roundi(wall.x) * 73856093 + roundi(wall.y) * 19349663, 7919) % LIT_OF == 0
