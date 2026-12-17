extends RefCounted
## The brass speaker plate, beveled response slots and portrait wells retain a
## reserved margin for controller selection. All words are live localized labels.
const PAPER := Color("fff3d4")
const WARNING := Color("ff7858")
const GILT := Color("ffd889")
const RISK: Array[int] = [
	ShiftCase01.Page.WARNING, ShiftCase01.Page.TESTIFY, ShiftCase01.Page.PROVE, ShiftCase01.Page.OWE
]
const BASE := Rect2(16., 572., 1248., 217.)

var _call := preload("res://dev/field/shift/phone.gd").new()


func draw(h: ShiftHUD01) -> void:
	var c: ShiftCase01 = h.state
	var who: int = h.scriptbook.speaker(c)
	var words: Array[StringName] = h.scriptbook.speech(c)
	_sheet(h)
	if who >= 4:
		_call.draw(h, who == 4)
	else:
		h.fittings.bust(h, Rect2(36, 542, 220, 220), who)
		h.fittings.line(h, Vector2(49, 762), Vector2(256, 762))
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
	h.fittings.tag(h, rect, h.MINT, false)
	h.label(hint, rect.grow(-6.), 18, h.MINT)


func _sheet(h: ShiftHUD01) -> void:
	h.fittings.frame(h, BASE)
	h.fittings.line(h, Vector2(740, 609), Vector2(740, 753))
	h.fittings.lozenge(h, Vector2(740, 681), 10., GILT)
	for y: float in [610., 752.]:
		h.fittings.lozenge(h, Vector2(740, y), 5., GILT)


func _speaker(h: ShiftHUD01, words: String) -> void:
	var width: float = minf(
		378., h.text.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	)
	var name := Rect2(295., 600., width + 3., 37.)
	h.label(words, name, 21, GILT)
	h.fittings.lozenge(h, Vector2(276, 618), 9., h.fittings.GOLD)
	h.fittings.line(h, Vector2(name.end.x + 17., 618), Vector2(697, 618))
	h.fittings.lozenge(h, Vector2(703, 618), 5., h.fittings.GOLD)


func _quote(h: ShiftHUD01, words: String) -> void:
	var w: float = 444.
	var pt: int = 29 if words.length() < 30 else 24
	var extent := h.display.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, w, pt)
	while extent.y > 119. and pt > 16:
		pt -= 1
		extent = h.display.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, w, pt)
	var pos := Vector2(271., 694. + h.display.get_ascent(pt) - extent.y * .5)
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
	var tone: Color = WARNING if risk else h.MINT
	var foreground: Color = GILT if not focus else PAPER
	if risk and not focus:
		foreground = WARNING
	if focus:
		h.fittings.tag(h, box, tone, true)
		h.fittings.lozenge(h, box.end - Vector2(17, 19.5), 6., tone)
		var end := box.position + Vector2(6., 19.5)
		h.draw_colored_polygon(
			PackedVector2Array([end, end - Vector2(13., -8.), end - Vector2(13., 8.)]), tone
		)
	else:
		h.fade(box.grow(-1.), Color("301330"), Color("1f101f"), 7.)
		h.draw_line(
			box.position + Vector2(12., 39.), box.end - Vector2(12., 0.), Color("805338"), 1.
		)
	var p: Vector2 = box.position + Vector2(19., box.size.y * .5)
	h.fittings.lozenge(h, p, 11. if focus else 6., tone if focus else foreground)
	var pt: int = 21
	var width: float = h.text.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, pt).x
	if width > 383.:
		pt = maxi(13, floori(383. * pt / width))
	var label: Vector2 = p + Vector2(22, pt * .34)
	h.draw_string(
		h.text, label + Vector2(1., 2.), words, HORIZONTAL_ALIGNMENT_LEFT, 385., pt, h.INK
	)
	h.draw_string(
		h.text, label, words, HORIZONTAL_ALIGNMENT_LEFT, 385., pt, PAPER if not risk else foreground
	)
