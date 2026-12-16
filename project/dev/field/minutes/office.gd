extends "res://dev/field/minutes/paper.gd"


func _draw() -> void:
	draw_texture(OFFICE, Vector2.ZERO)
	_leak()
	_atmosphere()
	_clerk()
	_props()
	_bag()
	if state.room == "office":
		if state.say.begins_with("hint_") and note_age < 244:
			_help()
		if note_age < 275:
			_speech()
		if not hover.is_empty() and pos.y < 898:
			_tag()
		hand()


func _leak() -> void:
	var t: float = posmod(step + 59, 84) / 84.
	var from := Vector2(633, 552)
	var oil := Vector2(633, 696)
	if t < .77:
		var fall: float = pow(t / .77, 3.)
		var drop: Vector2 = from.lerp(oil, fall)
		draw_line(drop, drop + Vector2(0, -4 - 15 * fall), INK, 7., true)
		draw_circle(drop, 4.8, INK, true, -1., true)
		draw_circle(drop + Vector2(1, -2), 1.5, SKY, true, -1., true)
	else:
		var spread: float = (t - .77) / .23
		draw_set_transform(oil, 0., Vector2(1., .33))
		draw_circle(Vector2.ZERO, 4 + 56 * spread, Color(SKY, 1. - spread), false, 3., true)
		draw_set_transform(Vector2.ZERO)
	if hover == "hand" or step % 119 < 9:
		var point := Vector2(671, 574)
		draw_circle(point, 19, Color(RED, .4), true, -1., true)
		draw_circle(point, 5, GOLD, true, -1., true)
		for j: int in 5:
			var dir := Vector2.from_angle(j * 1.25 + .16 * step)
			draw_line(point + dir * 7., point + dir * (12 + step % 10), PAPER, 1.9, true)


func _atmosphere() -> void:
	var t: float = step / 60.
	for i: int in 34:
		var x: float = 200 + fmod(187.2 * i + t * 7., 1045.)
		var y: float = 62 + fmod(123.1 * i + t * 13., 721.)
		var opacity: float = sin(t * 1.7 + i) * .32 + .33
		draw_circle(Vector2(x, y), 2.2, Color(PAPER, opacity), true, -1., true)
	for i: int in 7:
		var b := Vector2(1623 + sin(t * 3. + i) * 16, 309 - fmod(i * 11. + 21. * t, 65.))
		draw_circle(b, 3 + i % 3, Color(MINT, .76), false, 1.8, true)
	var dot := Vector2(166. + fmod(t * 51., 482.), 241. - fmod(t * 8., 75.6))
	draw_line(dot, dot - Vector2(55, -9), Color(Color.WHITE, .54), 2.2, true)
	draw_line(dot + Vector2(5, -1), dot - Vector2(13, -2), PAPER, 5., true)
	draw_line(dot - Vector2(7, 6), dot - Vector2(2, -7), INK, 2.4, true)


func _clerk() -> void:
	draw_set_transform(Vector2(1072, 383), -.23)
	var blink: bool = step % 253 < 8
	for side: float in [-1., 1.]:
		var x: float = side * 17 + clampf((pos.x - 1100.) / 90., -6., 6.)
		var y: float = clampf((pos.y - 390.) / 75., -4., 4.)
		if not state.awake or blink:
			draw_arc(Vector2(x, -4), 11., .34, 2.80, 16, GOLD, 3.5, true)
		else:
			box(Rect2(x - 5, y - 10, 10, 20), GOLD, Color.TRANSPARENT, 5)
			draw_circle(Vector2(x, y - 3), 3., PAPER, true, -1., true)
	draw_set_transform(Vector2.ZERO)
	if state.awake and state.say == "bell" and note_age < 49:
		for k: int in 3:
			var a: float = fmod(float(note_age + k * 15), 45.)
			draw_arc(Vector2(928, 412), 20 + a, -2.8, -.4, 22, Color(GOLD, 1 - a / 45.), 5., true)


func _props() -> void:
	if not state.bag.has("gear"):
		var top: bool = hover == "gear" and state.room == "office"
		prop("gear", Vector2(1300, 579 - (6 if top else 0)), 174, top)
	if not state.bag.has("stub"):
		draw_set_transform(Vector2(1032, 690), .2)
		prop("stub", Vector2.ZERO, 104, hover == "stub")
		draw_set_transform(Vector2.ZERO)
	clock(Vector2(1390, 148), 25 if state.repaired else 5, 85.)
	if state.repaired:
		var dir: Vector2 = Vector2.UP.rotated(step * TAU / 3600.)
		draw_line(Vector2(1390, 148), Vector2(1390, 148) + dir * 69., RED, 3., true)


func _bag() -> void:
	draw_rect(Rect2(0, 886, 1672, 164), INK)
	draw_line(Vector2(0, 886), Vector2(1672, 886), GOLD, 5.)
	for i: int in 6:
		var r: Rect2 = Case.Clues.slot(i)
		var id: String = state.bag[i] if i < state.bag.size() else ""
		var on: bool = not id.is_empty() and (hover == id or state.chosen == id)
		_tray(r, on, not id.is_empty())
		if id.is_empty():
			continue
		var jump: float = maxf(0., 1 - note_age / 24.) if state.say == id else 0.
		var lift: float = (7. if on else 0.) + 26 * sin(jump * PI)
		prop(id, r.get_center() - Vector2(0, lift), 133 if on else 120)
		if on:
			var tag := Rect2(r.position - Vector2(0, 61), Vector2(r.size.x, 49))
			box(tag, INK, GOLD)
			text(tag.position + Vector2(5, 34), copy("tag_" + id), 24, PAPER, 172.)
	text(Vector2(21, 953), copy("bag"), 23, SKY, 185.)
	text(Vector2(21, 996), "%02d  /  06" % state.bag.size(), 34, PAPER, 185.)
	button("hint", Case.SPOTS["hint"], copy("hint"))


func _tray(r: Rect2, hot: bool, filled: bool) -> void:
	var rim: Color = GOLD if hot else (SKY if filled else Color("455880"))
	box(r.grow(4.), Color("070e21"), INK, 17)
	box(r, Color("172139") if not hot else SLATE, rim, 15)
	var left: Vector2 = r.position
	var right: Vector2 = r.end
	for x: float in [left.x + 14, right.x - 14]:
		for y: float in [left.y + 14, right.y - 14]:
			draw_circle(Vector2(x, y), 3.2, rim, true, -1., true)
	if not filled:
		var p := r.get_center()
		draw_line(p - Vector2(12, 0), p + Vector2(12, 0), SLATE, 4.)
		draw_line(p - Vector2(0, 12), p + Vector2(0, 12), SLATE, 4.)
		return
	var edge := Rect2(left.x + 58, right.y - 4, r.size.x - 116., 6.)
	draw_rect(edge, GOLD if hot else MINT)


func _speech() -> void:
	var rect := Rect2(45, 747, 995, 110)
	var avatar: bool = state.say in ["key", "bell", "reply0", "reply2"]
	var ink: Color = GOLD if avatar else SKY
	box(rect, Color(INK, .96), ink, 19)
	text(rect.position + Vector2(28, 38), copy("name" if avatar else "rivet"), 22, ink)
	text(rect.position + Vector2(27, 81), copy(state.say), 31, PAPER, 940.)


func _tag() -> void:
	var c: String = copy("tag_" + hover)
	var w: float = clampf(50 + c.length() * 18, 150, 360)
	var x: float = clampf(pos.x + 29., 12., 1661. - w)
	var y: float = pos.y - 96. if pos.y > 112 else pos.y + 46
	var bubble := Rect2(x, y, w, 61)
	box(bubble, Color(INK, .96), PAPER)
	text(bubble.position + Vector2(10, 41), c, 28, PAPER, w - 20.)


func _help() -> void:
	var id: String = state.say.trim_prefix("hint_")
	id = {"key": "clerk", "wire": "locker", "tape": "case"}.get(id, id)
	if not Case.SPOTS.has(id):
		return
	var spot: Rect2 = Case.SPOTS[id]
	var height: float = sin(step * .12) * 7
	var p := Vector2(spot.get_center().x, maxf(37, spot.position.y + height - 19))
	var a := p + Vector2(-14, -16)
	var b := p + Vector2(14, -16)
	draw_polyline(PackedVector2Array([a, p, b]), INK, 14., true)
	draw_polyline(PackedVector2Array([a, p, b]), GOLD, 8., true)
