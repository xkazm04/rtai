class_name PropBase
extends RefCounted
## One rule in the yard and the gauntlet street: whatever blocks movement (and shots) stands on
## a dark contact base the exact size of its collision footprint. Drawn above the floor decals
## and below the prop art; nothing passable gets one. wk 05 GA-08: moved from the gauntlet to
## core/render so the streamed city's prop cards draw it too (LAY-05), at any px per metre.

## Near-black, a touch cool so it never reads as a warm stain on the ochre floor. Densest along
## the south edge where the object meets the ground, lighter to the north: a contact shadow.
const TINT: Color = Color(0.03, 0.03, 0.04, 0.66)
const NORTH_SHARE: float = 0.45
## The soft rim, in metres, centred on the footprint edge (0.15 m in, 0.15 m out), so the visible
## edge stays within 0.25 m of the collision; a contact shade, not a hard slab.
const EDGE_M: float = 0.30
## The quest and arena canvases' metre (boot Ink.PX_PER_M); the city passes SimConst.PX_PER_M.
const CANVAS_PX_PER_M: float = 48.0


## `box_m` is the collision footprint in metres; drawn in the canvas's metre-to-pixel space.
static func draw(ci: CanvasItem, box_m: Rect2, tint: Color = TINT) -> void:
	# Straight to the canvas item (same command list and transform as CanvasItem.draw_*), so a
	# recorder replaying a draw pass outside NOTIFICATION_DRAW adds commands instead of erroring.
	draw_rid(ci.get_canvas_item(), box_m, tint, CANVAS_PX_PER_M)


## draw() onto a raw canvas item at `px_per_m` (the streamed city's chunk items).
static func draw_rid(item: RID, box_m: Rect2, tint: Color, px_per_m: float) -> void:
	for s: Dictionary in shapes(box_m, tint, px_per_m):
		var pts: PackedVector2Array = s["points"]
		var cols: PackedColorArray = s["colors"]
		RenderingServer.canvas_item_add_polygon(item, pts, cols)


## What `draw` issues, in order: the inner fill (only when the box has an inner area), then four
## rim quads fading to alpha 0 outside. Each is `{points, colors}` (packed arrays).
static func shapes(
	box_m: Rect2, tint: Color = TINT, px_per_m: float = CANVAS_PX_PER_M
) -> Array[Dictionary]:
	var half: float = EDGE_M * 0.5
	var inner: Rect2 = box_m.grow(-half)
	if inner.size.x <= 0.0 or inner.size.y <= 0.0:
		inner = Rect2(box_m.get_center(), Vector2.ZERO)
	var north: Color = Color(tint, tint.a * NORTH_SHARE)
	var shade: PackedColorArray = PackedColorArray([north, north, tint, tint])
	var a: PackedVector2Array = _corners(inner, px_per_m)
	var b: PackedVector2Array = _corners(box_m.grow(half), px_per_m)
	var out: Array[Dictionary] = []
	if inner.has_area():
		out.append({"points": a, "colors": shade})
	for i: int in 4:
		var j: int = (i + 1) % 4
		var quad: PackedVector2Array = PackedVector2Array([a[i], a[j], b[j], b[i]])
		var fade: PackedColorArray = PackedColorArray(
			[shade[i], shade[j], Color(shade[j], 0.0), Color(shade[i], 0.0)]
		)
		out.append({"points": quad, "colors": fade})
	return out


## Top-left, top-right, bottom-right, bottom-left, in pixels.
static func _corners(r: Rect2, px_per_m: float) -> PackedVector2Array:
	return PackedVector2Array(
		[
			r.position * px_per_m,
			Vector2(r.end.x, r.position.y) * px_per_m,
			r.end * px_per_m,
			Vector2(r.position.x, r.end.y) * px_per_m,
		]
	)
