class_name CityOpeningArt
extends RefCounted
## wk 05 (07's VC-13 ask): ground art for the alleys, drawn by the view only (the
## bake and its golden hashes are untouched). `--city-openings-art=on` (default off; off = the
## before):
## an alley tile draws ALLEY_ART over the baked plain asphalt, in the same ground item. (07's
## second ask, corner and court parapets, is not here: a ground band on the roof tile hides under
## the roof plate in both the top and the lifted view; it needs a draw in the roof pass.)

const FLAG: String = "--city-openings-art"
const ALLEY_ART: String = "res://features/city/art/ground/alley_ground.png"
const T_ASPHALT: int = 72

## Tests: &"on" / &"off" overrides the flag; &"" reads it.
static var mode: StringName = &""
static var gen: CityGen = null
static var _alley: Texture2D = null


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


## The city view hands over its generator (CityView.setup).
static func bind(g: CityGen) -> void:
	gen = g


## Draws the alley art for ground command t_cmd (centre `pos` m) into `item`; the one ChunkView
## hook for 05's view-only ground art, so it also hands the command to CityTurfArt (--turf-art).
static func draw(item: RID, tex: CityTextures, t_cmd: int, pos: Vector2) -> void:
	CityTurfArt.draw(gen, item, t_cmd, pos)
	if gen == null or t_cmd != T_ASPHALT or not on():
		return
	var tile: Vector2i = Vector2i(floori(pos.x / SimConst.TILE_M), floori(pos.y / SimConst.TILE_M))
	if CityOpenings.of_tile(gen, tile) == CityOpenings.ALLEY:
		_draw_alley(item, pos * SimConst.PX_PER_M, tex.size_px[t_cmd], tile)


## The alley ground, turned half a turn on every other tile so a long alley does not repeat.
static func _draw_alley(item: RID, at: Vector2, sz: Vector2, tile: Vector2i) -> void:
	if _alley == null:
		_alley = load(ALLEY_ART) as Texture2D
	if _alley == null:
		return
	var rot: float = PI if posmod(tile.x, 2) == 1 else 0.0
	RenderingServer.canvas_item_add_set_transform(item, Transform2D(rot, at))
	RenderingServer.canvas_item_add_texture_rect(item, Rect2(-sz * 0.5, sz), _alley.get_rid())
