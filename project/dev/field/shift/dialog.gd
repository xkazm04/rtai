extends RefCounted
## The brass speaker plate, beveled response slots and portrait wells retain a
## reserved margin for controller selection. All words are live localized labels.
const ROYAL := Color("451f46")
const TEAL := Color("163447")
const PAPER := Color("fff5d8")
const WARNING := Color("ff996e")
const RISK: Array[int] = [
	ShiftCase01.Page.WARNING, ShiftCase01.Page.TESTIFY, ShiftCase01.Page.PROVE, ShiftCase01.Page.OWE
]
const BASE := Rect2(26., 589., 1228., 184.)

var _call := preload("res://dev/field/shift/phone.gd").new()


func draw(h: ShiftHUD01) -> void:
	var c: ShiftCase01 = h.state
	var who: int = h.scriptbook.speaker(c)
	var words: Array[StringName] = h.scriptbook.speech(c)
	_sheet(h)
	if who >= 4:
		_call.draw(h, who == 4)
	else:
		h.portrait(Rect2(47, 582, 173, 172), who, false)
	_speaker(h, tr(h.scriptbook.NAMES[who]))
	_quote(h, Loc.t(words[0]))
	for i: int in c.choices():
		_row(h, i, Loc.t(words[i + 1]))
	if c.age >= 240 and c.page != ShiftCase01.Page.BLOWBACK:
		_guide(h)


func _guide(h: ShiftHUD01) -> void:
	var pad: bool = InputDevice.shared().pad
	var key: StringName = &"SHIFT__ANSWER_PAD" if pad else &"SHIFT__ANSWER"
	if h.state.choices() == 1:
		key = &"SHIFT__CONTINUE"
	var hint: String = ActionLabels.with_keys(tr(key), pad)
	var rect := Rect2(771, 539, 451, 40)
	h.plate(rect.grow(5.), h.INK)
	h.plate(rect.grow(2.), h.PALE)
	h.plate(rect, h.NIGHT)
	h.label(hint, rect.grow(-6.), 17, h.MINT)


func _sheet(h: ShiftHUD01) -> void:
	h.plate(BASE.grow(10.), h.INK, 26.)
	h.plate(BASE.grow(6.), PAPER, 22.)
	h.plate(BASE.grow(2.), h.INK, 19.)
	h.fade(BASE, ROYAL, Color("141932"), 15.)
	h.plate(Rect2(25, 561, 226, 79), PAPER, 33.)
	h.plate(Rect2(29, 565, 218, 87), h.INK, 29.)
	h.plate(Rect2(34, 570, 209, 93), ROYAL, 25.)
	h.plate(Rect2(740, 602, 4, 154), h.INK, 2.)
	h.plate(Rect2(739, 602, 2.4, 153), PAPER, 1.)
	for p: Vector2 in [Vector2(1237, 600), Vector2(1237, 757), Vector2(37, 755)]:
		_rivet(h, p)


func _rivet(h: ShiftHUD01, p: Vector2) -> void:
	h.draw_circle(p, 5., h.INK, true, -1., true)
	h.draw_circle(p, 3.8, Color("c68a42"), true, -1., true)
	h.draw_circle(p - Vector2(1., 1.), 2.6, PAPER, true, -1., true)


func _speaker(h: ShiftHUD01, words: String) -> void:
	var rect := Rect2(248, 601, 204, 36)
	h.plate(rect.grow(4.), h.INK, 11.)
	h.fade(rect.grow(2.), PAPER, Color("9d5a22"), 9.)
	h.fade(rect, Color("ffce72"), Color("db8732"), 8.)
	h.label(words, rect.grow(-5.), 23, h.INK, true)
	_rivet(h, Vector2(262, 618))
	_rivet(h, Vector2(438, 618))
	h.draw_colored_polygon(
		PackedVector2Array(
			[Vector2(270, 639), Vector2(261, 658), Vector2(245, 666), Vector2(270, 662)]
		),
		PAPER
	)


func _quote(h: ShiftHUD01, words: String) -> void:
	var w: float = 435.
	var pt: int = 27 if words.length() < 30 else 22
	var extent: Vector2 = h.display.get_multiline_string_size(
		words, HORIZONTAL_ALIGNMENT_LEFT, w, pt
	)
	var pos := Vector2(279., 695. + pt * .35 - (extent.y - pt) * .5)
	h.draw_multiline_string(
		h.display, pos + Vector2(1, 2), words, HORIZONTAL_ALIGNMENT_LEFT, w, pt, -1, h.INK
	)
	h.draw_multiline_string(h.display, pos, words, HORIZONTAL_ALIGNMENT_LEFT, w, pt, -1, PAPER)


func _row(h: ShiftHUD01, i: int, words: String) -> void:
	var focus: bool = h.state.row == i
	var box: Rect2 = h.row_box(i).grow(-2.)
	var risk: bool = i == 1 and h.state.warned and h.state.page in RISK
	risk = risk or (i == 0 and h.state.page in [ShiftCase01.Page.CROSS, ShiftCase01.Page.OWE])
	if i == 0 and h.state.page == ShiftCase01.Page.CALL:
		risk = h.state.caller == ShiftCase01.Hire.GILT
	if risk:
		h.plate(box.grow(3.2), h.INK, 11.)
		h.plate(box.grow(2.5), PAPER if focus else WARNING, 11.)
		var tone: Color = Color("ac4532") if focus else Color("503042")
		h.fade(box, tone, Color("7a282a") if focus else h.NIGHT, 9.)
	elif focus:
		h.plate(box.grow(5.), Color(.12, .95, .81, .19), 13.)
		h.plate(box.grow(2.5), Color("5cfbd8"), 11.)
		h.fade(box, Color("168e84"), TEAL, 9.)
	else:
		h.plate(box.grow(3.2), h.INK, 11.)
		h.plate(box.grow(1.7), PAPER, 11.)
		h.fade(box, ROYAL, h.NIGHT, 9.)
	var p: Vector2 = box.position + Vector2(19., box.size.y * .5)
	var points := PackedVector2Array(
		[p + Vector2(0, -8.), p + Vector2(12., 0.), p + Vector2(0, 8.)]
	)
	h.draw_colored_polygon(points, PAPER if focus else Color("d7cdb5"))
	var label: Vector2 = p + Vector2(24, 7)
	var pt: int = 21
	var width: float = h.text.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	if width > 394.:
		pt = maxi(13, floori(394. * pt / width))
	h.draw_string(
		h.text, label + Vector2(1., 2.), words, HORIZONTAL_ALIGNMENT_LEFT, 395., pt, h.INK
	)
	h.draw_string(h.text, label, words, HORIZONTAL_ALIGNMENT_LEFT, 395., pt, PAPER)
