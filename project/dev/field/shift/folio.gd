extends RefCounted
## The ledger is drawn in the same logical coordinates as the live reply wells.
const BRASS := Color("f5c984")
const ROSE := Color("dd8799")
const INK := Color("140b1b")
var _keys: String
var _help: String
var _pad: bool


func _prompt() -> void:
	var pad: bool = InputDevice.shared().pad
	if _keys.is_empty() or pad != _pad:
		_pad = pad
		_keys = ActionLabels.with_keys(tr(&"SHIFT__CASE_KEY"), pad)
		_help = ActionLabels.with_keys(tr(&"SHIFT__CASE_GUIDE"), pad)


func badge(h: ShiftHUD01) -> void:
	_prompt()
	var tab: Rect2 = h.book.TAB
	h.fittings.tag(h, tab, h.MINT, h.book.hot)
	h.label(_keys, Rect2(tab.position + Vector2(7, 3), Vector2(171, 51)), 21, h.PALE, true)
	_count(h, Vector2(1131, 43))


func _count(h: ShiftHUD01, p: Vector2) -> void:
	var numbers := tr(&"SHIFT__METER").format({"n": h.state.count})
	h.label(numbers, Rect2(p - Vector2(0, 20), Vector2(54, 40)), 18, BRASS)
	for i: int in 3:
		h.fittings.lozenge(
			h,
			p + Vector2(65 + 21 * i, 0),
			10.,
			h.MINT if h.state.evidence[i + 1] else ROSE.darkened(.59)
		)


func draw(h: ShiftHUD01) -> void:
	_prompt()
	h.draw_rect(Rect2(Vector2(-1920, -1080), Vector2(5120, 2960)), Color(.035, .006, .071, .63))
	var r: Rect2 = h.book.COVER
	h.plate(r.grow(6.), INK, 69.)
	h.fittings.frame(h, r)
	h.fade(r.grow_individual(-73, -50, -73, -50), Color("32172f"), INK, 20.)
	h.label(tr(&"SHIFT__CASENAME"), Rect2(366, 85, 485, 55), 32, BRASS, true)
	_count(h, Vector2(879, 113))
	h.fittings.line(h, Vector2(255, 131), Vector2(361, 131))
	h.fittings.lozenge(h, Vector2(277, 113), 13., h.AMBER)
	h.fittings.lozenge(h, Vector2(303, 113), 9., BRASS)
	h.fittings.lozenge(h, Vector2(324, 113), 6., BRASS)
	for i: int in h.book.STOPS.size():
		_row(h, i)
	h.fittings.line(h, Vector2(255, 661), Vector2(1025, 661))
	h.label(_help, Rect2(270, 663, 740, 49), 19, h.PALE)


func _row(h: ShiftHUD01, i: int) -> void:
	var r: Rect2 = h.book.slot(i)
	var focus: bool = i == h.book.selected
	var done: bool = h.book.ready(h.state, i)
	var tone: Color = h.MINT if focus else BRASS if done else Color("b18c9a")
	h.fittings.tag(h, r, tone, focus)
	var a := r.position
	var who: int = h.book.face(h.state, i)
	var name := tr(h.scriptbook.NAMES[who])
	if i == 3 and h.state.signer < 0 and h.state.trust[1] == h.state.trust[2]:
		name = tr(&"SHIFT__CASE_CREW")
		h.fittings.bust(h, Rect2(a + Vector2(5, 5), Vector2(63, 63)), 1)
		h.fittings.bust(h, Rect2(a + Vector2(30, 26), Vector2(63, 63)), 2)
	else:
		h.fittings.bust(h, Rect2(a + Vector2(8, 3), Vector2(86, 86)), who)
	var key: StringName = h.scriptbook.SITES[h.book.STOPS[i]]
	h.label(tr(key), Rect2(a + Vector2(96, 10), Vector2(141, 34)), 21, tone, true)
	h.label(name, Rect2(a + Vector2(95, 46), Vector2(141, 28)), 16, h.PALE)
	var end := a + Vector2(250, 46)
	h.fittings.line(h, end - Vector2(0, 26), end + Vector2(0, 26))
	h.fittings.lozenge(h, end, 10., h.MINT if done else ROSE.darkened(.6))
	_copy(h, h.book.clue(h, i), a + Vector2(270, 46), h.PALE if done or focus else Color("dfbac4"))
	if focus:
		var x := a + Vector2(760, 46)
		h.draw_polyline(
			PackedVector2Array([x - Vector2(5, 11), x + Vector2(6, 0), x - Vector2(5, -11)]),
			tone,
			4.,
			true
		)


func _copy(h: ShiftHUD01, words: String, p: Vector2, tone: Color) -> void:
	var font: Font = h.text
	var pt: int = 20
	var w: float = 464.
	var bounds := font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, w, pt)
	while bounds.y > 83. and pt > 14:
		pt -= 1
		bounds = font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, w, pt)
	var base := p + Vector2(0, font.get_ascent(pt) - bounds.y * .5)
	h.draw_multiline_string(
		font, base + Vector2(1, 2), words, HORIZONTAL_ALIGNMENT_LEFT, w, pt, -1, INK
	)
	h.draw_multiline_string(font, base, words, HORIZONTAL_ALIGNMENT_LEFT, w, pt, -1, tone)
