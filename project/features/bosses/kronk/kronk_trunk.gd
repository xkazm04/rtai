class_name KronkTrunk
extends RefCounted
## Draws one cell of Kronk's sheet as two joined quads, so the body can carry weight without a
## new sprite: the trunk (cell top to the hip row) leans by `lean_px` at its top, and the legs
## (hip row to the cell's bottom) are sheared so the feet land `feet_px` from where the cell
## would put them (KronkGait.shear_m: the stance foot stays on its spot while the trunk travels).
## `dip_px` drops the trunk onto the legs for a footfall. Render only; all in the caller's px.

## The hip row, as a share of the cell's height (row 160 of 288 on the war machine's sheet).
const HIP_K: float = 0.556
## The soles sit at this share of the cell's height (row 255): the shear is exact there.
const SOLE_K: float = 0.885

var lean_px: Vector2 = Vector2.ZERO
var feet_px: Vector2 = Vector2.ZERO
var dip_px: float = 0.0
var tint: Color = Color.WHITE
## Mirrored left to right (he faces left).
var flip: bool = false


## `src` is the cell in the sheet (px), `dst` where it goes.
func draw(ci: CanvasItem, sheet: Texture2D, src: Rect2, dst: Rect2) -> void:
	var tex: Vector2 = sheet.get_size()
	var u0: float = (src.end.x if flip else src.position.x) / tex.x
	var u1: float = (src.position.x if flip else src.end.x) / tex.x
	var v0: float = src.position.y / tex.y
	var v1: float = src.end.y / tex.y
	var vh: float = lerpf(v0, v1, HIP_K)
	var x0: float = dst.position.x
	var x1: float = dst.position.x + dst.size.x
	var y0: float = dst.position.y
	var y1: float = dst.position.y + dst.size.y
	var yh: float = lerpf(y0, y1, HIP_K) + dip_px
	var top: Vector2 = lean_px + Vector2(0.0, dip_px)
	var foot: Vector2 = feet_px * ((1.0 - HIP_K) / (SOLE_K - HIP_K))
	var cols: PackedColorArray = PackedColorArray([tint, tint, tint, tint])
	ci.draw_polygon(
		PackedVector2Array(
			[Vector2(x0, y0) + top, Vector2(x1, y0) + top, Vector2(x1, yh), Vector2(x0, yh)]
		),
		cols,
		PackedVector2Array([Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, vh), Vector2(u0, vh)]),
		sheet
	)
	ci.draw_polygon(
		PackedVector2Array(
			[Vector2(x0, yh), Vector2(x1, yh), Vector2(x1, y1) + foot, Vector2(x0, y1) + foot]
		),
		cols,
		PackedVector2Array([Vector2(u0, vh), Vector2(u1, vh), Vector2(u1, v1), Vector2(u0, v1)]),
		sheet
	)
