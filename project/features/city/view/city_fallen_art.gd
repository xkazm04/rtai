class_name CityFallenArt
extends RefCounted
## wk 05 (07's VC-16 asks, --props-break): a knocked street prop lies on the ground as drawn art
## (FALLEN_ART: each breakable on its side with a few broken bits: the lamp's cracked head, the
## hydrant's splash, spilled trash, scattered papers) instead of 07's flattened, dimmed copy, and
## its cast shadow goes with it. The bake pushes a prop's shadow command 0.18 m down-right of the
## prop (ChunkBuild.add), so CityEdits, which marks commands at the prop's exact spot, never marks
## it; knocked() finds it from the knocked prop. Render only: the sim ledger is untouched.

const FALLEN_ART: String = "res://features/city/art/props/fallen_props.png"
const COLS: int = 4
const ROWS: int = 3
## the cell of each breakable (city_textures `name`), in the sheet's order
const CELLS: Dictionary[String, int] = {
	"lamp_post": 0,
	"fire_hydrant": 1,
	"trash_can": 2,
	"mailbox": 3,
	"bench": 4,
	"traffic_light": 5,
	"street_sign": 6,
	"bollard": 7,
	"police_barrier": 8,
	"barricade": 9,
	"down_litter_bins": 10,
	"down_news_boxes": 11
}
## the drawn square (m) of each lying prop: a pole lies its full height, a small a little wider
## than it stood (its spill)
const SIZE_M: Dictionary[String, float] = {
	"lamp_post": 4.2,
	"traffic_light": 4.0,
	"street_sign": 2.4,
	"fire_hydrant": 1.1,
	"trash_can": 1.3,
	"mailbox": 1.3,
	"bollard": 1.0,
	"bench": 2.2,
	"police_barrier": 2.4,
	"barricade": 2.3,
	"down_litter_bins": 2.0,
	"down_news_boxes": 1.9
}
## a part of a cell (fractions of it): the bollard cell draws a row of five (the card's facings),
## one knocked bollard is the snapped stump and the post lying beside it
const SUB: Dictionary[String, Rect2] = {"bollard": Rect2(0.36, 0.28, 0.58, 0.58)}
## ChunkBuild.add: a prop's shadow command sits this far down-right of the prop
const SHADOW_OFFSET_M: float = 0.18

## Dev A/B (city_frame --fallen-art=off): true is 07's placeholder, its shadow and its light
static var before: bool = false
static var _art: Texture2D = null
## chunk key -> {shadow command index: true}, rebuilt when the knock count moves
static var _shadows: Dictionary[Vector2i, Dictionary] = {}
static var _knocks: int = -1


## True when command c of `chunk` is knocked, or is the shadow command of a knocked prop.
static func knocked(edits: CityEdits, chunk: CityChunk, c: int) -> bool:
	if edits == null:
		return false
	var key: Vector2i = chunk.key()
	if edits.is_knocked(key, c):
		return true
	if before or chunk.xf[c * CityChunk.XF_STRIDE + 3] < 0.5 or not edits.any_in(key):
		return false
	if edits.knocks != _knocks:
		_shadows.clear()
		_knocks = edits.knocks
	if not _shadows.has(key):
		_shadows[key] = shadows_of(edits, chunk)
	return _shadows[key].has(c)


## The shadow commands (index -> true) of `chunk`'s knocked props.
static func shadows_of(edits: CityEdits, chunk: CityChunk) -> Dictionary:
	var out: Dictionary = {}
	var key: Vector2i = chunk.key()
	var n: int = chunk.tex.size()
	for i: int in n:
		var o: int = i * CityChunk.XF_STRIDE
		if chunk.xf[o + 3] > 0.5 or not edits.is_knocked(key, i):
			continue
		var want: Vector2 = Vector2(chunk.xf[o], chunk.xf[o + 1]) + Vector2.ONE * SHADOW_OFFSET_M
		for j: int in n:
			var q: int = j * CityChunk.XF_STRIDE
			if (
				chunk.xf[q + 3] > 0.5
				and chunk.tex[j] == chunk.tex[i]
				and Vector2(chunk.xf[q], chunk.xf[q + 1]).distance_to(want) < 0.01
			):
				out[j] = true
	return out


## Draws prop t lying where it stood (`at` px, the prop's turn `rot`); false when t has no
## fallen art (the caller keeps its placeholder).
static func draw(item: RID, tex: CityTextures, t: int, rot: float, at: Vector2) -> bool:
	var name: String = tex.names[t]
	if before or not CELLS.has(name):
		return false
	if _art == null:
		_art = load(FALLEN_ART) as Texture2D
	if _art == null:
		return false
	var k: int = CELLS[name]
	var cell: Vector2 = _art.get_size() / Vector2(COLS, ROWS)
	var src: Rect2 = Rect2(Vector2(k % COLS, floori(float(k) / COLS)) * cell, cell)
	if SUB.has(name):
		var part: Rect2 = SUB[name]
		src = Rect2(src.position + part.position * cell, part.size * cell)
	var sz: Vector2 = Vector2.ONE * SIZE_M[name] * SimConst.PX_PER_M
	RenderingServer.canvas_item_add_set_transform(item, Transform2D(rot, at))
	RenderingServer.canvas_item_add_texture_rect_region(
		item, Rect2(-sz * 0.5, sz), _art.get_rid(), src
	)
	return true
