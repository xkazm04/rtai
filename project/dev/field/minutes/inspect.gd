extends "res://dev/field/minutes/paper.gd"

const TESTS: Array[String] = ["test_hand", "test_board", "test_stub"]


## Large controls use the exact same rectangles as the pointer and pad.
func _draw() -> void:
	if state.room == "office":
		return
	draw_rect(Rect2(0, 0, 1672, 1045), Color(INK, .64))
	var shift: float = pow(maxf(0., 1. - age / 12.), 2.) * 47.
	if flash:
		shift += sin(flash * .75) * flash * .28
	draw_set_transform(Vector2(shift, 0.))
	box(Rect2(332, 150, 1030, 660), INK, SLATE, 22)
	box(Rect2(320, 130, 1030, 660), PAPER, INK, 22)
	box(Rect2(324, 134, 1022, 107), BLUE, INK, 20)
	draw_rect(Rect2(324, 205, 1022, 36), BLUE)
	for j: int in 18:
		var x: int = 332 + j * 56
		draw_line(Vector2(x, 757), Vector2(x + 21, 724), BLUE if j % 2 else RED, 20., true)
	text(Vector2(369, 202), copy("head_" + state.room), 43, Color.WHITE, 843)
	if state.room == "solved":
		_filed()
		return
	button("close", Case.EXIT, "×")
	var label: String = copy("err_" + state.room) if flash > 0 else copy("ask_" + state.room)
	text(Vector2(380, 296), label, 29, RED if flash else INK, 912)
	match state.room:
		"case", "deck", "clock":
			_machine()
		"clerk", "audit":
			_questions()
		"playback":
			_record()
		"hand":
			_scan()
		"stub", "board":
			_evidence()
	text(Vector2(402, 698), copy("foot_" + state.room), 24, INK, 470)
	button("apply", Case.SUBMIT, copy("do_" + state.room))
	draw_set_transform(Vector2.ZERO)
	hand()


func _machine() -> void:
	var lock: bool = state.room == "case"
	var deck: bool = state.room == "deck"
	box(Rect2(415, 331, 846, 225), INK, SLATE, 29)
	for i: int in 3:
		var r: Rect2 = Case.lever(i)
		var high: bool = hover == str(i)
		box(r, BLUE if high else SLATE, GOLD if high else LINE, 20)
		var center: Vector2 = r.get_center()
		if lock:
			text(r.position + Vector2(0, 123), str(state.code[i]), 101, PAPER, r.size.x)
		elif deck:
			_jack(center, state.turns[i])
		else:
			var label: String = ["−5", "+5", "+15"][i]
			text(r.position + Vector2(0, 106), label, 53, PAPER, r.size.x)
	if deck:
		_pins()
		prop("wire", Vector2(481, 444), 104)
		prop("tape", Vector2(1199, 444), 106)
	elif lock:
		prop("key", Vector2(479, 444), 106)
		_screws(1202)
	else:
		draw_circle(Vector2(488, 444), 60, PAPER, true, -1., true)
		clock(Vector2(488, 444), state.minute, 64.)
		prop("gear", Vector2(1197, 444), 113)
	var line: String = copy("help_" + state.room)
	if not lock and not deck:
		line = line % state.minute
	if lock and "stub" in state.bag:
		line = copy("serial")
	text(Vector2(412, 605), line, 31, INK, 849)


func _screws(x: int) -> void:
	for y: int in [377, 506]:
		draw_circle(Vector2(x, y), 16., LINE, true, -1., true)
		draw_line(Vector2(x - 8, y + 8), Vector2(x + 8, y - 8), INK, 4., true)


func _jack(c: Vector2, turn: int) -> void:
	draw_circle(c, 68., INK, true, -1., true)
	draw_circle(c, 60., Color("30395d"), true, -1., true)
	var axis: Vector2 = Vector2.UP.rotated(turn * PI / 2)
	draw_line(c - axis * 70, c + axis * 70, GOLD, 14., true)
	draw_line(c - axis * 70, c + axis * 70, PAPER, 4., true)
	draw_circle(c, 32., INK, true, -1., true)
	var mark: Vector2 = c + 16 * axis
	draw_colored_polygon(
		PackedVector2Array(
			[mark, c - axis * 11 + axis.orthogonal() * 14, c - axis * 11 - axis.orthogonal() * 14]
		),
		MINT
	)


func _pins() -> void:
	for x: int in [548, 738, 928, 1118]:
		draw_line(Vector2(x - 13, 442), Vector2(x + 13, 442), GOLD, 12., true)
	for i: int in 3:
		var valid: bool = state.turns[i] == [1, 1, 3][i]
		var x: float = Case.lever(i).get_center().x
		draw_circle(Vector2(x, 516), 7, MINT if valid else RED, true, -1., true)


func _questions() -> void:
	for i: int in 3:
		var key: String = state.room + str(i)
		if state.room == "audit" and i == 2 and state.exposed():
			key = "identify"
		button(str(i), Case.option(i), copy(key), state.room == "audit" and i == state.verdict)


func _record() -> void:
	box(Rect2(415, 333, 846, 269), INK, SLATE)
	prop("tape", Vector2(561, 464), 291)
	var channel: int = state.channel
	var spin: float = step * .078
	for hub: Vector2 in [Vector2(510, 468), Vector2(611, 445)]:
		var dir: Vector2 = Vector2.from_angle(spin)
		draw_line(hub + dir * 7., hub - dir * 7., GOLD, 3., true)
	for i: int in 66:
		var amp: float = 6 + 25 * absf(sin(i * .7 + step * .14) * cos(i * .29 + channel))
		var tint: Color = GOLD if i < posmod(step, 132) * .5 else MINT
		draw_line(Vector2(745 + i * 7, 387 - amp), Vector2(745 + i * 7, 387 + amp), tint, 3.)
	text(Vector2(727, 464), copy("chime" + str(channel)), 32, PAPER, 502)
	for i: int in 3:
		button(str(i), Case.Clues.channel(i), "%02d" % (i + 1), channel == i)


func _evidence() -> void:
	var ticket: bool = state.room == "stub"
	prop("stub" if ticket else "gear", Vector2(630, 465), 365)
	text(Vector2(823, 414), copy("serial" if ticket else "repair"), 40, BLUE, 424)
	text(Vector2(823, 477), copy("arrived" if ticket else "service"), 26, INK, 424)
	text(Vector2(823, 532), copy("departed" if ticket else "cabinet"), 26, RED, 424)


func _scan() -> void:
	var rect := Rect2(419, 338, 473, 277)
	box(rect.grow(6), INK, SLATE, 8)
	draw_texture_rect_region(OFFICE, rect, Rect2(497, 475, 220, 129))
	var y: float = rect.position.y + rect.size.y * (1. - cos(age * .054)) * .5
	draw_line(Vector2(419, y), Vector2(892, y), Color(MINT, .33), 19., true)
	draw_line(Vector2(419, y), Vector2(892, y), MINT, 3., true)
	for corner: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		var p := rect.get_center() + corner * Vector2(208, 112)
		draw_line(p, p - Vector2(corner.x * 32, 0), PAPER, 6., true)
		draw_line(p, p - Vector2(0, corner.y * 32), PAPER, 6., true)
	text(Vector2(915, 392), copy("wrist"), 30, BLUE, 337)
	text(Vector2(915, 453), copy("flat"), 41, RED, 337)
	for i: int in TESTS.size():
		var known: bool = state.dossier.has(Case.TESTIMONY[i])
		draw_circle(Vector2(961, 494 + i * 44), 11, BLUE if known else LINE, true, -1., true)
		text(Vector2(981, 503 + i * 44), copy(TESTS[i]), 23, INK if known else SLATE, 237)


func _filed() -> void:
	var press: float = minf(1., age / 18.)
	var size: int = roundi(363 + 103 * (1. - press) - 48 * sin(press * PI))
	var center := Vector2(594, 461 - pow(1. - press, 2.) * 96)
	prop("seal", center, size)
	if age > 14 and age < 41:
		draw_circle(center, 157. + (age - 14) * 1.7, Color(RED, (41. - age) / 30.), false, 4., true)
	text(Vector2(819, 411), copy("filed"), 51, BLUE, 423)
	text(Vector2(795, 488), copy("arrived"), 30, INK, 470)
	text(Vector2(795, 545), copy("corrected"), 30, INK, 470)
	text(Vector2(375, 670), copy("named" if state.verdict == 2 else "note"), 32, RED, 930)
