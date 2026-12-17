extends RefCounted
## Matching cabinet, ticket and portrait fittings. Feed each draw its actual
## interaction rectangle. Slicing keeps the stones square even on a wide bar.
const GILT: Texture2D = preload("res://dev/field/shift/gilt.png")
const CAST: Texture2D = preload("res://dev/field/shift/den_faces.png")
const RIVET: Texture2D = preload("res://dev/field/shift/den_rivet.png")
const END := Rect2(0, 51, 224, 618)
const MID := Rect2(224, 51, 1724, 618)
const CAP := Rect2(1948, 51, 224, 618)
const INK := Color("11091a")
const IVORY := Color("ffedb9")
const COPPER := Color("96502f")
const GOLD := Color("ddb168")
const PLUM := Color("3b1931")


func frame(h: ShiftHUD01, box: Rect2) -> void:
	var w := floorf(box.size.y * END.size.x / END.size.y)
	var lip := Vector2(w, box.size.y)
	h.plate(Rect2(box.position + Vector2(0, 3), box.size).grow(-2.), INK, box.size.y * .1)
	h.draw_texture_rect_region(GILT, Rect2(box.position, lip), END)
	var middle := Rect2(box.position + Vector2(w, 0), box.size - Vector2(w * 2., 0))
	h.draw_texture_rect_region(GILT, middle, MID)
	h.draw_texture_rect_region(GILT, Rect2(box.end - lip, lip), CAP)


func tag(h: ShiftHUD01, rect: Rect2, tone: Color, raised: bool) -> void:
	var base := Color("2c1128") if not raised else tone.lerp(INK, .57)
	var brass := GOLD if not raised else tone
	h.plate(rect.grow(3.), INK, 10.)
	h.fade(
		rect.grow(2. if raised else 1.),
		brass.lightened(.19),
		brass.darkened(.24 if raised else .44),
		9.
	)
	h.fade(rect, base, INK, 8.)
	h.fade(rect.grow(-3.), Color(brass, .114), Color(brass, .006), 6.)


func lozenge(h: ShiftHUD01, p: Vector2, width: float, tone: Color) -> void:
	var top := Vector2.UP * width
	var side := Vector2.RIGHT * width * .75
	var path := PackedVector2Array([p - side, p + top, p + side, p - top])
	h.draw_polygon(path, PackedColorArray([tone, IVORY, tone, tone.darkened(.74)]))
	@warning_ignore("return_value_discarded")
	path.append(path[0])
	h.draw_polyline(path, INK, 1.65, true)
	h.draw_line(p - top * .41, p + side * .6, Color(INK, .62), 1.6, true)
	h.draw_line(p + side * .45, p + top * .28, IVORY, 1., true)


func line(h: ShiftHUD01, start: Vector2, end: Vector2) -> void:
	var n: Vector2 = start.direction_to(end).orthogonal()
	h.draw_line(start, end, COPPER, 3.)
	h.draw_line(start - n, end - n, GOLD, 1.)


func portrait(h: ShiftHUD01, rect: Rect2, who: int, lit: bool) -> void:
	var r := Rect2(rect.position + Vector2(0, 13), rect.size - Vector2(0, 14))
	var tone: Color = h.MINT if lit else GOLD
	var shade := Color("144349") if lit else Color("4a213f")
	h.plate(Rect2(r.position + Vector2.DOWN * 3., r.size).grow(4.), INK, 15.)
	h.fade(r.grow(3.), tone.lightened(.27), tone.darkened(.44), 15.)
	h.plate(r.grow(1.), INK, 14.)
	h.fade(r.grow(-2.), shade, INK, 12.)
	var b := Rect2(rect.position + Vector2(1, -1), rect.size - Vector2(2, 4))
	bust(h, b, who)
	var rail := Rect2(r.position.x + 2., r.end.y - 5., r.size.x - 4., 7.)
	h.plate(rail.grow(1.), INK, 2.)
	h.fade(rail, tone.lightened(.22), tone.darkened(.6), 2.)
	if lit:
		lozenge(h, Vector2(r.get_center().x, rail.get_center().y), 10., tone)
		for edge: int in [-1, 1]:
			var p := r.get_center() + Vector2((r.size.x * .5 + 2.) * edge, 0)
			lozenge(h, p, 7., tone)


func bust(h: ShiftHUD01, rect: Rect2, who: int) -> void:
	var card: int = _expression(h.state) if who == 0 else who
	if who == 3 and not h.state.warned and h.state.count < 2:
		card = 0
	var art: Texture2D = RIVET if who == 0 else CAST
	var half := art.get_size() * .5
	var corner := Vector2(card % 2, 1. if card >= 2 else 0.) * half
	var base := Rect2(corner + Vector2(6, 3), half - Vector2(12, 14))
	h.draw_texture_rect_region(
		art, Rect2(rect.position + Vector2(3, 5), rect.size), base, Color(INK, .86)
	)
	h.draw_texture_rect_region(art, rect, base)


func _expression(state: ShiftCase01) -> int:
	if state.page in [ShiftCase01.Page.CLEARED, ShiftCase01.Page.BLOWBACK] or state.freed():
		return 3
	if state.warned or state.page in [ShiftCase01.Page.REFUSAL, ShiftCase01.Page.RETRY]:
		return 1
	return 2 if state.mode == ShiftCase01.Mode.WORK or state.debt else 0
