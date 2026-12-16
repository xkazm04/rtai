extends RefCounted
## Arc lamps record successful operations and the three contacts show misses.
const TRACK := Rect2(318., 653., 644., 22.)


func draw(h: ShiftHUD01) -> void:
	var t: ShiftTrial01 = h.state.trades
	var sheet := Rect2(202., 559., 876., 205.)
	h.plate(sheet.grow(8.), h.INK, 19.)
	h.plate(sheet.grow(4.), h.PALE, 16.)
	h.fade(sheet, Color("232947"), h.NIGHT, 12.)
	var role: int = h.state.leader
	h.portrait(Rect2(128, 608, 111, 126), role, true)
	var title: String = tr(h.scriptbook.JOBS[t.station - 1])
	h.label(title, Rect2(325, 578, 452, 46), 25, h.PALE, true)
	var n: String = tr(&"SHIFT__METER").format({"n": t.count})
	h.label(n, Rect2(805, 583, 86, 39), 22, h.MINT)
	for i: int in 3:
		h.jewel(Vector2(915 + i * 29, 603), Color("ff7355") if i < t.errors else Color("4c586c"))
	h.label(_tip(h, t.station), Rect2(297, 700, 683, 44), 20)
	_dial(h, t)


func _tip(h: ShiftHUD01, station: int) -> String:
	var pad: bool = InputDevice.shared().pad
	var words: String = tr(h.scriptbook.TIPS[station - 1])
	if h.pointing:
		if station == ShiftQuay01.Site.TRAM:
			return tr(&"SHIFT__TAP")
		return ActionLabels.with_keys(words.replace("[use]", "[fire]"))
	if pad and station == ShiftQuay01.Site.TRAM:
		words = tr(&"SHIFT__STEER")
	return ActionLabels.with_keys(words, pad)


func _dial(h: ShiftHUD01, t: ShiftTrial01) -> void:
	h.plate(TRACK.grow(7.), h.INK)
	h.plate(TRACK.grow(3.), Color("c5adb0"))
	h.plate(TRACK, Color("2a3450"), 5.)
	var segment := Rect2(318. + 644. * (t.target - t.width), 648., 1288. * t.width, 32.)
	h.plate(segment, Color("10aa94"), 8.)
	h.plate(segment.grow(-3.), Color("146a72"), 6.)
	var x: float = 318. + 644. * t.cursor
	var gold: Color = h.AMBER
	if t.pulse > 0:
		gold = h.MINT
	elif t.pulse < 0:
		gold = Color("ff5f4b")
	for i: int in 41:
		var len: float = 8. if i % 5 == 0 else 4.
		var p := Vector2(318. + 644. * i * .025, 664.)
		h.draw_line(p - Vector2.UP * len, p + Vector2.UP * len, Color("a7bdd3"), 1.5, true)
	h.plate(Rect2(x - 8, 634, 16, 58), h.INK, 5.)
	h.plate(Rect2(x - 5, 637, 10, 52), gold, 4.)
	h.draw_circle(Vector2(x, 642), 3., h.PALE)
