class_name RewireReadout09
extends RewirePrint09

var d: RewireClock09
var mouse: bool
var pad: bool
var aiming: bool
var target := RewireGrid09.EMPTY
var left: Vector2
var right: Vector2
var _status := preload("res://dev/field/rewire/status.gd").new()


func update(layout: RewireTheatre09) -> void:
	target = layout.circuit.hover
	left = Vector2(114, 38)
	right = Vector2(1164, 38)
	queue_redraw()


func _draw() -> void:
	_hull(left, d.hp, d.MAX_HP, d.block, true)
	_hull(right, d.dealer, d.DEALER_HP, d.armor, false)
	if d.stage == STAGE.END:
		return
	_status.draw(self)
	_intent()
	_power()
	_pile(Vector2(148, 707), d.shoe.pile.size(), false)
	_pile(Vector2(1199, 712), d.shoe.tray.size(), true)
	if d.stage == STAGE.HAND:
		_end_turn()
	if d.vault > 0:
		_lock()


func heart(p: Vector2, s: float, col: Color) -> void:
	disc(p + Vector2(-.42, -.28) * s, .509 * s, col)
	disc(p + Vector2(.42, -.28) * s, .509 * s, col)
	stamp(
		p,
		s,
		PackedVector2Array(
			[Vector2(-.864, -.059), Vector2(0, .857), Vector2(.864, -.059), Vector2(0, -.46)]
		),
		col
	)


func _hull(p: Vector2, hp: int, maximum: int, armor: int, ally: bool) -> void:
	var accent: Color = MINT if ally else HEAT
	var track := Rect2(p - Vector2(94, 16), Vector2(188, 32))
	panel(track.grow(1.), INK, 14., BLACK, 6.)
	panel(track, INK, 13., PALE, 4.)
	heart(p + Vector2(-67, 0), 12.8, accent)
	for i: int in 4:
		var ratio: float = clampf(float(hp) * 4. / maximum - i, 0., 1.)
		var bar := Rect2(p + Vector2(-49 + i * 32, -9), Vector2(30, 18))
		panel(bar, SLATE, 3.)
		if ratio > .03:
			bar.size.x *= ratio
			panel(bar, accent, minf(3., bar.size.x * .4))
			draw_line(
				bar.position + Vector2(2, 2),
				Vector2(bar.end.x - 2, bar.position.y + 2),
				Color(1., .945, .768, .434),
				1.8,
				true
			)
	number(hp, p + Vector2(13, -1), 20, PAPER, 5)
	if armor > 0:
		var spot := p + Vector2(70 if ally else -70, 36)
		panel(Rect2(spot - Vector2(28, 16), Vector2(56, 32)), INK, 10., SKY, 2.)
		shield(spot + Vector2(-12, 0), 11., SKY)
		number(armor, spot + Vector2(10, 0), 18)


func _intent() -> void:
	var source := Vector2(948, 45.)
	var plate := Rect2(source - Vector2(97, 32), Vector2(194, 64))
	var line: Color = MINT if d.flipped else HEAT
	var text: String = tr(d.INTENT[d.index()])
	var hits: int = d.HITS[d.index()]
	var amount: String = str(d.intent())
	if hits > 1:
		amount = tr(&"REWIRE__INTENT_HITS").format({"n": d.intent(), "count": hits})
	var extra: int = d.MEND[d.index()] + d.FORTIFY[d.index()]
	panel(plate.grow(4), BLACK, 22., BLACK, 4.)
	panel(plate.grow(2), line, 19., PALE, 2.)
	panel(plate.grow(-3), INK, 18.)
	var pos: Vector2 = plate.position + Vector2(24, 56)
	stamp(pos, 1., PackedVector2Array([Vector2(-4, 13), Vector2(0, 0), Vector2(19, 0)]), line)
	var charged: bool = d.grid.PORTS.has(d.grid.house)
	bolt(
		source + Vector2(-64, -8 if charged else 1),
		17. if charged else 20.,
		MINT if d.flipped else GOLD
	)
	if charged:
		var buff: String = tr(&"REWIRE__BOOST").format({"n": d.grid.POWER})
		title(buff, source + Vector2(-64, 14), 17, GOLD, 42.)
	label(text, source + Vector2(-4, -13), 17, PALE, 84.)
	label(amount, source + Vector2(-4, 9), 23, PAPER, 96.)
	_extra(source + Vector2(62, 0), extra, line)


func _extra(p: Vector2, extra: int, col: Color) -> void:
	if extra <= 0:
		chevrons(p, 14., col)
		return
	if d.MEND[d.index()]:
		plus(p - Vector2(0, 9), 8., MINT)
	else:
		shield(p - Vector2(0, 9), 11., SKY)
	label(tr(&"REWIRE__INTENT_ARMOR").format({"n": extra}), p + Vector2(0, 11), 15, PALE)


func _power() -> void:
	var center := Vector2(77, 655)
	var factor: int = maxi(4 if d.turn >= 5 else 3, d.energy)
	var color: Color = MINT if d.energy else GRAY
	disc(center, 81., BLACK)
	disc(center, 77., SLATE)
	disc(center, 65., DARK)
	for i: int in factor:
		var start: float = TAU * i / factor - .98
		var stop: float = TAU * (i + 1) / factor - 1.071
		var tint: Color = color if d.energy > i else INK
		draw_arc(center, 69., start, stop, 38, tint, 7., true)
		disc(center + Vector2.from_angle(start - .045) * 70., 3., PALE)
	disc(center, 56., TEAL if d.energy else SLATE)
	disc(center, 49., color)
	draw_arc(center, 40., 3.787, 4.229, 14, PAPER, 5., true)
	number(d.energy, center + Vector2(0, 0), 56, INK)
	var tag := Rect2(18, 509, 118, 61) if d.stage == STAGE.HAND else Rect2(18, 527, 118, 36)
	var top: Vector2 = tag.get_center()
	panel(tag, INK, 12., PALE, 3.)
	if d.stage == STAGE.HAND:
		top.y -= 10.
		var hint: StringName = &"REWIRE__DECK" if mouse else &"REWIRE__DECK_OPEN"
		if d.pick == d.END_TURN and not mouse and not d.shoe.hand.is_empty():
			hint = &"REWIRE__DECK_CLOSE"
		label(tr(hint), top + Vector2(0, 23), 15, PALE, 96.)
	title(tr(&"REWIRE__TURN").format({"n": d.turn}), top, 20, GOLD, 95.)


func _pile(p: Vector2, total: int, used: bool) -> void:
	draw_set_transform(p, .11 if used else -.093)
	var count: int = clampi(total, 1, 7)
	for i: int in count:
		var area := Rect2(-27., -32. - i * 4.4, 54., 72.)
		panel(area, GRAY if used else PALE, 5., BLACK, 2.)
		if i == count - 1:
			panel(area.grow(-4.), INK, 4., BLACK, 1.)
			bolt(area.get_center() - Vector2(0, 10), 14., HEAT if used else MINT)
			number(total, area.get_center() + Vector2(0, 14), 18)
	draw_set_transform(Vector2.ZERO)


func _end_turn() -> void:
	var selected: bool = d.pick == d.END_TURN
	var rect: Rect2 = RewireInput09.END.grow(-6.)
	var col: Color = GOLD if selected else PALE
	if selected:
		halo(rect, col, 18., 4.)
	panel(rect, INK, 18., col, 3.)
	var p: Vector2 = rect.get_center()
	chevrons(p - Vector2(0, 21), 11., GOLD)
	title(tr(&"REWIRE__END_TURN"), p + Vector2(0, 1), 20, col, 106.)
	var hint: StringName = &"REWIRE__CONFIRM" if selected else &"REWIRE__END_HINT"
	if pad and selected:
		hint = &"REWIRE__PAD_A"
	label(tr(&"REWIRE__MOUSE" if mouse else hint), p + Vector2(0, 21), 14, GRAY)


func _lock() -> void:
	var p := Rect2(1114, 102, 144, 36)
	panel(p, INK, 12., GOLD, 3.)
	title(tr(&"REWIRE__VAULT").format({"n": d.vault}), p.get_center(), 20, GOLD, 146.)
