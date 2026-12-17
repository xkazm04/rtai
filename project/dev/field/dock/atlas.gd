extends RefCounted
## Original transparent atlases. Explicit padded source rectangles keep the
## tank's barrel and the radio aerial separate at every display size.
const MEN: Texture2D = preload("res://dev/field/dock/troops.png")
const PLANT: Texture2D = preload("res://dev/field/dock/machines.png")
const RELIEF: Array[Rect2] = [
	Rect2(0, 0, 422, 403),
	Rect2(521, 0, 195, 403),
	Rect2(837, 30, 417, 355),
	Rect2(0, 450, 421, 326),
	Rect2(430, 470, 392, 315),
	Rect2(829, 400, 425, 411),
	Rect2(0, 904, 422, 315),
	Rect2(422, 887, 412, 341),
	Rect2(850, 850, 397, 372)
]
const EFFECT: Texture2D = preload("res://dev/field/dock/aftermath.png")
const BOTTOM: Array[int] = [345, 338, 324, 339, 714, 715, 706, 705, 1086, 1085, 1076, 1076]
const TOP: Array[int] = [0, 0, 0, 18, 355, 354, 354, 359, 723, 728, 738, 748]


func portion(id: int) -> Rect2:
	return RELIEF[id]


func troop(role: int, step: int) -> Rect2:
	var idx: int = role * 4 + step
	return Rect2(step * 362 + 1, TOP[idx], 360, BOTTOM[idx] - TOP[idx])


func draw(
	h: CanvasItem, which: int, base: Vector2, height: float, tint: Color = Color.WHITE
) -> void:
	var src: Rect2 = portion(which)
	var size: Vector2 = src.size * height / src.size.y
	var dest := Rect2(base - Vector2(size.x * .5, size.y * .82), size)
	h.draw_texture_rect_region(PLANT, dest, src, tint)


func unit(h: CanvasItem, p: DockPiece08, height: float, step: int, tint: Color) -> void:
	if p.role >= DockPiece08.Role.FORGE:
		draw(h, p.role - 3, Vector2.ZERO, height, tint)
	else:
		var src: Rect2 = troop(p.role, step)
		var size: Vector2 = src.size * height / src.size.y
		var dest := Rect2(Vector2(-.5 * size.x, -height * .91), size)
		h.draw_texture_rect_region(MEN, dest, src, tint)


func decal(
	h: CanvasItem, id: int, center: Vector2, width: float, color: Color = Color.WHITE
) -> void:
	var index := Vector2(id % 4, floori(id / 4.))
	var span: float = EFFECT.get_width() * .25
	var r := Rect2(index * span + Vector2.ONE * 3., Vector2.ONE * (span - 6.))
	h.draw_texture_rect_region(
		EFFECT, Rect2(center - Vector2.ONE * width * .5, Vector2.ONE * width), r, color
	)
