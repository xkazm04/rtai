class_name AcidRim
extends RefCounted
## The acid deck's edges (AcidFloor): the coping beam on its walls and the south side under it.

const KERB: Color = Color(0.16, 0.05, 0.19)
const BEAM_TINT: Color = Color(0.62, 0.56, 0.7)
const WALL_H_M: float = 1.6
## The deck's side, down into the dark: bands of (ground metres drawn, tint).
const SIDE: Array[Vector2] = [Vector2(1.6, 0.85), Vector2(1.5, 0.55), Vector2(1.7, 0.3)]
const SIDE_TINT: Color = Color(0.82, 0.36, 0.86)


## The deck's south side under its edge, in hard steps down to the dark.
static func side(ci: CanvasItem, plates: Texture2D, r: Rect2) -> void:
	var y: float = r.end.y
	for band: Vector2 in SIDE:
		var x: float = r.position.x
		while x < r.end.x:
			var w: float = minf(AcidFloor.PLATE_M, r.end.x - x)
			var src: Rect2 = Rect2(
				0.0, 0.0, AcidFloor.CELL_PX * w / AcidFloor.PLATE_M, AcidFloor.CELL_PX * 0.8
			)
			var dst: Rect2 = Rect2(Ink.px(Vector2(x, y)), Vector2(w, band.x) * Ink.PX_PER_M)
			ci.draw_texture_rect_region(plates, dst, src, (SIDE_TINT * band.y).clamp())
			x += AcidFloor.PLATE_M
		y += band.x


## The coping beam on a plum kerb, lifted by its height.
static func parapet(ci: CanvasItem, beam: Texture2D, r: Rect2) -> void:
	var mid: Vector2 = ci.get_global_transform() * r.get_center()
	var up: float = -ViewMode.shared().lift_at(mid, WALL_H_M).y
	ci.draw_rect(Rect2(r.position.x, r.end.y - up, r.size.x, up), KERB)
	var top: Rect2 = Rect2(r.position - Vector2(0.0, up), r.size)
	var along: bool = r.size.x >= r.size.y
	var length: float = maxf(r.size.x, r.size.y)
	var wide: float = minf(r.size.x, r.size.y)
	var run: float = wide * beam.get_width() / beam.get_height()
	ci.draw_set_transform(
		top.position if along else Vector2(top.end.x, top.position.y), 0.0 if along else PI * 0.5
	)
	var x: float = 0.0
	while x < length:
		var w: float = minf(run, length - x)
		var src: Vector2 = Vector2(beam.get_width() * w / run, beam.get_height())
		ci.draw_texture_rect_region(
			beam, Rect2(x, 0.0, w, wide), Rect2(Vector2.ZERO, src), BEAM_TINT
		)
		x += run
	ci.draw_rect(Rect2(0.0, 0.0, length, wide), Ink.INK, false, Ink.LINE_PX * 1.5)
	ci.draw_set_transform(Vector2.ZERO)
