class_name ChunkViewMarks
extends RefCounted
## ChunkView's extra marks: the parapet core under a lifted roof, and (w07 VC-16, --props-break)
## a knocked prop drawn toppled on the ground decals: flattened toward the camera, dimmed.

const CORE: Color = Color(0.09, 0.075, 0.106, 1.0)
const FALLEN: Color = Color(0.62, 0.58, 0.56, 1.0)
const FALLEN_SQUASH: float = 0.45


## The parapet core at the baked shadow position plus the extra offset `core_px`.
static func core(
	item: RID, tex: CityTextures, t: int, rot: float, at: Vector2, core_px: Vector2
) -> void:
	var sz: Vector2 = tex.size_px[t]
	RenderingServer.canvas_item_add_set_transform(item, Transform2D(rot, at + core_px))
	RenderingServer.canvas_item_add_texture_rect(
		item, Rect2(-sz * 0.5, sz), tex.rids[t], false, CORE
	)


## A knocked prop lying where it stood (`at` in px).
static func fallen(item: RID, tex: CityTextures, t: int, rot: float, at: Vector2) -> void:
	if CityFallenArt.draw(item, tex, t, rot, at):  # wk 05: the drawn toppled art
		return
	var sz: Vector2 = tex.size_px[t]
	var drop: Vector2 = Vector2(0.0, sz.y * (1.0 - FALLEN_SQUASH) * 0.5)
	var xf: Transform2D = Transform2D(rot, Vector2(1.0, FALLEN_SQUASH), 0.0, at + drop)
	RenderingServer.canvas_item_add_set_transform(item, xf)
	RenderingServer.canvas_item_add_texture_rect(
		item, Rect2(-sz * 0.5, sz), tex.rids[t], false, FALLEN
	)


## Row-major world order of a band's 64 m quadrants, including across chunk boundaries.
static func quadrant_order(key: Vector2i, item: int) -> int:
	var quad: Vector2i = key * 2 + Vector2i(item & 1, (item >> 1) & 1)
	return quad.y * (2 * SimConst.CITY_CHUNKS) + quad.x
