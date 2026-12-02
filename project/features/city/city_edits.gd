class_name CityEdits
extends RefCounted
## Knocked street props (w07 VC-16, owner call 11 a, --props-break): a deterministic ledger of
## the prop commands (chunk key, command index) a car or a blast knocked flat while their chunk is
## resident. The sim's cells drop the knocked props' footprints (CityResidency re-stamps the chunk:
## stamp_chunk is already exact in the native core and the GDScript reference, so parity holds);
## ChunkView draws them fallen. A chunk that leaves residency forgets its knocks (it is re-read
## whole). Breakable = city_textures `breakable` (CityGen.breakable): smalls and the poles.

signal knocked(key: Vector2i, index: int, at: Vector2)

## near() record: key x, key y, command index, x, y, reach (m: the prop's half extent).
const STRIDE: int = 6
const FOOT_K: float = 0.85

var knocks: int = 0
var _gen: CityGen
var _knocked: Dictionary[Vector2i, Dictionary] = {}


func _init(gen: CityGen) -> void:
	_gen = gen


## Unknocked breakable props of `chunk` whose reach comes within `r` of `at` (STRIDE records,
## command order: the pick is stable).
func near(chunk: CityChunk, at: Vector2, r: float) -> PackedFloat64Array:
	var out: PackedFloat64Array = PackedFloat64Array()
	if chunk == null:
		return out
	var key: Vector2i = chunk.key()
	for i: int in chunk.tex.size():
		var t: int = chunk.tex[i]
		var o: int = i * CityChunk.XF_STRIDE
		if chunk.xf[o + 3] > 0.5 or t >= _gen.breakable.size() or not _gen.breakable[t]:
			continue
		var p: Vector2 = Vector2(chunk.xf[o], chunk.xf[o + 1])
		var reach: float = maxf(_gen.sizes[t].x, _gen.sizes[t].y) * 0.5 * FOOT_K
		if p.distance_to(at) <= r + reach and not is_knocked(key, i):
			out.append_array([key.x, key.y, i, p.x, p.y, reach])
	return out


## Knocks command `index` of `chunk` (and its shadow copy): true when it stood.
func knock(chunk: CityChunk, index: int) -> bool:
	var key: Vector2i = chunk.key()
	if is_knocked(key, index):
		return false
	if not _knocked.has(key):
		_knocked[key] = {}
	var o: int = index * CityChunk.XF_STRIDE
	var at: Vector2 = Vector2(chunk.xf[o], chunk.xf[o + 1])
	for i: int in chunk.tex.size():  # the prop and its offset shadow share tex and position
		var q: int = i * CityChunk.XF_STRIDE
		if chunk.tex[i] == chunk.tex[index] and Vector2(chunk.xf[q], chunk.xf[q + 1]) == at:
			_knocked[key][i] = true
	knocks += 1
	knocked.emit(key, index, at)
	return true


func is_knocked(key: Vector2i, index: int) -> bool:
	return _knocked.has(key) and _knocked[key].has(index)


func any_in(key: Vector2i) -> bool:
	return _knocked.has(key)


func forget(key: Vector2i) -> void:
	@warning_ignore("return_value_discarded")
	_knocked.erase(key)


## `chunk`'s cells with each knocked solid prop's footprint walkable again, except cells another
## standing solid command's full art covers (a neighbour's cells never open).
func cells(chunk: CityChunk) -> PackedByteArray:
	var key: Vector2i = chunk.key()
	if not _knocked.has(key):
		return chunk.cells
	var out: PackedByteArray = chunk.cells.duplicate()
	var n: int = SimConst.CHUNK_CELLS
	var origin: Vector2 = Vector2(key) * SimConst.CHUNK_M
	for i: int in _knocked[key]:
		var t: int = chunk.tex[i]
		if not _gen.solid[t] or chunk.xf[i * CityChunk.XF_STRIDE + 3] > 0.5:
			continue
		var foot: Rect2 = _box(chunk, i, FOOT_K)
		for y: int in range(floori(foot.position.y), ceili(foot.end.y)):
			for x: int in range(floori(foot.position.x), ceili(foot.end.x)):
				var lx: int = x - int(origin.x)
				var ly: int = y - int(origin.y)
				if lx < 0 or ly < 0 or lx >= n or ly >= n or out[ly * n + lx] != SimConst.C_PROP:
					continue
				if not _held(chunk, Vector2(x + 0.5, y + 0.5)):
					out[ly * n + lx] = SimConst.C_WALK
	return out


## Whether a standing solid command's full art covers point p.
func _held(chunk: CityChunk, p: Vector2) -> bool:
	for i: int in chunk.tex.size():
		var t: int = chunk.tex[i]
		if not _gen.solid[t] or chunk.xf[i * CityChunk.XF_STRIDE + 3] > 0.5:
			continue
		if not is_knocked(chunk.key(), i) and _box(chunk, i, 1.0).has_point(p):
			return true
	return false


## Command i's art box (k = 1) or footprint (k = FOOT_K), quarter turns swapping the sides.
func _box(chunk: CityChunk, i: int, k: float) -> Rect2:
	var o: int = i * CityChunk.XF_STRIDE
	var sz: Vector2 = _gen.sizes[chunk.tex[i]] * k
	if posmod(roundi(chunk.xf[o + 2] / (PI * 0.5)), 2) == 1:
		sz = Vector2(sz.y, sz.x)
	return Rect2(Vector2(chunk.xf[o], chunk.xf[o + 1]) - sz * 0.5, sz)
