class_name CityParapets
extends RefCounted
## wk 05 (07's VC-13 ask, through 07's RoofOverlay hook): a lifted roof gets a parapet on every
## exposed side (RoofOverlay.sides_open: a street, a plaza, an alley or a court beside it), so a
## block's corner roofs show both their street faces and a court's inner roofs show theirs. The
## parapet is roof_edge_tone's coping band (its top metre: the cap tiles and the hatched line),
## drawn on the roof art, world-aligned, the caps outward. `--city-parapets=on` (default off;
## off = the before). The hook runs under a tilt only (ChunkLift); the flat view draws none, and
## a side across a chunk edge reads closed (RoofOverlay).

const FLAG: String = "--city-parapets"
const T_EDGE: int = 11
## roof_edge_tone's coping band: its top metre of eight
const BAND_SHARE: float = 0.125
const BAND_M: float = 0.9
## a roof plate reaches this far past its tiles on each side (8.4 m over an 8 m tile)
const OVERHANG_M: float = 0.2
## RoofOverlay side bit -> the band's turn (degrees: 0 north, 90 east, 180 south, 270 west)
const TURNS: Dictionary[int, float] = {1: 0.0, 2: 90.0, 4: 180.0, 8: 270.0}

## Tests: &"on" / &"off" overrides the flag; &"" reads it.
static var mode: StringName = &""
static var drawn: int = 0
static var _edge: Texture2D = null


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


## Connects to the chunk view's roof hook (CityView.setup); a flat view has no lift: nothing.
static func attach(chunks: ChunkView, tex: CityTextures) -> void:
	if chunks == null or chunks.lift == null or not on():
		return
	_edge = tex.textures[T_EDGE]
	chunks.lift.roof_hook.callback = draw


## The hook: a band on each open side of `roof`, into `item` (the roof's own canvas item).
static func draw(item: RID, roof: RoofOverlay) -> void:
	if _edge == null or roof.sides_open == 0:
		return
	var half: Vector2 = Vector2(roof.tiles) * SimConst.TILE_M * 0.5 + Vector2.ONE * OVERHANG_M
	for bit: int in TURNS:
		if (roof.sides_open & bit) != 0:
			_band(item, roof.xf.origin, half, TURNS[bit])
			drawn += 1


## One band along the side the turn `deg` faces, `half` = the roof's half extent (m).
static func _band(item: RID, origin: Vector2, half: Vector2, deg: float) -> void:
	var across: Vector2 = half if deg == 0.0 or deg == 180.0 else Vector2(half.y, half.x)
	var ppm: float = SimConst.PX_PER_M
	var rect: Rect2 = Rect2(-across * ppm, Vector2(across.x * 2.0, BAND_M) * ppm)
	var src: Rect2 = Rect2(Vector2.ZERO, _edge.get_size() * Vector2(1.0, BAND_SHARE))
	RenderingServer.canvas_item_add_set_transform(item, Transform2D(deg_to_rad(deg), origin))
	RenderingServer.canvas_item_add_texture_rect_region(item, rect, _edge.get_rid(), src)
