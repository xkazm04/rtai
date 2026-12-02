class_name CityTurfArt
extends RefCounted
## wk 05 (07's VC-14 ask): a gang turf reads as one. On the ground of a zone with a faction
## (CityZones.faction_at; today 07's placeholder `turf_a`), SHARE of the street, kerb and plaza
## tiles carry one hand-painted territory mark from TURF_TAGS (crown, struck circle, arrow,
## tallies, skull with wrench, smear), placed, picked and turned by the tile's own hash
## (CityGen.rnd: the same mark every visit). Drawn by the view only, into the tile's ground item
## after its ground: the bake is untouched. `--turf-art=on` (default off; off = the before).
## The paint is a dull oxblood, outside the strict signal red.

const FLAG: String = "--turf-art"
const TURF_TAGS: String = "res://features/city/art/decals/turf_tags.png"
const COLS: int = 3
const ROWS: int = 2
const SHARE: float = 0.35
const SIZE_M: float = 2.6
## the mark's centre stays this far from the tile centre, so it never crosses into a neighbour
const OFFSET_M: float = 1.4
## roof ground (roof_edge_tone, roof_tone): hidden under the roof plates
const ROOFS: Array[int] = [11, 12]
const SALT: int = 510

## Tests: &"on" / &"off" overrides the flag; &"" reads it.
static var mode: StringName = &""
static var _tags: Texture2D = null


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


## The mark tile t carries (0..5), or -1: none, or not on a turf.
static func mark(g: CityGen, t: Vector2i) -> int:
	var centre: Vector2 = (Vector2(t) + Vector2.ONE * 0.5) * SimConst.TILE_M
	if g.zones.faction_at(centre) == &"" or g.rnd(t.x, t.y, 0, SALT) >= SHARE:
		return -1
	return int(g.rnd(t.x, t.y, 1, SALT) * COLS * ROWS) % (COLS * ROWS)


## Draws the mark of the tile holding ground command t_cmd (centre `pos` m) into `item`, when it
## has one. Placed from the tile centre, not the command's: a tile with several ground pieces
## draws the same mark at the same spot after each, so the last one leaves it on top.
static func draw(g: CityGen, item: RID, t_cmd: int, pos: Vector2) -> void:
	if g == null or ROOFS.has(t_cmd) or not on():
		return
	var t: Vector2i = Vector2i(floori(pos.x / SimConst.TILE_M), floori(pos.y / SimConst.TILE_M))
	var k: int = mark(g, t)
	if k < 0:
		return
	if _tags == null:
		_tags = load(TURF_TAGS) as Texture2D
	if _tags == null:
		return
	var off: Vector2 = (
		Vector2(g.rnd(t.x, t.y, 2, SALT), g.rnd(t.x, t.y, 3, SALT)) * 2.0 - Vector2.ONE
	)
	var centre: Vector2 = (Vector2(t) + Vector2.ONE * 0.5) * SimConst.TILE_M
	var at: Vector2 = (centre + off * OFFSET_M) * SimConst.PX_PER_M
	var turn: float = g.rnd(t.x, t.y, 4, SALT) * TAU
	var cell: Vector2 = _tags.get_size() / Vector2(COLS, ROWS)
	var src: Rect2 = Rect2(Vector2(k % COLS, floori(float(k) / COLS)) * cell, cell)
	var sz: Vector2 = Vector2.ONE * SIZE_M * SimConst.PX_PER_M
	RenderingServer.canvas_item_add_set_transform(item, Transform2D(turn, at))
	RenderingServer.canvas_item_add_texture_rect_region(
		item, Rect2(-sz * 0.5, sz), _tags.get_rid(), src
	)
