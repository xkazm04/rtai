class_name SquadCarInk
extends RefCounted
## The officer's legs are drawn at his normal depth. The fingers need to
## overlap the sill. Both use the same metre-wide black keyline.

const PPM: float = SimConst.PX_PER_M
const TAN: Color = Color("#eaa65e")
const CUFF: Color = Color("#6c412e")
const INK: Color = Color("#171318")


static func palm(
	ci: Node2D, wrist: Vector2, direction: Vector2, side: float, spread: float
) -> void:
	var axis: Vector2 = direction.orthogonal() * side
	# One ink silhouette from the heel of the hand to the open thumb.
	if direction.is_zero_approx():
		return
	var reach: float = 0.19 + 0.05 * spread
	var fingers: Vector2 = wrist + direction * reach
	var outline: PackedVector2Array = [
		(wrist - axis * 0.07 - direction * 0.04) * PPM,
		(wrist - axis * 0.17 + direction * 0.05) * PPM,
		(wrist - axis * 0.15 + direction * 0.10) * PPM,
		(wrist - axis * 0.09 + direction * 0.085) * PPM,
		(fingers - axis * 0.077) * PPM,
		(fingers + axis * 0.055) * PPM,
		(fingers + axis * 0.105 - direction * 0.055) * PPM,
		(wrist + axis * 0.08 - direction * 0.04) * PPM
	]
	ci.draw_colored_polygon(outline, TAN)
	ci.draw_polyline(outline, INK, 1.7, true)
	ci.draw_line((fingers - direction * 0.09) * PPM, fingers * PPM, CUFF, 1.0, true)


static func stroke(ci: Node2D, a: Vector2, b: Vector2, width: float, colour: Color) -> void:
	for pass_id: int in 2:
		var col: Color = INK if pass_id == 0 else colour
		var w: float = width + (0.068 if pass_id == 0 else 0.0)
		ci.draw_line(a * PPM, b * PPM, col, w * PPM, true)
		ci.draw_circle(a * PPM, w * 0.5 * PPM, col, true, -1.0, true)
		ci.draw_circle(b * PPM, w * 0.5 * PPM, col, true, -1.0, true)
