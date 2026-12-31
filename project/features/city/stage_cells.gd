class_name StageCells
extends RefCounted
## The generated city's 1 m walk cells for quest 1 on the city (CityGen chunks, generated on
## demand and cached: a pure function of the district table, so the same on every run and in
## --replay). Solid = building, prop or parked car, or off the map (CitySimSolid's rule). Rivet
## is pushed out of solid cells the way the city sim pushes its people out.

var _gen: CityGen
var _chunks: Dictionary[Vector2i, PackedByteArray] = {}
## n45: chunk key -> the CityChunk somebody holds already, or null (borrow).
var _held: Callable = Callable()


func _init(gen: CityGen) -> void:
	_gen = gen


static func shipped() -> StageCells:
	return StageCells.new(CityGen.from_tables(CitySystem.DISTRICT, CitySystem.TEXTURES))


## n45: takes its chunks from `held` where that has them (free roam: the city's own residency, read
## ahead on workers). The baked chunks are the generator's bytes, so only the time moves: making
## one again cost the frame Rivet first stood in it 10 to 20 ms.
func borrow(held: Callable) -> void:
	_held = held


## Chunk `key` of the city: borrowed, else generated here.
func chunk(key: Vector2i) -> CityChunk:
	var there: CityChunk = _held.call(key) if _held.is_valid() else null
	return there if there != null else _gen.gen_chunk(key.x, key.y)


## Generates every chunk under `points` now (at load), so play never waits on one; returns the
## microseconds it took.
func prewarm(points: Array[Vector2]) -> int:
	var t0: int = Time.get_ticks_usec()
	for p: Vector2 in points:
		@warning_ignore("return_value_discarded")
		code_at(floori(p.x), floori(p.y))
	return Time.get_ticks_usec() - t0


func chunk_count() -> int:
	return _chunks.size()


func code_at(cx: int, cy: int) -> int:
	if cx < 0 or cy < 0 or cx >= SimConst.W or cy >= SimConst.W:
		return SimConst.C_VOID
	var n: int = SimConst.CHUNK_CELLS
	var key: Vector2i = Vector2i(cx / n, cy / n)
	if not _chunks.has(key):
		_chunks[key] = chunk(key).cells
	return _chunks[key][(cy % n) * n + (cx % n)]


func solid(cx: int, cy: int) -> bool:
	var c: int = code_at(cx, cy)
	return c == SimConst.C_VOID or c >= SimConst.C_BUILD


## Row `cy` from cell `from` up to `to`: 1 where solid() is true. For who reads a whole field: a
## route map asks for 5776 cells in one frame.
func solid_row(cy: int, from: int, to: int) -> PackedByteArray:
	var out: PackedByteArray = PackedByteArray()
	@warning_ignore("return_value_discarded")
	out.resize(to - from)
	out.fill(1)  # off the map
	if cy < 0 or cy >= SimConst.W:
		return out
	var n: int = SimConst.CHUNK_CELLS
	var x: int = maxi(from, 0)
	var stop: int = mini(to, SimConst.W)
	while x < stop:
		@warning_ignore("return_value_discarded")
		code_at(x, cy)  # its chunk is there from here on
		var codes: PackedByteArray = _chunks[Vector2i(x / n, cy / n)]
		var shift: int = (cy % n) * n - x / n * n
		var end: int = mini(stop, (x / n + 1) * n)
		while x < end:
			var c: int = codes[shift + x]
			if c != SimConst.C_VOID and c < SimConst.C_BUILD:
				out[x - from] = 0
			x += 1
	return out


## True when a circle of radius r at p overlaps no solid cell.
func clear(p: Vector2, r: float) -> bool:
	for cy: int in range(floori(p.y - r), floori(p.y + r) + 1):
		for cx: int in range(floori(p.x - r), floori(p.x + r) + 1):
			if not solid(cx, cy):
				continue
			var q: Vector2 = Vector2(clampf(p.x, cx, cx + 1.0), clampf(p.y, cy, cy + 1.0))
			if p.distance_squared_to(q) < r * r:
				return false
	return true


## p pushed out of every solid cell the circle overlaps (a centre inside a cell leaves by the
## nearest side).
func push_out(p: Vector2, r: float) -> Vector2:
	var out: Vector2 = p
	for cy: int in range(floori(p.y - r), floori(p.y + r) + 1):
		for cx: int in range(floori(p.x - r), floori(p.x + r) + 1):
			if not solid(cx, cy):
				continue
			var q: Vector2 = Vector2(clampf(out.x, cx, cx + 1.0), clampf(out.y, cy, cy + 1.0))
			var d: Vector2 = out - q
			var len: float = d.length()
			if len >= r:
				continue
			if len > 1e-6:
				out += d / len * (r - len)
			else:
				out = _eject(out, cx, cy, r)
	return out


static func _eject(p: Vector2, cx: int, cy: int, r: float) -> Vector2:
	var sides: Array[float] = [p.x - cx, cx + 1.0 - p.x, p.y - cy, cy + 1.0 - p.y]
	var m: float = sides.min()
	if m == sides[0]:
		return Vector2(cx - r, p.y)
	if m == sides[1]:
		return Vector2(cx + 1.0 + r, p.y)
	if m == sides[2]:
		return Vector2(p.x, cy - r)
	return Vector2(p.x, cy + 1.0 + r)


## True when a circle of radius r swept from a to b stays clear (sampled every 0.25 m).
func swept_clear(a: Vector2, b: Vector2, r: float) -> bool:
	var steps: int = maxi(ceili(a.distance_to(b) / 0.25), 1)
	for i: int in steps + 1:
		if not clear(a.lerp(b, float(i) / steps), r):
			return false
	return true


## w07 VC-15, frozen signature (area 04 reads it for guard sight): where the segment a-b first
## enters a solid cell (building, prop, parked car, off the map), or Vector2.INF when it stays
## clear. A start inside a solid cell returns a. A segment through a cell corner where either
## side cell is solid stops at the corner (no slipping between two diagonal solids).
func first_solid(a: Vector2, b: Vector2) -> Vector2:
	return first_solid_in(a, b, solid)


## The DDA of first_solid over any `solid_at(cx, cy) -> bool` (tests plant a grid).
static func first_solid_in(a: Vector2, b: Vector2, solid_at: Callable) -> Vector2:
	var cell: Vector2i = Vector2i(floori(a.x), floori(a.y))
	if solid_at.call(cell.x, cell.y):
		return a
	var d: Vector2 = b - a
	var stop: Vector2i = Vector2i(floori(b.x), floori(b.y))
	var step: Vector2i = Vector2i(signi(int(signf(d.x))), signi(int(signf(d.y))))
	var t_max: Vector2 = Vector2(_first_t(a.x, d.x), _first_t(a.y, d.y))
	var t_delta: Vector2 = Vector2(
		absf(1.0 / d.x) if d.x != 0.0 else INF, absf(1.0 / d.y) if d.y != 0.0 else INF
	)
	while cell != stop:
		var t: float = minf(t_max.x, t_max.y)
		if t > 1.0:
			break
		if t_max.x == t_max.y:
			var side_x: bool = solid_at.call(cell.x + step.x, cell.y)
			var side_y: bool = solid_at.call(cell.x, cell.y + step.y)
			cell += step
			t_max += t_delta
			if side_x or side_y or solid_at.call(cell.x, cell.y):
				return a + d * t
			continue
		if t_max.x < t_max.y:
			cell.x += step.x
			t_max.x += t_delta.x
		else:
			cell.y += step.y
			t_max.y += t_delta.y
		if solid_at.call(cell.x, cell.y):
			return a + d * t
	return Vector2.INF


## The segment fraction at which a coordinate p moving by d first crosses a cell line.
static func _first_t(p: float, d: float) -> float:
	if d > 0.0:
		return (floorf(p) + 1.0 - p) / d
	if d < 0.0:
		return (p - floorf(p)) / -d
	return INF
