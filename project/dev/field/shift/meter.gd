extends RefCounted
## Each cabinet uses the same horizontal input range. The trace, needle and
## tolerance are driven by the active rig. The wire room is also a click map.
const TRACK := Rect2(318., 631., 644., 64.)
const GOLD := Color("ffce77")
const MOSS := Color("73fbc9")
const COPPER := Color("b36042")
const PAIN := Color("ff6953")


func draw(h: ShiftHUD01) -> void:
	var t: ShiftTrial01 = h.state.trades
	var sheet := Rect2(199., 552., 891., 218.)
	h.plate(sheet.grow(9.), h.INK, 19.)
	h.fade(sheet.grow(5.), GOLD, COPPER, 17.)
	h.plate(sheet.grow(2.), h.INK, 14.)
	h.fade(sheet, Color("432449"), h.NIGHT, 12.)
	h.portrait(Rect2(128, 595, 115, 138), h.state.leader, true)
	for y: int in [570, 752]:
		for x: int in [218, 1070]:
			var p := Vector2(x, y)
			h.draw_circle(p, 7., h.INK, true, -1., true)
			h.draw_circle(p, 5., GOLD, true, -1., true)
			h.draw_line(p - Vector2(3, 3), p + Vector2(3, 3), COPPER, 2., true)
	_title(h, t)
	_scope(h, t)
	h.label(_tip(h, t.station), Rect2(286, 715, 714, 42), 21)


func _title(h: ShiftHUD01, t: ShiftTrial01) -> void:
	var title: String = tr(h.scriptbook.JOBS[t.station - 1])
	h.label(title, Rect2(275, 566, 247, 43), 24, h.PALE, true)
	var count: String = tr(&"SHIFT__METER").format({"n": t.count})
	h.label(count, Rect2(534, 565, 64, 46), 21, MOSS)
	for i: int in 3:
		var b := Rect2(613 + i * 31, 580, 25, 16)
		h.plate(b.grow(3.), h.INK, 5.)
		var tone: Color = MOSS if i < t.count else Color("42344c")
		h.fade(b, tone, tone.darkened(.4), 4.)
		if i < t.count:
			h.plate(b.grow(-5.), h.PALE, 2.)
	var cause := _status(h, t)
	var color := PAIN if t.pulse < 0 and not t.saved else GOLD
	h.label(cause, Rect2(724, 568, 213, 39), 18, color)
	for i: int in 3:
		var p := Vector2(960 + i * 28, 587)
		h.draw_circle(p, 11., h.INK, true, -1., true)
		h.draw_circle(p, 8., PAIN if i < t.errors else Color("6b4256"), true, -1., true)
		if i < t.errors:
			h.draw_circle(p - Vector2(2, 2), 3., h.PALE, true, -1., true)


func _status(h: ShiftHUD01, t: ShiftTrial01) -> String:
	if t.pulse < 0:
		return tr(&"SHIFT__SAVED" if t.saved else &"SHIFT__MISS")
	if t.pulse > 0:
		return tr(&"SHIFT__HIT_OK")
	if t.insured:
		return tr(&"SHIFT__WAIVER")
	if h.state.signer == 2:
		return tr(&"SHIFT__GRIP")
	return tr(&"SHIFT__DANGER")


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


func _scope(h: ShiftHUD01, t: ShiftTrial01) -> void:
	var r := TRACK.grow(11.)
	h.plate(r.grow(4.), h.INK, 12.)
	h.fade(r, COPPER, GOLD, 10.)
	h.plate(r.grow(-3.), h.INK, 8.)
	h.fade(TRACK, Color("09202e"), Color("15374a"), 6.)
	var position: float = TRACK.position.x + TRACK.size.x * t.target
	var span: float = TRACK.size.x * t.width
	var lit := Rect2(position - span, 631., span * 2., 64.)
	var tone := MOSS if absf(t.target - t.cursor) <= t.width else Color("42e5c4")
	h.plate(lit, tone, 5.)
	h.plate(lit.grow(-3.), Color("148667") if tone == MOSS else Color("145957"), 3.)
	h.draw_line(Vector2(position, 636.), Vector2(position, 690.), Color("488f80"), 2.)
	var x := TRACK.position.x + TRACK.size.x * t.cursor
	match t.station:
		ShiftQuay01.Site.COLD:
			_pulse(h, t, x)
		ShiftQuay01.Site.SCALE:
			_winch(h, x)
		ShiftQuay01.Site.TRAM:
			_waves(h, t)
	_needle(h, t, x)
	for side: int in [-1, 1]:
		_knob(h, Vector2(640 + side * 369, 663), t)


func _pulse(h: ShiftHUD01, t: ShiftTrial01, x: float) -> void:
	for i: int in 3:
		var y := 645. + 18. * i
		h.draw_line(Vector2(318, y), Vector2(962, y), Color("397177"))
	for i: int in range(1, 32):
		var line := 318. + i * 20.125
		h.draw_line(Vector2(line, 632), Vector2(line, 694), Color("397177"))
	var source: Array[float] = [0., 0., -5., 0., 6., -27., 19., -3., 0., 0., 0., 0., 0.]
	var path := PackedVector2Array()
	for i: int in 49:
		var a: float = 318. + 644. * i / 48.
		var y: float = 663. + source[i % 12] + sin(t.age * .09 + i) * 1.7
		@warning_ignore("return_value_discarded")
		path.append(Vector2(a, y))
	_trace(h, path, MOSS)
	h.draw_circle(Vector2(x, 663.), 5., h.PALE, true, -1., true)


func _winch(h: ShiftHUD01, x: float) -> void:
	for i: int in 41:
		var p := Vector2(318. + 644. * i * .025, 663.)
		var len: float = 21. if i % 5 == 0 else 8.
		h.draw_line(p - Vector2.UP * len, p + Vector2.UP * len, GOLD, 1.5, true)
	h.draw_line(Vector2(319, 663), Vector2(x, 663), h.INK, 9.)
	h.draw_line(Vector2(319, 663), Vector2(x, 663), COPPER, 6.)
	for i: int in floori((x - 318.) / 11.):
		var a := Vector2(320 + i * 11, 666)
		h.draw_line(a, a + Vector2(6, -6), GOLD, 3., true)
	h.plate(Rect2(x - 15, 642, 30, 42), h.INK, 6.)
	h.fade(Rect2(x - 12, 645, 24, 36), GOLD, COPPER, 5.)


func _waves(h: ShiftHUD01, t: ShiftTrial01) -> void:
	for i: int in 2:
		var path := PackedVector2Array()
		var frequency: float = t.cursor if i == 0 else t.target
		for j: int in 161:
			var u := j / 160.
			var y := sin(u * TAU * (3. + frequency * 6.) + t.age * .071)
			@warning_ignore("return_value_discarded")
			path.append(Vector2(318. + 644. * u, 663. + y * 22.))
		_trace(h, path, GOLD if i == 0 else MOSS)


func _trace(h: ShiftHUD01, path: PackedVector2Array, tint: Color) -> void:
	h.draw_polyline(path, Color(tint, .16), 6., true)
	h.draw_polyline(path, tint, 2.2, true)


func _needle(h: ShiftHUD01, t: ShiftTrial01, x: float) -> void:
	var tint := GOLD
	if t.pulse > 0 or t.saved:
		tint = MOSS
	elif t.pulse < 0:
		tint = PAIN
	h.plate(Rect2(x - 5, 624, 10, 78), h.INK, 4.)
	h.plate(Rect2(x - 2, 625, 4, 76), tint, 2.)
	for side: int in [-1, 1]:
		var p := Vector2(x, 663 + side * 38)
		h.plate(Rect2(p - Vector2(11, 8), Vector2(22, 16)), h.INK, 6.)
		h.plate(Rect2(p - Vector2(8, 5), Vector2(16, 10)), tint, 4.)


func _knob(h: ShiftHUD01, p: Vector2, t: ShiftTrial01) -> void:
	h.draw_circle(p, 24., h.INK, true, -1., true)
	h.draw_circle(p, 21., COPPER, true, -1., true)
	h.draw_circle(p, 17., h.NIGHT, true, -1., true)
	for i: int in 10:
		var delta := Vector2.UP.rotated(TAU * i / 10.)
		h.draw_line(p + delta * 17., p + delta * 21., GOLD, 1.5, true)
	var theta: float = t.cursor * 4.4 - 2.2
	h.draw_line(p, p + Vector2.UP.rotated(theta) * 14., GOLD, 4., true)
	h.draw_circle(p, 4., h.PALE, true, -1., true)
