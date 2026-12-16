class_name YardStanchion
extends YardPaint
## Static paint stays on the pier node as the lift moves. Braces and pylons
## stop at the rolling wash on the low side of the viaduct.

var pier: YardPier


func _draw() -> void:
	var w := pier.width
	if pier.link == YardPier.Link.FINISH:
		w += 291.
	var low := 800. - pier.origin.y
	var main := pier.id == 0 or pier.link == YardPier.Link.FINISH
	if pier.has_hook():
		_track()
	if main:
		_terminal(w, low)
	elif pier.moving():
		_hoist(w)
	else:
		_trestle(w, low)
	if not pier.moving():
		_props(w)
	_floor(w)


func _terminal(w: float, h: float) -> void:
	var shift := -300. if pier.id == 0 else 0.
	var wide := w - shift
	block(Rect2(shift + 8., 14., wide - 54., h + 60.), 13., SIDE)
	var x := w - 96.
	for i: int in 3 if pier.id == 0 else 4:
		art(STEEL, PIER, Vector2(x - i * 178., h * .5 + 28.), Vector2(202., h + 24.))
	var top := Vector2(x, 15.)
	var grab := Vector2(x - 91., 148.)
	beam(top, grab, SIDE, 40.)
	beam(top, grab, LEMON, 20.)
	bolt(grab, 8.)
	if pier.id == 0:
		block(Rect2(-93., -406., 151., 429.), 13., TIN)
		art(STEEL, PIER, Vector2(-13., -184.), Vector2(152., 326.))
		beam(Vector2(5, -270), Vector2(99, -376), LEMON, 34.)
		art(PLANT, CRATE, Vector2(83, -37), Vector2(89., 78.))
		art(PLANT, CRATE, Vector2(81, -109), Vector2(86., 77.))
		_guard(9., 137.)
	else:
		_guard(70., w - 29.)


func _track() -> void:
	var pin := pier.pin(0) - pier.origin
	var w := maxf(440., pin.x + 344.)
	var left := -45. if pier.id == 0 else pin.x - 517.
	var h := -pier.origin.y + 13.
	if pier.id != 0:
		for x: float in [left + 31., w - 31.]:
			beam(Vector2(x, h - 185.), Vector2(x, h + 65.), SIDE, 14.)
	var n := maxi(3, roundi((w - left) / 155.))
	for i: int in n - 1:
		var a := left + 30. + (w - left - 60.) * float(i) / n
		var b := left + 30. + (w - left - 60.) * float(i + 1) / n
		if i % 2 == 0:
			cable(Vector2(a, h + 60.), Vector2(b, h + 60.), 36. + 11. * sin(i), 6.)
		if i == 0:
			cable(Vector2(a, h + 52.), Vector2(b + 56., h + 52.), 55., 4.)
	art(STEEL, BEAM, Vector2((left + w) * .5, h + 42.), Vector2(w - left, 98.))
	for k: float in [.29, .702]:
		var p := Vector2(lerpf(left, w, k), h + 6.)
		rule(p - Vector2(34., 0.), p + Vector2(35., 0.), Color(JADE, .19), 11.)
		rule(p - Vector2(33., 0.), p + Vector2(34., 0.), JADE, 5.)
		rule(p - Vector2(28., 0.), p + Vector2(29., 0.), WHITE, 4.)
		lamp(p, 2.9, JADE)


func _trestle(w: float, h: float) -> void:
	var inset := maxf(46., w * .12)
	var inside := w - inset * 2.
	if pier.id % 3 == 2:
		beam(Vector2(71, 45), Vector2(174, 151), LEMON, 24.)
		beam(Vector2(w - 71., 45.), Vector2(w - 174., 151.), LEMON, 24.)
		art(STEEL, PIER, Vector2(w * .5, h * .5 + 24.), Vector2(w * .6, h))
	else:
		beam(Vector2(inset, 110.), Vector2(w - inset, 110.), SIDE, 19.)
		art(STEEL, BRACE, Vector2(w * .5, 157.), Vector2(inside - 11., 193.))
		for s: float in [-1., 1.]:
			var x := w * .5 + s * inside * .5
			draw_set_transform(Vector2(x, h * .5 + 30.), 0., Vector2(-s, 1.))
			art(STEEL, PIER, Vector2.ZERO, Vector2(107., h - 14.), Color("b8c5e0"))
			draw_set_transform(Vector2.ZERO)


func _hoist(w: float) -> void:
	beam(Vector2(w * .22, 30), Vector2(w * .47, 79), LEMON, 23.)
	beam(Vector2(w * .78, 30), Vector2(w * .53, 79), LEMON, 23.)
	block(Rect2(w * .5 - 51., 57., 102., 40.), 9., NAVY)
	for i: int in 2:
		var x := w * .5 - 25. + i * 50.
		draw_circle(Vector2(x, 94.), 13., INK)
		lamp(Vector2(x, 98.), 8., JADE)


func _floor(w: float) -> void:
	var h := clampf(w * .131, 44., 62.)
	block(Rect2(19., 12., w - 38., h - 3.), 9., SIDE)
	_deck(w, h)
	if (pier.id + 1) % 5 == 0 and not pier.moving():
		_number(w, h)
	if pier.drive == YardPier.Drive.PRESS:
		for i: int in 5:
			bolt(Vector2(86. + 134. * i, h - 2.), 2.5)


## Trim whole hazard bands from the center. The steel corners, chips,
## recessed lamps and bevels keep their proportions even on narrow lifts.
func _deck(w: float, h: float) -> void:
	var period := 95.1
	var omitted := clampi(roundi((DECK.size.x - (w + 14.) * 2.15) / period), 0, 11)
	var span := .5 * (DECK.size.x - period * omitted)
	var dst_width := (w + 14.) * .5
	for s: float in [-1., 1.]:
		var start := DECK.position if s < 0. else Vector2(DECK.end.x - span, DECK.position.y)
		var src := Rect2(start, Vector2(span, DECK.size.y))
		var center := Vector2(w * .5 + s * dst_width * .5, h * .5 - 2.)
		art(STEEL, src, center, Vector2(dst_width + .4, h))


func _number(w: float, h: float) -> void:
	var p := Vector2(w * .5, h - 10.).round()
	block(Rect2(p - Vector2(29, 13), Vector2(58, 26)), 6., NAVY)
	block(Rect2(p - Vector2(22, 12), Vector2(44, 23)), 4., LEMON)
	for s: float in [-1., 1.]:
		bolt(p + Vector2(s * 24., 0.), 2.2)
	var mark := "%02d" % (pier.id + 1)
	draw_string(
		ThemeDB.fallback_font, p + Vector2(-19., 6.), mark, HORIZONTAL_ALIGNMENT_CENTER, 38, 18, INK
	)


func _guard(start: float, end: float) -> void:
	var count := maxi(1, roundi((end - start) / 94.))
	for h: float in [-23., -43.]:
		beam(Vector2(start, h), Vector2(end, h), LEMON, 4.6)
	for i: int in count + 1:
		var x := lerpf(start, end, float(i) / count)
		beam(Vector2(x, -44.), Vector2(x, 0.), LEMON, 5.)
		bolt(Vector2(x, -44.), 3.)


func _props(w: float) -> void:
	if pier.id == 0 or pier.link == YardPier.Link.FINISH:
		return
	if pier.id % 3 == 2 or pier.drive == YardPier.Drive.PRESS:
		_guard(26., minf(w * .44, 156.))
		beacon(Vector2(113., 0.))
	elif pier.id % 4 == 0 and pier.link != YardPier.Link.SPRING:
		art(PLANT, CRATE, Vector2(66, -30), Vector2(68., 62.), Color("9bb0d5"))
		_guard(14., 156.)


func beacon(p: Vector2) -> void:
	beam(p, p + Vector2.UP * 96., NAVY, 8.)
	block(Rect2(p.x - 15., p.y - 104., 30., 32.), 5., SIDE)
	lamp(p + Vector2.UP * 89., 10., JADE)
