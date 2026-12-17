extends RefCounted
const PORTRAIT: Texture2D = preload("res://features/characters/art/d5/portraits/rivet.png")
const TITLES: Array[StringName] = [
	&"DOCK__PAIR", &"DOCK__BREACH", &"DOCK__TURRET", &"DOCK__EMP", &"DOCK__ALL"
]
const HINTS: Array[StringName] = [
	&"DOCK__PAIR_TIP", &"DOCK__BREACH_TIP", &"DOCK__TURRET_TIP", &"DOCK__EMP_TIP", &"DOCK__ALL_TIP"
]


func _t(key: StringName) -> String:
	return TranslationServer.translate(key)


func _time(ticks: int) -> String:
	var seconds: int = ceili(ticks / 60.)
	return "%d:%02d" % [floori(seconds / 60.), seconds % 60]


func paint(h: DockCanvas08) -> void:
	_header(h)
	_panel(h)
	for idx: int in 4:
		_card(h, idx, h.input.box(idx))
	_tip(h)
	if h.input.scope.zoom > 1.08:
		_view(h)
	if h.s.tick < h.s.warning:
		_alert(h)
	if h.pilot:
		return
	if h.input.pad:
		var pointer: Vector2 = h.input.pointer
		h.draw_circle(pointer, 11., h.INK, false, 4., true)
		h.draw_circle(pointer, 11., h.CREAM, false, 1.8, true)
		h.draw_circle(pointer, 3., h.CREAM)


func _header(h: DockCanvas08) -> void:
	var s: DockFront08 = h.s
	h.draw_rect(Rect2(0, 0, 1280, 64), h.INK)
	h.slab(Rect2(-8, -3, 310, 72), h.NAVY, h.GOLD, 19)
	h.draw_texture_rect(PORTRAIT, Rect2(0, 0, 66, 66), false)
	h.draw_rect(Rect2(66, 0, 3, 68), h.GOLD)
	h.stamp(_t(&"DOCK__TITLE"), Rect2(80, 4, 202, 55), 27, h.CREAM, true)
	h.stamp(_t(&"DOCK__BRIEF"), Rect2(304, 4, 311, 28), 20, h.CREAM)
	var hint: StringName = &"DOCK__LINK" if s.battery.active(s) > 0 else &"DOCK__KEEP"
	h.stamp(_t(hint), Rect2(304, 32, 311, 22), 15, h.SKY)
	h.slab(Rect2(625, 5, 116, 53), h.NAVY, h.STEEL)
	h.stamp(
		_time(s.END - s.tick),
		Rect2(625, 5, 116, 53),
		28,
		h.CHERRY if s.END - s.tick < 900 else h.CREAM,
		true
	)
	_stat(h, 761, _t(&"DOCK__WAVE"), str(s.wave + 1), h.CHERRY)
	_stat(h, 917, _t(&"DOCK__FORCE"), "%d/%d" % [s.force_size(), s.CAP], h.SKY)
	_stat(h, 1074, _t(&"DOCK__SUPPLY"), str(s.money), h.GOLD)
	h.draw_rect(Rect2(304, 61, 976, 3), h.STEEL)


func _stat(h: DockCanvas08, x: int, title: String, value: String, tint: Color) -> void:
	h.draw_line(Vector2(x, 15), Vector2(x, 49), Color("435377"), 1.)
	h.stamp(title, Rect2(x + 6, 10, 75, 43), 14, h.STEEL)
	h.stamp(value, Rect2(x + 79, 10, 70, 43), 22, tint, true)


func _panel(h: DockCanvas08) -> void:
	var s: DockFront08 = h.s
	h.draw_rect(Rect2(0, 641, 1280, 160), h.INK)
	h.draw_rect(Rect2(0, 641, 1280, 3), h.GOLD)
	h.slab(Rect2(14, 651, 414, 119), h.NAVY, Color("45607e"), 12)
	var n: int = s.ops.group(s).size()
	var all: Rect2 = h.input.ALL
	h.slab(all, Color("215274") if n else h.INK, h.TEAL)
	h.stamp(_t(&"DOCK__ALL"), Rect2(32, 685, 158, 30), 23, h.CREAM, true)
	h.stamp(
		_t(&"DOCK__GROUP_PAD" if h.input.pad else &"DOCK__GROUP_KEY"),
		Rect2(53, 716, 111, 25),
		14,
		h.TEAL,
		true
	)
	h.stamp("%02d   %s" % [n, _t(&"DOCK__CHOSEN")], Rect2(201, 657, 220, 37), 18, h.CREAM, true)
	var count: int = 0
	for p: DockPiece08 in s.units:
		if not p.selected:
			continue
		var at := Vector2(216 + 26 * (count % 8), 724 + floori(count / 8.) * 34)
		h.draw_texture_rect_region(
			h.sprites.MEN, Rect2(at - Vector2(14, 29), Vector2(29, 29)), h.sprites.troop(p.role, 0)
		)
		h.meter(Rect2(at + Vector2(-12, 0), Vector2(24, 2.5)), p.fraction(), h.TEAL)
		count += 1
	if not s.bench.is_empty():
		var length: float = DockOrders08.TIME[s.bench.front()]
		h.meter(Rect2(33, 661, 154, 6), 1. - s.lead / length, h.GOLD)
		for i: int in s.bench.size():
			h.dot(Vector2(50 + i * 15, 660), 4., h.SKY if s.bench[i] else h.CREAM)


func _card(h: DockCanvas08, idx: int, r: Rect2) -> void:
	var s: DockFront08 = h.s
	var ok: bool = s.ops.cost(s, idx).is_empty()
	var hot: bool = not h.pilot and h.input.over(h.input.pointer) == idx
	hot = hot or (s.ops.flash == idx and s.tick - s.ops.last_buy < 24) or s.ops.armed == idx
	var edge: Color = h.GOLD if hot else h.SKY if ok else Color("536384")
	h.slab(r, Color("23517b") if hot else h.NAVY if ok else Color("242f45"), edge, 10.)
	var a: Vector2 = r.position
	h.draw_line(a + Vector2(11, 3), a + Vector2(184, 3), Color(edge, .4), 2.)
	h.draw_line(a + Vector2(81, 40), a + Vector2(176, 40), Color(edge, .34), 1.)
	h.draw_line(a + Vector2(3, 89), a + Vector2(172, 89), h.INK, 4.)
	h.dot(a + Vector2(44, 49), 35., Color(h.INK, .59))
	var tint: Color = Color.WHITE if ok else Color("8f9db5")
	_icon(h, idx, a, tint)
	h.slab(Rect2(a + Vector2(6, -7), Vector2(26, 24)), edge, h.INK, 4)
	h.stamp(str(idx + 1), Rect2(a + Vector2(6, -7), Vector2(26, 24)), 14, h.INK, true)
	h.stamp(_t(TITLES[idx]), Rect2(a + Vector2(78, 15), Vector2(103, 32)), 18, h.CREAM, true)
	if idx < 3:
		var cost: String = "%d" % s.PRICE[idx]
		h.stamp(cost, Rect2(a + Vector2(87, 48), Vector2(84, 23)), 17, h.GOLD if ok else h.STEEL)
		h.draw_circle(a + Vector2(100, 59), 6., h.GOLD, false, 3., true)
	else:
		var ready: float = maxf(0., (s.silenced - s.tick) / 60.)
		var line: String = (
			_t(&"DOCK__STATUS") if ok else _t(&"DOCK__SECS").format({"n": ceili(ready)})
		)
		h.stamp(line, Rect2(a + Vector2(77, 47), Vector2(106, 25)), 15, h.TEAL)
		h.meter(Rect2(a + Vector2(84, 77), Vector2(88, 4)), 1. - ready / 17., h.SKY)


func _icon(h: DockCanvas08, idx: int, pos: Vector2, tint: Color) -> void:
	match idx:
		0, 1:
			var src: Rect2 = h.sprites.troop(idx, 3)
			h.draw_texture_rect_region(
				h.sprites.MEN, Rect2(pos + Vector2(4, 17), Vector2(77, 70)), src, tint
			)
			if idx == 0:
				h.stamp("×%d" % 2, Rect2(pos + Vector2(42, 56), Vector2(43, 27)), 15, h.CREAM)
		2:
			h.sprites.draw(h, 2, pos + Vector2(46, 68), 58., tint)
		3:
			var center: Vector2 = pos + Vector2(43, 51)
			h.dot(center, 27., Color("536baf"))
			for i: int in 3:
				h.draw_arc(center, 14. + 6 * i, i * .7, i * .7 + 5.1, 25, h.SKY, 2.5, true)
			h.dot(center, 6., h.CREAM)


func _tip(h: DockCanvas08) -> void:
	var s: DockFront08 = h.s
	var hover: int = -1 if h.pilot else h.input.over(h.input.pointer)
	var line: StringName = &"DOCK__HINT" if s.tick % 600 < 330 else &"DOCK__TIP_AIM"
	if s.units[1].stun > s.tick and s.ops.armed < 0:
		line = &"DOCK__RAID"
	elif s.tick < s.until and s.ops.armed >= 0:
		line = s.banner
	elif hover >= 0:
		line = HINTS[hover]
	elif not s.tick:
		line = &"DOCK__HOW"
	elif s.tick < s.until:
		line = s.banner
	h.stamp(_t(line), Rect2(24, 772, 690, 25), 15, h.GOLD)
	h.stamp(
		_t(&"DOCK__PAD" if h.input.pad else &"DOCK__COMMAND"), Rect2(724, 772, 527, 25), 14, h.STEEL
	)


func _view(h: DockCanvas08) -> void:
	var r: Rect2 = h.input.scope.WINDOW
	h.slab(r, Color(h.INK, .9), h.STEEL, 5.)
	var scale: Vector2 = h.input.scope.MAP.size / (h.input.scope.HALF * 2.)
	var origin: Vector2 = r.position + Vector2(6, 5) - Vector2(0, 68) * scale
	for p: DockPiece08 in h.s.units:
		if p.hp > 0:
			var radius: float = (
				4.2 if p.role in [DockPiece08.Role.FORGE, DockPiece08.Role.RADIO] else 2.2
			)
			h.dot(origin + p.at * scale, radius, h.CHERRY if p.hostile() else h.TEAL)
	var center: Vector2 = h.input.scope.focus * scale + origin
	var seen: Vector2 = h.input.scope.HALF * scale / h.input.scope.zoom
	h.draw_rect(Rect2(center - seen, seen * 2), h.CREAM, false, 1.)


func _alert(h: DockCanvas08) -> void:
	var source := Vector2(1194, DockLanes08.ROUTES[h.s.approach])
	var aim: Vector2 = h.input.scope.project(source)
	var point := Vector2(1227, clampf(aim.y, 97, 608))
	h.slab(Rect2(point - Vector2(50, 20), Vector2(115, 40)), Color("331920"), h.CHERRY, 11.)
	for i: int in 3:
		var tip: Vector2 = point + Vector2(24 * i - 20 - 5. * sin(h.s.tick * .15), 0)
		var spike := PackedVector2Array([tip + Vector2(9, -9), tip, tip + Vector2(9, 9)])
		h.draw_polyline(spike, h.GOLD, 4., true)
