class_name RoofOverlay
extends RefCounted
## The roof overlay hook for area 05 (w07 session 4): ChunkLift calls after() right after it
## draws a building's lifted roof, so a parapet edge or a corner can be drawn ON the roof art (the
## roof covers its whole footprint in both views; drawn before it, an edge never shows). Unset
## `callback` (the default) costs one is_valid() a roof and draws nothing.
## callback(item: RID, roof: RoofOverlay): read the roof from this object's fields, valid during
## the call: item is the canvas item the roof went into (draw into it: same band, same order).

const SIDE_N: int = 1
const SIDE_E: int = 2
const SIDE_S: int = 4
const SIDE_W: int = 8

var callback: Callable = Callable()
## The chunk being drawn (ChunkLift.order sets it): the tiles the sides read.
var chunk: CityChunk = null
var calls: int = 0
## The roof of this call: the world tile (8 m) of its north-west corner and its size in tiles; the
## exposed sides (SIDE_N | SIDE_E | SIDE_S | SIDE_W: a neighbouring tile inside the chunk that is
## not a building block: a street, a plaza, an alley); its draw transform (px: rotation and the
## lifted centre, already set on the item); its city_textures id.
var tile: Vector2i = Vector2i.ZERO
var tiles: Vector2i = Vector2i.ONE
var sides_open: int = 0
var xf: Transform2D = Transform2D()
var tex: int = -1


## A roof of texture `t` centred at `centre_m` with ground size `size_m` was just drawn at `p_xf`.
func after(item: RID, t: int, centre_m: Vector2, size_m: Vector2, p_xf: Transform2D) -> void:
	if not callback.is_valid():
		return
	var tm: float = SimConst.TILE_M
	tile = Vector2i(((centre_m - size_m * 0.5) / tm + Vector2.ONE * 0.25).floor())
	tiles = Vector2i(maxi(roundi(size_m.x / tm), 1), maxi(roundi(size_m.y / tm), 1))
	sides_open = sides(chunk, tile, tiles)
	xf = p_xf
	tex = t
	calls += 1
	callback.call(item, self)


## The exposed sides of the tile rect (at, size) in `c` (0 without a chunk).
static func sides(c: CityChunk, at: Vector2i, size: Vector2i) -> int:
	if c == null:
		return 0
	var out: int = 0
	for k: int in size.x:
		out |= SIDE_N if _open(c, at + Vector2i(k, -1)) else 0
		out |= SIDE_S if _open(c, at + Vector2i(k, size.y)) else 0
	for k: int in size.y:
		out |= SIDE_W if _open(c, at + Vector2i(-1, k)) else 0
		out |= SIDE_E if _open(c, at + Vector2i(size.x, k)) else 0
	return out


## A tile inside the chunk that is not a building block.
static func _open(c: CityChunk, t: Vector2i) -> bool:
	var n: int = SimConst.CHUNK_TILES
	var l: Vector2i = t - Vector2i(c.cx, c.cy) * n
	if l.x < 0 or l.y < 0 or l.x >= n or l.y >= n:
		return false
	return c.tiles[l.y * n + l.x] != SimConst.T_BLOCK
