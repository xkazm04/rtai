extends RefCounted
## Incoming calls play through a brass radio. The two lines carry distinct
## painted crests and a small dancing level meter.
const GILT := Color("ffc169")
const BRASS := Color("b76732")
const OXIDE := Color("194057")
const HEART := Vector2(133, 662)


func draw(h: ShiftHUD01, fuse: bool) -> void:
	var r := Rect2(47, 582, 173, 172)
	h.plate(r.grow(7.), h.INK, 17.)
	h.fade(r.grow(5.), h.PALE, BRASS, 16.)
	h.plate(r.grow(2.), h.INK, 14.)
	h.fade(r, OXIDE if fuse else Color("671537"), h.NIGHT, 15.)
	var line: Color = h.MINT if fuse else GILT
	for i: int in 10:
		var y := 606 + 12 * i
		h.plate(Rect2(55, y, 157, 5), h.INK, 2.)
	for side: int in [-1, 1]:
		for j: int in [-1, 1]:
			var bolt := Vector2(133 + side * 67, 668 + j * 69)
			h.draw_circle(bolt, 6., h.INK, true, -1., true)
			h.draw_circle(bolt, 4., GILT, true, -1., true)
			h.draw_line(bolt - Vector2(2, 2), bolt + Vector2(2, 2), BRASS, 2., true)
	_rim(h, line)
	if fuse:
		_bolt(h, line)
	else:
		_ingots(h, line)
	_voice(h, line)


func _rim(h: ShiftHUD01, line: Color) -> void:
	h.draw_circle(HEART, 66., h.INK, true, -1., true)
	h.draw_circle(HEART, 62., BRASS, true, -1., true)
	h.draw_circle(HEART, 59., GILT, true, -1., true)
	h.draw_circle(HEART, 56., h.NIGHT, true, -1., true)
	for i: int in 18:
		var p := HEART + Vector2.UP.rotated(i * TAU / 18.) * 48.
		h.draw_circle(p, 5., BRASS, true, -1., true)
		h.draw_circle(p, 3.5, h.INK, true, -1., true)
	h.draw_circle(HEART, 40., line, true, -1., true)
	h.draw_circle(HEART, 38., h.INK, true, -1., true)


func _bolt(h: ShiftHUD01, tone: Color) -> void:
	var path := PackedVector2Array(
		[
			HEART + Vector2(11, -32),
			HEART + Vector2(-21, 4),
			HEART + Vector2(-4, 4),
			HEART + Vector2(-11, 32),
			HEART + Vector2(22, -5),
			HEART + Vector2(5, -5)
		]
	)
	h.draw_colored_polygon(path, tone)
	h.draw_line(HEART + Vector2(-16, 2), HEART + Vector2(5, -22), h.PALE, 2., true)


func _ingots(h: ShiftHUD01, tone: Color) -> void:
	for pos: Vector2 in [Vector2(0, -10), Vector2(-13, 9), Vector2(13, 9)]:
		var p := HEART + pos
		h.plate(Rect2(p.x - 12, p.y - 6, 24, 15), BRASS, 3.)
		h.plate(Rect2(p.x - 10, p.y - 8, 20, 12), tone, 2.)
		h.plate(Rect2(p.x - 9, p.y - 7, 18, 3), h.PALE, 1.)


func _voice(h: ShiftHUD01, tone: Color) -> void:
	var panel := Rect2(77, 716, 112, 27)
	h.plate(panel.grow(2.), BRASS, 5.)
	h.plate(panel, h.INK, 5.)
	var time := h.state.age * .283
	for i: int in 16:
		var wave := sin(time + i * .394) * cos(i * 3.41 - time * .731)
		var height := 4. + absf(wave) * 17.
		h.plate(Rect2(86 + i * 6, 729 - height * .5, 3, height), tone, 1.)
