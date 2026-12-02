class_name CityOpeningArt
extends RefCounted
## wk 05 (07's VC-13 asks): art for the downtown alleys and courts, drawn by the view only (the
## bake and its golden hashes are untouched). `--city-openings-art=on` (default off; off = the
## before):
## - an alley tile draws ALLEY_ART over the baked plain asphalt, in the same ground item;
## - a roof tile (roof_edge_tone 11 / roof_tone 12) draws roof_edge_tone's parapet band on every
##   face toward a street or an opening that the bake gave none: block corners (the bake paints
##   one edge per tile) and a court's inner faces.

const FLAG: String = "--city-openings-art"
const ALLEY_ART: String = "res://features/city/art/ground/alley_ground.png"
const T_EDGE: int = 11
const T_ROOF: int = 12
const T_ASPHALT: int = 72
## roof_edge_tone's parapet band: its top metre of eight (coping tiles and the hatched line)
const BAND_SHARE: float = 0.125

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


## The faces (degrees, BlockPainter._edge: 0 north, 90 east, 180 south, 270 west) block tile t
## wants a parapet on: the block's perimeter and every face on an alley or court.
static func faces(g: CityGen, t: Vector2i) -> Array[float]:
	var mx: int = posmod(t.x, CityGen.PERIOD)
	var my: int = posmod(t.y, CityGen.PERIOD)
	var out: Array[float] = []
	if _open(g, t):
		return out  # an alley or court floor has no roof
	if my == 3 or _open(g, t + Vector2i.UP):
		out.append(0.0)
	if mx == 7 or _open(g, t + Vector2i.RIGHT):
		out.append(90.0)
	if my == 7 or _open(g, t + Vector2i.DOWN):
		out.append(180.0)
	if mx == 3 or _open(g, t + Vector2i.LEFT):
		out.append(270.0)
	return out


## The faces tile t wants that its baked ground command (t_cmd at rot) does not already show.
static func missing(g: CityGen, t: Vector2i, t_cmd: int, rot: float) -> Array[float]:
	var out: Array[float] = []
	for face: float in faces(g, t):
		if t_cmd != T_EDGE or absf(angle_difference(deg_to_rad(face), rot)) > 0.01:
			out.append(face)
	return out


## Draws the extra art for ground command t_cmd (centre `pos` m, rotation `rot`) into `item`.
static func draw(item: RID, tex: CityTextures, t_cmd: int, rot: float, pos: Vector2) -> void:
	if gen == null or (t_cmd != T_EDGE and t_cmd != T_ROOF and t_cmd != T_ASPHALT) or not on():
		return
	var tile: Vector2i = Vector2i(floori(pos.x / SimConst.TILE_M), floori(pos.y / SimConst.TILE_M))
	var at: Vector2 = pos * SimConst.PX_PER_M
	if t_cmd == T_ASPHALT:
		if CityOpenings.of_tile(gen, tile) == CityOpenings.ALLEY:
			_draw_alley(item, at, tex.size_px[t_cmd], tile)
		return
	var src: Texture2D = tex.textures[T_EDGE]
	var sz: Vector2 = tex.size_px[T_EDGE]
	var region: Rect2 = Rect2(Vector2.ZERO, src.get_size() * Vector2(1.0, BAND_SHARE))
	for face: float in missing(gen, tile, t_cmd, rot):
		RenderingServer.canvas_item_add_set_transform(item, Transform2D(deg_to_rad(face), at))
		RenderingServer.canvas_item_add_texture_rect_region(
			item, Rect2(-sz * 0.5, sz * Vector2(1.0, BAND_SHARE)), src.get_rid(), region
		)


## The alley ground, turned half a turn on every other tile so a long alley does not repeat.
static func _draw_alley(item: RID, at: Vector2, sz: Vector2, tile: Vector2i) -> void:
	if _alley == null:
		_alley = load(ALLEY_ART) as Texture2D
	if _alley == null:
		return
	var rot: float = PI if posmod(tile.x, 2) == 1 else 0.0
	RenderingServer.canvas_item_add_set_transform(item, Transform2D(rot, at))
	RenderingServer.canvas_item_add_texture_rect(item, Rect2(-sz * 0.5, sz), _alley.get_rid())


static func _open(g: CityGen, t: Vector2i) -> bool:
	return CityOpenings.of_tile(g, t) != CityOpenings.NONE
